//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// IngressHelper
//
// Description:
//    This file contains the definition of the IngressHelper class.
//    This is a base class containing the common code for both the
//    Slow and Fast Ingress helpers.
//
//    This class is a base class for specific ingress helpers (e.g., 
//    SlowIngressHelper and FastIngressHelper) which aid in the setup
//    of ingress control blocks.  Since the MAC address filtering and
//    the generic aspects of maintaining the list of linker variables
//    is common amoungst these specific helpers, this base class provides
//    a single point of implementation for these routines.
//    
//    This class is not thread-safe, and should not be used directly
//
// Contents:
//    IngressHelper         - Construct an uninitialized instance.
//    Init                  - Initializes this instance of the class
//    AddMacAddrFilter      - Adds a MAC address to a filter list.
//    RemoveMacAddrFilter   - Removes an existing MAC address from a filter
//                            list
//    LookupMacAddr         - Locates a node that contains a given MAC address
//
//
// Comments:
//    The implementation and design of this class is driven by several
//    constraints, the most important of which is that exceptions cannot
//    be thrown/used.  This in turn means that the new operator cannot
//    be used since it throws std::bad_alloc, nor can STL.  So if this
//    looks like C code wrapped thinly in C++, it is.

#include "ix/asl.h"
#include "ix/res.h"
#include "IngressHelper.h"
#include "ix/ossl.h"

#include <string.h>
#include <assert.h>

#ifdef DEBUG_ME
#include <stdio.h>
#define DBG_MSG(args) printf args
#else
#define DBG_MSG(args)
#endif

#define PRINT_MAC_ADDR(macAddr) (macAddr)[0], (macAddr)[1], (macAddr)[2], \
                                (macAddr)[3], (macAddr)[4], (macAddr)[5]
#define GET_MAC_ADDR_PTR(node, pos) \
    ((uint8_t *)(&(node)->mac_addr1[0])) + (6 * (pos))

#define CHECK_INIT \
    if (!m_isInitialized) { \
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_UNINIT, 0,\
                            "IngressHelper not initialized"); \
    }

//////////////////////////////////////////////////////////////////////////
// Name: IngressHelper 
//
// Parameters:
//     None
//
// Description:
//     Creates an uninitialized instance of this class.  This Init
//     method must be called before any other operations are performed
//     on the instance of the class.  This design choice is due to the
//     lack of exception support in the runtime.
//
// Returns:
//     An uninitialized instance of this call.  Call Init immediately.
//
// Comments:
IngressHelper::IngressHelper()
{
    DBG_MSG(("IngressHelper::IngressHelper...\n"));
}


//////////////////////////////////////////////////////////////////////////
// Name: ~IngressHelper 
//
// Parameters:
//     None
//
// Description:
//     Frees up any allocated memory associated with this instance.
//     Specifically, it deallocates the linker variable list
//
// Returns:
//     N/A
//
// Comments:
IngressHelper::~IngressHelper() {
    DBG_MSG(("IngressHelper::~IngressHelper...\n"));
}

    
//////////////////////////////////////////////////////////////////////////
// Name: Init
//
// Parameters:
//     numLinkerVars    - The maximum number of linker variables
//                        needed
//
// Description:
//     Initializes this instance of the class.  This allocates space
//     for the array of linker variables.
//
// Returns:
//     0 if successful, otherwise a formatted ix_error handle indicating
//     an inability to allocate the linker variable array
//
// Comments:
ix_error IngressHelper::Init(uint8_t numLinkerVars) {
    DBG_MSG(("IngressHelper::Init(numLinkerVars = %d)...\n", numLinkerVars));
    return BlockHelper::Init(numLinkerVars);
}


