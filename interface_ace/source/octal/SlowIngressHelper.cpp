//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// SlowIngressHelper
//
// Description:
//    This file contains the definition of the SlowIngressHelper class.
//    This class helps to maintain the control block associated with the
//    SlowIngress source building block. 
//
// Contents:
//    SlowIngressHelper     - Construct an uninitialized instance.
//    Init                  - Initializes the instance of this class.
//    SetFlags              - Sets the flags associated with the port.
//    GetFlags              - Gets the flags bitmask.
//    AddMacAddrFilter      - Adds a MAC address to the filter list.
//    RemoveMacAddrFilter   - Removes an existing MAC address from the filter
//                            list
//    LookupMacAddr         - Searches the MAC address filter table
//

#include "ix/asl.h"
#include "ix/res.h"
#include "ix/microace/rm.h"
#include "SlowIngressHelper.h"
#include "SlowIngressImportVars.h"
#include <assert.h>

#ifdef DEBUG_SLOWINGRESS_HELPER 
#include <stdio.h>
#define DBG_MSG(args) printf args
#else
#define DBG_MSG(args)
#endif

#define ACK(__exp) \
    { \
        ix_error __e; \
        __e = (__exp); \
        assert(!__e); \
    }
#define ECK(__exp) \
    { \
        ix_error __e; \
        __e = (__exp); \
        if (__e) { \
            return __e; \
        } \
    }

#define CHECK_INIT \
    if (!m_isInitialized) { \
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_UNINIT, 0,\
                            "SlowIngressHelper not initialized"); \
    }
#define CHECK_PORT(p,funcName ) \
    if (!this->IsPortValid((p)))  { \
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,\
                            "SlowIngressHelper::%s invalid port %d", \
                            (funcName), (p)); \
    }

//////////////////////////////////////////////////////////////////////////
// Name: SlowIngressHelper 
//
// Parameters:
//     None
//
// Description:
//     Constructs an uninitialized instance of this class. The Init 
//     method must be called before any other operations are performed 
//     on the class.  This design choice is due to the lack of exception 
//     support in the runtime.
//
// Returns:
//     None
//
// Comments:
SlowIngressHelper::SlowIngressHelper() :
    m_cntlBlock(NULL),
    m_filterTable(NULL),
    m_meNumber(0)
{
    // The portMap contains a mapping from actual port numbers to
    // "slot" numbers, i.e., which of our four ports.  This initializes
    // the entire map to invalid values
    for (int i = 0; i < SLOWINGRESS_MAX_PORT; ++i) {
        m_portMap[i] = SLOWINGRESS_MAX_NUM_PORTS;
    }
}


