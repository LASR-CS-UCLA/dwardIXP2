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
//    AddMacAddrFilter      - Adds a MAC address to the filter table.
//    RemoveMacAddrFilter   - Removes an existing MAC address from the filter
//                            table 
//    LookupMacAddr         - Searches the MAC address filter table
//

#ifndef _SLOWINGRESSHELPER_H_
#define _SLOWINGRESSHELPER_H_

#include "IngressHelper.h"
#include "SlowIngressControlBlock.h"

//////////////////////////////////////////////////////////////////////////////
// Class: SlowIngressHelper
//
// Description:
//    This class encapsulates the format of the SlowIngress control block.
//    Changes to the static portion of the control block (as signified by 
//    the comments in each method) will only change the list of necessary
//    linker variables.  It is the responsiblity of the user of the
//    instances of this class to properly import these linker variables
//    into the microcode.
//    
//    This class is not thread-safe
class SlowIngressHelper : public IngressHelper {
public:

    //////////////////////////////////////////////////////////////////////////
    // Name: SlowIngressHelper 
    //
    // Description:
    //     Creates an uninitialized instance of this class.  This Init
    //     method must be called before any other operations are performed
    //     on the instance of the class.  This design choice is due to the
    //     lack of exception support in the runtime.
    SlowIngressHelper();

    //////////////////////////////////////////////////////////////////////////
    // Name:  Init 
    //
    // Description:
    //     Initializes the instance of this class.  This routine will 
    //     allocate resources needed by the instance.  This call will
    //     change the static portions of the control block.
    ix_error Init( uint32_t meNumber, 
                   uint32_t rfifoSlots[NUM_THREADS_PER_MICROENGINE],
                   SRAM_ADDR cntlBlock,
                   SRAM_ADDR filterTable,
                   uint8_t  numPorts,
                   uint32_t ports[SLOWINGRESS_MAX_NUM_PORTS] );

    //////////////////////////////////////////////////////////////////////////
    // Name:  SetFlags 
    //
    // Description:
    //     Sets the flags associated with the given port.  This call
    //     can be made even while the microcode is executing.  The valid
    //     flags are PROMISC, ALLMULTI and UP
    ix_error SetFlags( uint32_t port, uint32_t flags );

    //////////////////////////////////////////////////////////////////////////
    // Name:  GetFlags 
    //
    // Description:
    //      Gets the flags bitmask for the given port
    ix_error GetFlags( uint32_t port, uint32_t &flags );


    //////////////////////////////////////////////////////////////////////////
    // Name:  AddMacAddrFilter 
    //
    // Description:
    //     Adds the given MAC address to the filter list (i.e., the list
    //     of acceptable MAC addresses).  This call can be made even while
    //     the microcode is executing.
    ix_error AddMacAddrFilter( uint32_t port, uint8_t macAddr[6] );

    //////////////////////////////////////////////////////////////////////////
    // Name:  RemoveMacAddrFilter 
    //
    // Description:
    //     Remove an existing MAC address from the filter list
    ix_error RemoveMacAddrFilter( uint32_t port, uint8_t macAddr[6] );

    //////////////////////////////////////////////////////////////////////////
    // Name:  LookupMacFilter 
    //
    // Description:
    //     Searches the MAC address filter table for the given entry
    bool LookupMacAddr( uint32_t port, uint8_t macAddr[6] );
    
protected:

    //////////////////////////////////////////////////////////////////////////
    // Name:  IsPortValid
    //
    // Description:
    //     Test a port to see if it is within the set of assigned
    //     ports for this block.
    //
    bool IsPortValid( uint32_t port );

protected:
    slow_ingress_control_block_t   *m_cntlBlock;
    mac_addr_filter_node_t         *m_filterTable;
    uint8_t                         m_meNumber;
    uint8_t                         m_portMap[SLOWINGRESS_MAX_PORT];
};

#endif //_SLOWINGRESSHELPER_H_
