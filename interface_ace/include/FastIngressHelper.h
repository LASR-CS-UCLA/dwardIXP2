//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// FastIngressHelper
//
// Description:
//    This file contains the definition of the FastIngressHelper class.
//    This class helps to maintain the control block associated with the
//    FastIngress source building block.  
//
// Contents:
//    FastIngressHelper     - Construct an uninitialized instance.
//    Init                  - Initializes the instance of this class.
//    SetFlags              - Sets the flags associated with the port.
//    GetFlags              - Gets the flags bitmask.
//    AddMacAddrFilter      - Adds a MAC address to the filter table.
//    RemoveMacAddrFilter   - Removes an existing MAC address from the filter
//                            table 
//    LookupMacAddr         - Searches the MAC address filter table for
//                            a given entry
//    ChainThreads          - Chains two threads together.
//    GetChainedThread      - Gets the thread chained to the given thread.
//    VerifyAndUpdate       - Verifies and finishes writing the state of
//                            the current configuration.  This includes
//                            writing the static variable values (obtained
//                            via GetLinkerVars()) as well as initializing
//                            the state store.
//

#ifndef _FASTINGRESSHELPER_H_
#define _FASTINGRESSHELPER_H_

#include "IngressHelper.h"
#include "FastIngressControlBlock.h"


//////////////////////////////////////////////////////////////////////////////
// Class: FastIngressHelper
//
// Description:
//    This class encapsulates the format of the FastIngress control block.
//    Changes to the static portion of the control block (as signified by 
//    the comments in each method) will only change the list of necessary
//    linker variables.  It is the responsiblity of the user of the
//    instances of this class to properly import these linker variables
//    into the microcode.
//
//    This class is not thread-safe
class FastIngressHelper : public IngressHelper {
public:

    //////////////////////////////////////////////////////////////////////////
    // Name:  FastIngressHelper
    //
    // Description:
    //     Creates an unintialized instance of this class.  The Init method
    //     must be called before any other operations are performed on the
    //     class.  This design choice is due to the lack of exception support
    //     in the runtime.
    FastIngressHelper();
    
    //////////////////////////////////////////////////////////////////////////
    // Name:  Init 
    //
    // Description:
    //     Initializes the instance of this class.  This routine will 
    //     allocate resources needed by the instance.  This call will
    //     change the static portions of the control block.
    ix_error Init( uint32_t numThreads, uint32_t threads[],
                   uint32_t rfifoSlots[], SRAM_ADDR cntlBlock,
                   SRAM_ADDR filterTable, uint32_t port );

    //////////////////////////////////////////////////////////////////////////
    // Name:  SetFlags
    //
    // Description:
    //     Sets the flags associated with this port.  This call can be
    //     made even while the microcode is executing.  The valid flags
    //     are PROMISC, ALLMULTI and UP
    ix_error SetFlags( uint32_t flags );

    //////////////////////////////////////////////////////////////////////////
    // Name:  GetFlags
    //
    // Description:
    //     Gets the flags bitmask.
    uint32_t GetFlags();
    
    //////////////////////////////////////////////////////////////////////////
    // Name:  AddMacAddrFilter 
    //
    // Description:
    //     Adds the given MAC address to the filter list (i.e., the list
    //     of acceptable MAC addresses).  This call can be made even while
    //     the microcode is executing.
    ix_error AddMacAddrFilter( uint8_t macAddr[6] );

    //////////////////////////////////////////////////////////////////////////
    // Name:  RemoveMacAddrFilter 
    //
    // Description:
    //     Remove an existing MAC address from the filter list
    ix_error RemoveMacAddrFilter( uint8_t macAddr[6] );

    //////////////////////////////////////////////////////////////////////////
    // Name:  LookupMacAddr 
    //
    // Description:
    //     Searches the MAC filter table for the given MAC address
    bool LookupMacAddr( uint8_t macAddr[6] );
    
    //////////////////////////////////////////////////////////////////////////
    // Name:  ChainThreads
    //
    // Description:
    //     Chains firstThread to secondThread. Both threads must be within
    //     the list of threads associated with this block. The first call
    //     made to the ChainThreads will set the firstThread to the
    //     absolute first thread of the block.
    //
    ix_error ChainThreads( uint32_t firstThread, uint32_t secondThread );

    //////////////////////////////////////////////////////////////////////////
    // Name:  GetChainedThread
    //
    // Description:
    //     Gets the thread chained after the given thread.
    //
    ix_error GetChainedThread( uint32_t firstThread, uint32_t &nextThread ); 

    //////////////////////////////////////////////////////////////////////////
    // Name: VerifyAndUpdate 
    //
    // Description:
    //     Verifies and finishes writing the state of the current
    //     configuration.  This includes writing the static variable values
    //     (obtained by GetXXXLinkerVar()) as well as initializing the state
    //     store.
    ix_error VerifyAndUpdate();
    
protected:

    //////////////////////////////////////////////////////////////////////////
    // Name:  IsThreadValid
    //
    // Description:
    //     Test a thread id to see if it is within the set of assigned
    //     threads for this block.
    //
    bool IsThreadValid( uint32_t thread );

    //////////////////////////////////////////////////////////////////////////
    // Name:  GetFirstThreadId
    //
    // Description:
    //     Gets the first thread id stored in the control block.
    //
    uint32_t GetFirstThreadId();
    
    //////////////////////////////////////////////////////////////////////////
    // Name:  ModifySlotNumForThread 
    //
    // Description:
    //     Given a thread ID, computes the microengine number and
    //     context and sets the slot number to the given value
    //
    ix_error ModifySlotNumForThread( uint32_t threadID, uint32_t slotNum );
    
    //////////////////////////////////////////////////////////////////////////
    // Name:  ModifyNextThreadForThread 
    //
    // Description:
    //     Given a thread ID, computes the microengine number and
    //     context and sets the next thread number to the given
    //     value
    ix_error ModifyNextThreadForThread( uint32_t threadID, 
                                        uint32_t nextThread );

protected:
    fast_ingress_control_block_t   *m_cntlBlock;
    mac_addr_filter_node_t         *m_filterTable;
    uint32_t                        m_port;
    uint8_t                         m_usedMEs;
    uint8_t                         m_numThreads;
    int                             m_threads[NUM_MICROTHREADS];
    uint8_t                         m_nextThreads[NUM_MICROTHREADS];
};

#endif // _FASTINGRESSHELPER_H_