//////////////////////////////////////////////////////////////////////////
// Name:  Init 
//
// Parameters:
//     meNumber         - The microengine this block will execute on
//     rfifo_slots[]    - An array of rfifo slots available to
//                        the threads. 
//     cntlBlock        - A pointer to the control block.
//     filterTable      - A pointer to the MAC address filter table
//     numPorts         - The number of the ports owned by this block
//                        (must be > 0, and < SLOWINGRESS_MAX_NUM_PORTS)
//     ports            - An array of port numbers owned by this block.
//                        Elements 0 - (numPorts - 1) must be valid
//                        and unique
//     
//
// Description:
//     Initializes the instance of this class.  This routine will
//     allocate resources needed by the instance.  This call will
//     change the static portions of the control block.
//
// Returns:
//     0 if successful, otherwise a formatted ix_error handle 
//
// Comments:
//     Requires: RFIFO slot ids in rfifo_slots[] must be unique.
//               meNumber must be 0 - 5
//               numPorts must be > 0 and < SLOWINGRESS_MAX_NUM_PORTS
//               ports[0] - ports[numPorts-1] must be valid and unique
//               and must be contained within the same MAC
//     Promises: The constructor will setup the rfifo slots for each of 
//               the threads so that rfifo_slots[x] is the slot reserved
//               for threads of the given microengine
//
ix_error SlowIngressHelper::Init( 
        uint32_t meNumber, 
        uint32_t rfifoSlots[NUM_THREADS_PER_MICROENGINE], 
        SRAM_ADDR cntlBlock,
        SRAM_ADDR filterTable,
        uint8_t numPorts,
        uint32_t ports[SLOWINGRESS_MAX_NUM_PORTS] ) {
    DBG_MSG(("SlowIngressHelper::Init(\n"
             "\tmeNumber = %d,\n"
             "\tcntlBlock = 0x%x,\n"
             "\tfilterTable = 0x%x,\n"
             "\tnumPorts = %d)...\n", 
             meNumber, cntlBlock, filterTable, numPorts));

    if ( m_isInitialized ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_UNINIT, 0,
                            "SlowIngressHelper::Init already initialized");
    }
    if ( meNumber >= NUM_MICROENGINES ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                            "SlowIngressHelper::Init "
                            "invalid ME number %d", meNumber);
    }
    if ( (numPorts < 1) || (numPorts > SLOWINGRESS_MAX_NUM_PORTS) ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                            "SlowIngressHelper::Init "
                            "invalid number of ports %d", numPorts);
    }

    ECK(RmGetVirtualAddress(RM_SRAM, (uint8_t **)&m_cntlBlock, cntlBlock));
    ECK(RmGetVirtualAddress(RM_SRAM, (uint8_t **)&m_filterTable, filterTable));
    m_meNumber  = meNumber;

    // Validate that the rfifo slots are unique
    uint32_t i;
    uint32_t _thread;
    int32_t _allRfifoSlots[NUM_MICROTHREADS];
    for ( i = 0; i < NUM_MICROTHREADS; ++i ) {
        _allRfifoSlots[i] = SLOWINGRESS_INVALID_RFIFO;
    }

    for ( i = 0; i < NUM_THREADS_PER_MICROENGINE; ++i ) {
        _thread = i + (NUM_THREADS_PER_MICROENGINE*meNumber);
        // Build and check the rfifo slot
        if ( SLOWINGRESS_INVALID_RFIFO != _allRfifoSlots[_thread]) {
            return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                                "SlowIngressHelper::Init "
                                "duplicate rfifo slot %d",
                                rfifoSlots[i]);
        }
        _allRfifoSlots[_thread] = rfifoSlots[i];
    }

    // Validate the ports and at the same time build up our bitmask
    // and compact version of the port map
    uint32_t _portBitmask = 0;
    uint32_t _mac = ports[0] & 0x38;  // MAC is upper 3 bits of 6 bit
                                      // quantity represented in port number
    for ( i =0; i < numPorts; ++i ) {
        if ( ports[i] > SLOWINGRESS_MAX_PORT ) {
            return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                                "SlowIngressHelper::Init "
                                "invalid port number = %d",
                                ports[i]);
        }

        if ( _portBitmask & (1 << ports[i]) ) {
            return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                                "SlowIngressHelper::Init "
                                "duplicate port number = %d",
                                ports[i]);
        }

        if ( _mac != (ports[i] & 0x38) ) {
            return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                                "SlowIngressHelper::Init "
                                "inconsistent MAC device for port = %d",
                                ports[i]);
        }
        _portBitmask |= 1 << ports[i];
        m_portMap[ports[i]] = i;
    }

    // Initialize our base class so as to allocate space for
    // our linker variables
    ECK( BlockHelper::Init(SLOWINGRESS_NUM_IMPORTVARS_PER_ME) );

    // Initialize the linker variables
#define ADDVAR(meNum, name, val) \
    ECK( this->AddLinkerVar((meNum), (name), (val)) )

    ADDVAR(meNumber, SLOWINGRESS_CONTROL_BLOCK_STR, cntlBlock);
    ADDVAR(meNumber, SLOWINGRESS_MAC_FILTER_TABLE_STR, filterTable);
    ADDVAR(meNumber, SLOWINGRESS_ME_NUMBER_STR, meNumber);
    ADDVAR(meNumber, SLOWINGRESS_CTX0_RFIFO_SLOT_STR, 
           _allRfifoSlots[(meNumber*NUM_THREADS_PER_MICROENGINE)+0]);
    ADDVAR(meNumber, SLOWINGRESS_CTX1_RFIFO_SLOT_STR, 
           _allRfifoSlots[(meNumber*NUM_THREADS_PER_MICROENGINE)+1]);
    ADDVAR(meNumber, SLOWINGRESS_CTX2_RFIFO_SLOT_STR, 
           _allRfifoSlots[(meNumber*NUM_THREADS_PER_MICROENGINE)+2]);
    ADDVAR(meNumber, SLOWINGRESS_CTX3_RFIFO_SLOT_STR, 
           _allRfifoSlots[(meNumber*NUM_THREADS_PER_MICROENGINE)+3]);
    ADDVAR(meNumber, SLOWINGRESS_CTX0_PORT_NUM_STR, ports[0]);
    ADDVAR(meNumber, SLOWINGRESS_CTX1_PORT_NUM_STR, ports[1]);
    ADDVAR(meNumber, SLOWINGRESS_CTX2_PORT_NUM_STR, ports[2]);
    ADDVAR(meNumber, SLOWINGRESS_CTX3_PORT_NUM_STR, ports[3]);

    // Initialize the dynamic portion of the control block
    for ( i = 0; i < numPorts; ++i ) {
        ACK( this->SetFlags( ports[i], SLOWINGRESS_CNTLBLK_FLAGS_DEFAULT ) );
    }
    return 0;
}