//////////////////////////////////////////////////////////////////////////
// Name: AddMacAddrFilter
//
// Parameters:
//     duplicate    - On exit, true if the given MAC address was already
//                    in the table, false otherwise
//     filterTable  - A pointer to a MAC address filter table to add
//                    the given MAC address 
//     macAddr      - The MAC address to insert into the filter table 
//     port         - The port number the MAC filter applies to
//
// Description:
//    Adds a MAC address to the filter table.
//
// Returns:
//    0 if successful, otherwise a formatted ix_error message 
//
// Comments:
//    This routine does NOT allocate memory, if the chain contains no
//    empty space an error will be reported
ix_error IngressHelper::AddMacAddrFilter(bool &duplicate,
                                         mac_addr_filter_node_t *filterTable,
                                         uint8_t macAddr[6],
                                         uint32_t port) {
    DBG_MSG(("IngressHelper::AddMacAddrFilter("
             "filterTable = %p, macAddr = %x:%x:%x:%x:%x:%x)...\n",
             filterTable, PRINT_MAC_ADDR(macAddr)));
    CHECK_INIT;

    // We use the maximum port number as an invalid marker, we can't
    // allow it here
    if ( port >= INGRESS_MAX_PORT ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                            "IngressHelper::AddMacAddrFilter "
                            "Invalid port number %d\n", port);
    }

    // First see if the MAC address already exists
    mac_addr_filter_node_t *cur;
    uint16_t                curIndex, prevIndex;
    if ((duplicate = this->LookupMacAddr(&cur, curIndex, prevIndex, 
                                         filterTable, macAddr, port))) {
        return 0;
    }

    // If the lookup found a terminal node, then there was a collision
    // so search the collision area for an empty slot to add the
    // new entry
    if ( cur->nextIndex == curIndex ) {
        prevIndex = curIndex;
        curIndex = (1 << (INGRESS_MAC_ADDR_TABLE_INDEX_BITS-1)) - 1;
        do {
            curIndex++;
            DBG_MSG(("\tfound terminal node, will try slot %d\n", 
                     curIndex)); 
            cur = &(filterTable[curIndex]);
            // Check for a full table
            if ( curIndex == INGRESS_MAC_ADDR_TABLE_NUM_ENTRIES ) {
                return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_OOR, 0,
                                    "IngressHelper::AddMacAddrFilter "
                                    "no room for MAC address\n");
            }
        } while (0 != cur->nextIndex );
    }

    // Add in the new entry
    memcpy(cur->mac_addr, macAddr, sizeof(cur->mac_addr));
    cur->port = port;
    // Link the previous collision to this new terminal node
    DBG_MSG(("Linking curIndex %d, prevIndex = %d\n", curIndex, prevIndex));
    cur->nextIndex = curIndex;
    filterTable[prevIndex].nextIndex = curIndex;
    
    return 0;
}


//////////////////////////////////////////////////////////////////////////
// Name: RemoveMacAddrFilter
//
// Parameters:
//     filterTable  - The table from which to delete
//     macAddr      - The address to delete
//
// Description:
//     Removes an existing MAC address from a filter table 
//
// Returns:
//     0 if successful, otherwise a formatted ix_error handle
//
// Comments:
//     Silently ignores requests to delete a non-existant entry
ix_error IngressHelper::RemoveMacAddrFilter(mac_addr_filter_node_t *filterTable,
                                            uint8_t macAddr[6], 
                                            uint32_t port) {
    DBG_MSG(("IngressHelper::RemoveMacAddrFilter("
             "filterTable = %p, macAddr = %x:%x:%x:%x:%x:%x)...\n",
             filterTable, PRINT_MAC_ADDR(macAddr)));
    CHECK_INIT;
    
    // First see if the MAC address already exists
    uint16_t prevIndex, curIndex;
    mac_addr_filter_node_t *cur;
    if (!this->LookupMacAddr(&cur, curIndex, prevIndex, filterTable,
                             macAddr, port)) {
        return 0;
    }

    // Now we either simply clear the current entry, or unlink
    // it, then clear it.  In order atomically invalidate the
    // entry we will set the port number to something invalid,
    // then clear the whole thing
    DBG_MSG(("\tinvalidating index %d\n", curIndex));
    cur->port = INGRESS_MAX_PORT;

    if ( prevIndex != curIndex ) {
        // We need to unlink the entry.  There are two cases:
        // if curIndex is a terminal node, prevIndex becomes a
        // terminal node, otherwise we simply skip the current index
        if ( cur->nextIndex == curIndex ) {
            DBG_MSG(("\tFound terminal node, %d, making %d terminal\n", 
                     curIndex, prevIndex));
            filterTable[prevIndex].nextIndex = prevIndex;
        } else {
            DBG_MSG(("\tFound middle node, %d, making %d link to %d\n", 
                     curIndex, prevIndex, cur->nextIndex));
            filterTable[prevIndex].nextIndex = cur->nextIndex;
        }
        // Clear out the entire entry
        cur->nextIndex = 0;
        memset(cur->mac_addr, 0, sizeof(cur->mac_addr));
        cur->port = 0;
    } else {
        // Here is the potentially tricky case.  If we are deleting
        // the first entry in a chain, we have to slide the next 
        // entry into this position.  The slide is done through
        // a little magic to ensure we atomically always maintain
        // a valid data structure
        if ( curIndex != cur->nextIndex ) {
            mac_addr_filter_node_t *next;
            next = &(filterTable[cur->nextIndex]);

            // Slide the next entry on top of the current entry
            memcpy(cur->mac_addr, next->mac_addr, sizeof(cur->mac_addr)); 
            cur->nextIndex = next->nextIndex;
            cur->port = next->port;

            // Clear out the next entry
            next->port = INGRESS_MAX_PORT;
            next->nextIndex = 0;
            memset(next->mac_addr, 0, sizeof(next->mac_addr));
            next->port = 0;
        }
    }
    return 0;
}