//////////////////////////////////////////////////////////////////////////
// Name:  SetFlags
//
// Parameters:
//     port               - The port number on which to set the flags
//     flags              - The flags bitmask
//
// Description:
//     Sets the flags associated with this port.  This call can be made
//     even while the microcode is executing.
//
// Returns:
//     0 if successful, otherwise a formatted ix_error handle 
//
ix_error SlowIngressHelper::SetFlags( uint32_t port, uint32_t flags ) {
    CHECK_INIT;
    CHECK_PORT(port, "SetFlags");
    if ( flags >= INGRESS_FLAGS_LAST_VALID ) {
        return ix_error_new (IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                             "SlowIngressHelper::SetFlags invalid flags 0x%x",
                             flags);
    }
    m_cntlBlock->flags[m_portMap[port]] = flags;
    return 0;
}


//////////////////////////////////////////////////////////////////////////
// Name:  GetFlags
//
// Parameters:
//     port             - The port number on which to retrieve the flags
//     flags            - The actual flags for the given port
//     None
//
// Description:
//     Gets the flags bitmask for the given port
// Returns:
//     0 if successful, otherwise a formatted ix_error handle 
//
ix_error SlowIngressHelper::GetFlags( uint32_t port, uint32_t &flags) {
    CHECK_PORT(port, "GetFlags");
    flags = m_cntlBlock->flags[m_portMap[port]];
    return 0;
}


//////////////////////////////////////////////////////////////////////////
// Name:  AddMacAddrFilter 
//
// Parameters:
//     port             - The port number on which to set
//     macAddr          - MAC Address to add to the filter list
//
// Description:
//     Adds the given MAC address to the filter list.  This call
//     can be made even while the microcode is executing.  This
//     call does not allocate new memory if the list is full.  An
//     error will be returned in this case.  Call AddMacAddrFilterNode
//     to add an addition node (4 MAC addresses) on the end of the
//     chain.
//
// Returns:
//     0 if successful, otherwise a formatted ix_error handle. 
//
// Comments:
//
ix_error SlowIngressHelper::AddMacAddrFilter( uint32_t port,
                                              uint8_t macAddr[6] ) {
    CHECK_INIT;
    CHECK_PORT(port, "AddMacAddrFilter");
    bool duplicate;
    return IngressHelper::AddMacAddrFilter(duplicate, m_filterTable,
                                           macAddr, port);
}


//////////////////////////////////////////////////////////////////////////
// Name:  RemoveMacAddrFilter 
//
// Parameters:
//     port             - The port from which to remove the MAC address
//     macAddr          - MAC Address to remove from the filter list
//
// Description:
//     Removes the given MAC address from the filter list.  This call
//     can be made even while the microcode is executing.  
//     This call will simply mark the slot in the filter list as invalid,
//     without trying to pack the data structure after the removal.
//     Call PackMacAddrFilters to accomplish this task
//
// Returns:
//     0 if successful, otherwise a formatted ix_error handle. 
//
// Comments:
//
ix_error SlowIngressHelper::RemoveMacAddrFilter( uint32_t port,
                                                 uint8_t macAddr[6] ) {
    CHECK_INIT;
    CHECK_PORT(port, "RemoveMacAddrFilter");
    return IngressHelper::RemoveMacAddrFilter(m_filterTable, macAddr, port);
}


//////////////////////////////////////////////////////////////////////////
// Name:  LookupMacAddr 
//
// Parameters:
//     port                 - The port number for the MAC address
//     macAddr              - The MAC address to search for
//
// Description:
//     Searches the MAC address filter list for the given entry
//
// Returns:
//     True if the entry is found, false otherwise
//
// Comments:
//     The port parameter is not validated
bool SlowIngressHelper::LookupMacAddr( uint32_t port, uint8_t macAddr[6] ) {
    CHECK_PORT(port, "LookupMacAddr");
    mac_addr_filter_node_t *node;
    uint16_t pos, prevPos;
    return IngressHelper::LookupMacAddr(&node, pos, prevPos, m_filterTable, 
                                        macAddr, port);
}


//////////////////////////////////////////////////////////////////////////
// Name:  IsPortValid
//
// Parameters:
//     port             - The port number to check for validity w.r.t.
//                        this building block
//
// Description:
//     Test a port to see if it is within the set of assigned ports for
//     this block
//
// Returns:
//     true if the portis valid for this block, false otherwise.
//
bool SlowIngressHelper::IsPortValid( uint32_t port ) {
    if ( port > SLOWINGRESS_MAX_PORT ) {
        return false;
    }
    return m_portMap[port] < SLOWINGRESS_MAX_NUM_PORTS;
}