//////////////////////////////////////////////////////////////////////////
// Name: LookupMacAddr 
//
// Parameters:
//     node             - The node in which the MAC address is found, or
//                        the last node searched
//     pos              - The index number (zero-based) of the MAC address 
//                        found in the given table, or the last node
//                        searched 
//     prevPos          - The index number (zero-based) of the previous
//                        mac filter table entry.  Will equal pos if
//                        there were no collisions (i.e., the found node
//                        is not part of a collision chain)
//     filterTable      - A pointer to the head of the MAC address filter
//                        table to search
//     macAddr          - The MAC address to locate in the given list
//     port             - The port the MAC filter is assigned to
//
// Description:
//     Locates the node in the given MAC address filter table of the given
//     MAC address and port
//
// Returns:
//     True if the search was successful, false otherwise.  The two
//     out parameters (node and pos) are only valid if the the return
//     value is true
//
// Comments:
bool IngressHelper::LookupMacAddr(mac_addr_filter_node_t **node,
                                  uint16_t &pos,
                                  uint16_t &prevPos,
                                  mac_addr_filter_node_t *filterTable,
                                  uint8_t macAddr[6],
                                  uint32_t port) {
    DBG_MSG(("IngressHelper::LookupMacAddr("
             "macAddr= %x:%x:%x:%x:%x:%x, filterTable = %p)...\n", 
             PRINT_MAC_ADDR(macAddr), filterTable));
    CHECK_INIT;

    // Now compute the initial hash and follow any chain of collisions
    prevPos = pos = this->HashMacAddr(macAddr);
    *node         = &(filterTable[pos]);
    DBG_MSG(("\tMAC addr hash = %d\n", pos));
    while ( 1 ) {
        // If the nextIndex is zero, we found nothing
        if ( 0 == (*node)->nextIndex ) {
            DBG_MSG(("\tNode at pos %d is empty, failing lookup\n", pos));
            return false;
        }
        // Check if we found the address
        if ((port == (*node)->port) && 
            (!memcmp((*node)->mac_addr, macAddr, sizeof((*node)->mac_addr)))) {
            DBG_MSG(("\tFound the node at position %d\n", pos));
            return true;
        }
        // Now we are either a terminal node, in which case we fail, or
        // we are a collision, in which case we follow the link
        // Check for a terminal slot
        if ( (*node)->nextIndex == pos ) {
            DBG_MSG(("\tFound a terminal node (%d), failing\n", pos));
            return false;
        }
        DBG_MSG(("\tFound a collision at %d, following to %d\n",
                 pos, (*node)->nextIndex));
        prevPos = pos;
        pos     = (*node)->nextIndex;
        *node   = &(filterTable[pos]); 
    }
}


//////////////////////////////////////////////////////////////////////////
// Name: HashMacAddr 
//
// Parameters:
//     macAddr          - The MAC address to compute the hash for
//
// Description:
//     Computes the hash value for the given MAC address
//
// Returns:
//     The 9-bit hash value.  The table supports a 10-bit index,
//     but we only hash into the first half and use the second
//     half for collision resolution
//
// Comments:
uint16_t IngressHelper::HashMacAddr(uint8_t macAddr[6]) {
    uint32_t hi32 = (macAddr[0] << 24) |
                    (macAddr[1] << 16) |
                    (macAddr[2] << 8)  |
                    (macAddr[3] << 0);
    uint32_t lo16 = (macAddr[4] << 8) | (macAddr[5]);
    uint16_t hash = (hi32 ^ (hi32 >> 16) ^ lo16);
    hash &= INGRESS_MAC_ADDR_TABLE_HASH_MASK;
    // We don't allow a hash of zero, we use zero as a marker
    if (0 == hash) {
        hash = 1;
    }   
    return hash;
}

