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
//    AddMacAddrFilter      - Adds a MAC address to the filter list.
//    RemoveMacAddrFilter   - Removes an existing MAC address from the filter
//                            list
//    LookupMacAddr         - Searches the filter table for a given entry
//    ChainThreads          - Chains two threads together.
//    GetChainedThread      - Gets the thread chained to the given thread.
//    VerifyAndUpdate       - Verifies and finishes writing the state of
//                            the current configuration.  This includes
//                            writing the static variable values (obtained
//                            via GetLinkerVars()) as well as initializing
//                            the state store.
//

#include "ix/asl.h"
#include "ix/res.h"
#include "FastIngressHelper.h"
#include "FastIngressImportVars.h"
#include "ix/microace/rm.h"
#include <assert.h>

#ifdef DEBUG_ME
#include <stdio.h>
#define DBG_MSG(args...) printf(##args)
#else
#define DBG_MSG(args...)
#endif

#define CHECK_INIT \
    if (!m_isInitialized) { \
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_UNINIT, 0,\
                            "FastIngressHelper not initialized"); \
    }

//////////////////////////////////////////////////////////////////////////
// Name: FastIngressHelper 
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
FastIngressHelper::FastIngressHelper() :
    m_cntlBlock(NULL),
    m_filterTable(NULL),
    m_port(FASTINGRESS_MAX_PORT+1),
    m_usedMEs(0),
    m_numThreads(0)
{
    for (int i = 0; i < NUM_MICROTHREADS; ++i) {
        m_threads[i] = FASTINGRESS_INVALID_THREADID;
        m_nextThreads[i] = FASTINGRESS_INVALID_THREADID;
    }
}


//////////////////////////////////////////////////////////////////////////
// Name:  Init 
//
// Parameters:
//     numThreads       - The number of threads to be used by this
//                        block
//     threads[]        - An array of the thread ids associated
//                        with this MEB.
//     rfifo_slots[]    - An array of rfifo slots available to
//                        the threads. Must be the same size as
//                        threads.
//     cntlBlock        - A pointer to the control block.
//     filterTable      - A pointer to the filter table
//     port             - The port number (including the MAC device
//                        number as specified on the IX bus)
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
//     Requires: numThreads must be less than NUM_MICROTHREADS
//               All thread ids in threads[] must be less than 
//               NUM_MICROTHREADS
//               Thread ids in threads[] must be unique.
//               RFIFO slot ids in rfifo_slots[] must be unique.
//     Promises: The constructor will setup the rfifo slots for each of 
//               the threads so that rfifo_slots[x] is the slot reserved
//               for thread[x]
//
ix_error FastIngressHelper::Init( uint32_t numThreads, 
                                  uint32_t threads[], 
                                  uint32_t rfifoSlots[], 
                                  SRAM_ADDR cntlBlock,
                                  SRAM_ADDR filterTable,
                                  uint32_t port ) {
    DBG_MSG("FastIngressHelper::Init(\n"
            "\tnumThreads = %d,\n"
            "\tcntlBlock = 0x%x,\n"
            "\tfilterTable = 0x%x,\n"
            "\tport = %d)...\n", numThreads, cntlBlock, filterTable, port);

    ix_error e;
    if ( m_isInitialized) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_UNINIT, 0,
                            "FastIngressHelper::Init already initialized");
    }
    if ( (numThreads > NUM_MICROTHREADS) || 
         (numThreads > FASTINGRESS_MAX_NUM_THREADS) ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                            "FastIngressHelper::Init "
                            "invalid number of threads %d",
                            numThreads);
    }
    if ( port > FASTINGRESS_MAX_PORT ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                            "FastIngressHelper::Init "
                            "invalid port number %d",
                            port);
    }

    e = RmGetVirtualAddress(RM_SRAM, (uint8_t **)&m_cntlBlock, cntlBlock);
    if (e) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_STOP, e,
                            "FastIngressHelper::Init failed to find"
                            " control block pointer\n");
    }
    e = RmGetVirtualAddress(RM_SRAM, (uint8_t **)&m_filterTable, filterTable);
    if (e) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_STOP, e,
                            "FastIngressHelper::Init failed to find"
                            " filter table pointer\n");
    }
    m_port          = port;
    m_numThreads    = numThreads;

    // Find out how many microengines we span, this will tell us how
    // many linker variable slots to reserve, at the same time we might
    // as well verify the validity of the threads and rfifo slots arrays
    uint32_t i;
    int32_t _usedThreads = 0;
    int32_t _allRfifoSlots[NUM_MICROTHREADS];
    for ( i = 0; i < NUM_MICROTHREADS; ++i ) {
        _allRfifoSlots[i] = FASTINGRESS_INVALID_RFIFO;
    }

    for ( i = 0; i < numThreads; ++i ) {
        // Check that the thread id is valid
        if ( threads[i] >= NUM_MICROTHREADS ) {
            return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                                "FastIngressHelper::Init "
                                "invalid thread id[%d] %d",
                                i, threads[i]);
        }

        // Check for duplicate thread id
        if ( _usedThreads & ( 1 << threads[i] ) ) {
            return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                                "FastIngressHelper::Init "
                                "duplicate thread id %d",
                                threads[i]);
        }
        _usedThreads |= 1 << threads[i];
        m_usedMEs     |= 1 << (threads[i] / NUM_THREADS_PER_MICROENGINE);

        // Build and check the rfifo slot
        if ( FASTINGRESS_INVALID_RFIFO != _allRfifoSlots[threads[i]] ) {
            return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                                "FastIngressHelper::Init "
                                "duplicate rfifo slot %d",
                                rfifoSlots[i]);
        }
        _allRfifoSlots[threads[i]] = rfifoSlots[i];
        m_threads[i] = threads[i];
    }

    // Count how many MEs are used so we can initialize the base class
    // and allocate space for our linker variables
    int32_t numMEsUsed = 0;
    for (i = 0; i < NUM_MICROENGINES; ++i) {
        if (m_usedMEs & (1 << i)) {
            ++numMEsUsed;
        }
    }
    DBG_MSG("\tnumMEsUsed = %d\n", numMEsUsed); 

    if ((e = BlockHelper::Init(numMEsUsed * 
                               FASTINGRESS_NUM_IMPORTVARS_PER_ME))) {
        return e;
    }
    DBG_MSG("\tInitialized base class with %d variables\n", 
            numMEsUsed * FASTINGRESS_NUM_IMPORTVARS_PER_ME);

    // Initialize the linker variables
#define ADDVAR(meNum, name, val) \
    if ((e = this->AddLinkerVar((meNum), (name), (val)))) { \
        return e; \
    }
    for (i = 0; i < NUM_MICROENGINES; ++i) {
        if (m_usedMEs & (1 << i)) {
            ADDVAR(i, FASTINGRESS_CONTROL_BLOCK_STR, cntlBlock);
            ADDVAR(i, FASTINGRESS_MAC_FILTER_TABLE_STR, filterTable);
            ADDVAR(i, FASTINGRESS_ME_NUMBER_STR, i);
            ADDVAR(i, FASTINGRESS_PORT_NUM_STR, port);
            ADDVAR(i, FASTINGRESS_FIRST_THREAD_STR, 
                   FASTINGRESS_INVALID_THREADID);
            ADDVAR(i, FASTINGRESS_CTX0_SLOT_NUM_STR, 0);
            ADDVAR(i, FASTINGRESS_CTX1_SLOT_NUM_STR, 0);
            ADDVAR(i, FASTINGRESS_CTX2_SLOT_NUM_STR, 0);
            ADDVAR(i, FASTINGRESS_CTX3_SLOT_NUM_STR, 0);
            ADDVAR(i, FASTINGRESS_NUM_SLOTS_STR, numThreads);
            ADDVAR(i, FASTINGRESS_CTX0_NEXT_THREAD_STR, 
                   FASTINGRESS_INVALID_THREADID);
            ADDVAR(i, FASTINGRESS_CTX1_NEXT_THREAD_STR, 
                   FASTINGRESS_INVALID_THREADID);
            ADDVAR(i, FASTINGRESS_CTX2_NEXT_THREAD_STR, 
                   FASTINGRESS_INVALID_THREADID);
            ADDVAR(i, FASTINGRESS_CTX3_NEXT_THREAD_STR, 
                   FASTINGRESS_INVALID_THREADID);
            ADDVAR(i, FASTINGRESS_CTX0_RFIFO_SLOT_STR, 
                   _allRfifoSlots[(i*NUM_THREADS_PER_MICROENGINE)+0]);
            ADDVAR(i, FASTINGRESS_CTX1_RFIFO_SLOT_STR, 
                   _allRfifoSlots[(i*NUM_THREADS_PER_MICROENGINE)+1]);
            ADDVAR(i, FASTINGRESS_CTX2_RFIFO_SLOT_STR, 
                   _allRfifoSlots[(i*NUM_THREADS_PER_MICROENGINE)+2]);
            ADDVAR(i, FASTINGRESS_CTX3_RFIFO_SLOT_STR, 
                   _allRfifoSlots[(i*NUM_THREADS_PER_MICROENGINE)+3]);
        }
    }
    DBG_MSG("\tAdded all variables with default values\n");

    // Initialize the dynamic portion of the control block
    this->SetFlags( FASTINGRESS_CNTLBLK_FLAGS_DEFAULT );
    DBG_MSG("\tcntlBlk pointer found = %p\n", m_cntlBlock);

    // Write the state to invalid except for the last slot,
    // which is valid
    for ( i = 0; i < numThreads-1; ++i ) {
        m_cntlBlock->state_store[i].valid = 0;
        m_cntlBlock->state_store[i].discard = 0;
        m_cntlBlock->state_store[i].sop_seq = 0;
        m_cntlBlock->state_store[i].reserved= 0;
        m_cntlBlock->state_store[i].mpkt_count = 0;
        m_cntlBlock->state_store[i].buf_handle = IX_BUFFER_NULL;
    }
    m_cntlBlock->state_store[i].valid = 1;
    m_cntlBlock->state_store[i].discard = 0;
    m_cntlBlock->state_store[i].sop_seq = 0;
    m_cntlBlock->state_store[i].reserved= 0;
    m_cntlBlock->state_store[i].mpkt_count = 0;
    m_cntlBlock->state_store[i].buf_handle = IX_BUFFER_NULL;

    // Write the SOP/EOP state to empty
    for ( i = 0; i < 16; ++i ) {
        m_cntlBlock->sop_eop_state_store[i] = 0;
    }
    DBG_MSG("\tInitialized the state store\n");
    return 0;
}


//////////////////////////////////////////////////////////////////////////
// Name:  SetFlags
//
// Parameters:
//   flags              - The flags bitmask
//
// Description:
//     Sets the flags associated with this port.  This call can be made
//     even while the microcode is executing.
//
// Returns:
//     0 if successful, otherwise a formatted ix_error handle 
//
ix_error FastIngressHelper::SetFlags( uint32_t flags ) {
    CHECK_INIT;
    if ( flags >= INGRESS_FLAGS_LAST_VALID ) {
        return ix_error_new (IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                             "FastIngressHelper::SetFlags invalid flags 0x%x",
                             flags);
    }
    m_cntlBlock->flags = flags;
    return 0;
}


//////////////////////////////////////////////////////////////////////////
// Name:  GetFlags
//
// Parameters:
//     None
//
// Description:
//     Gets the flags bitmask.
// Returns:
//     The flags bitmask.
//
uint32_t FastIngressHelper::GetFlags() {
    return m_cntlBlock->flags;
}


//////////////////////////////////////////////////////////////////////////
// Name:  AddMacAddrFilter 
//
// Parameters:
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
ix_error FastIngressHelper::AddMacAddrFilter( uint8_t macAddr[6] ) {
    CHECK_INIT;
    bool duplicate;
    return IngressHelper::AddMacAddrFilter(duplicate, m_filterTable, 
                                           macAddr, m_port);
}


//////////////////////////////////////////////////////////////////////////
// Name:  RemoveMacAddrFilter 
//
// Parameters:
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
ix_error FastIngressHelper::RemoveMacAddrFilter( uint8_t macAddr[6] ) {
    CHECK_INIT;
    return IngressHelper::RemoveMacAddrFilter(m_filterTable, macAddr, m_port);
}


//////////////////////////////////////////////////////////////////////////
// Name:  LookupMacAddr 
//
// Parameters:
//     macAddr      - The MAC address to seach for
//
// Description:
//     Searches the MAC address filter table for the given entry
//
// Returns:
//     true if the MAC address is in the table, false otherwise
//
// Comments:
//
bool FastIngressHelper::LookupMacAddr( uint8_t macAddr[6] ) {
    CHECK_INIT;
    mac_addr_filter_node_t *node;
    uint16_t pos, prevPos;
    return IngressHelper::LookupMacAddr(&node, pos, prevPos, m_filterTable, 
                                        macAddr, m_port);
}


//////////////////////////////////////////////////////////////////////////
// Name:  ChainThreads
//
// Parameters:
//     firstThread               - The thread ID of the thread to be
//                                 chained before secondThread.
//     secondThread              - The thrad ID of the thread to be
//                                 chained after firstThread.
//
// Description:
//     Chains firstThread to secondThread. Both threads must be within
//     the list of threads associated with this block. The first call
//     made to the ChainThreads will set the firstThread to the
//     absolute first thread of the block.
//
// Returns:
//     None
//
// Comments:
//     Requires: firstThread must be in the set of threads for this MEB.
//               secondThread must be in the set of threads for this MEB.
//
ix_error FastIngressHelper::ChainThreads( uint32_t firstThread, 
                                          uint32_t secondThread ) {
    CHECK_INIT;
    if ( !IsThreadValid( firstThread ) ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                            "FastIngressHelper::ChainThreads invalid thread %d",
                            firstThread);
    }
    if ( !IsThreadValid( secondThread ) ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                            "FastIngressHelper::ChainThreads invalid thread %d",
                            secondThread);
    }
    if ( GetFirstThreadId() == FASTINGRESS_INVALID_THREADID ) {
        for (int i = 0; i < NUM_MICROENGINES; ++i) {
            if (m_usedMEs & (1 << i)) {
                BlockHelper::ModifyLinkerVar(i, FASTINGRESS_FIRST_THREAD_STR,
                                             firstThread);
            }
        }
    }
    m_nextThreads[firstThread] = secondThread;
    return 0;
}


//////////////////////////////////////////////////////////////////////////
// Name:  GetChainedThread
//
// Parameters:
//     firstThread          - The thread ID to find the pair for.
//
// Description:
//     Gets the thread chained after the given thread.
//
// Returns:
//     The thread ID chained after firstThread.
//
// Comments:
//     Requires: firstThread must be in the set of threads for this MEB.
//               A thread must be chained to firstThread.
//
ix_error FastIngressHelper::GetChainedThread( uint32_t firstThread,
                                              uint32_t &nextThread ) {
    CHECK_INIT;
    if ( !IsThreadValid( firstThread ) ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                            "FastIngressHelper::GetChainedThread "
                            "invalid thread %d",
                            firstThread);
    }
    nextThread = m_nextThreads[firstThread];
    
    if ( nextThread == FASTINGRESS_INVALID_THREADID ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                            "FastIngressHelper::GetChainedThread "
                            "firstThread no chained");
    }
    return 0;
}


//////////////////////////////////////////////////////////////////////////
// Name:  VerifyAndUpdate 
//
// Parameters:
//     None
//
// Description:
//     Verifies and finishes writing the state of the current
//     configuration.  This includes writing the static variable
//     values (obtained by GetXXXLinkerVar()) as well as initializing the
//     state store
//
// Returns:
//     0 if successful, otherwise a formatted ix_error handle 
//
ix_error FastIngressHelper::VerifyAndUpdate() {
    CHECK_INIT;
    // First make sure there is a valid first thread id.
    // It could be invalid for two reasons, the first thread id might not
    // have been set yet or the first thread id in the control block may
    // contain garbage data.
    uint32_t _firstThread = GetFirstThreadId();
    if ( _firstThread > NUM_MICROTHREADS || 
         _firstThread == FASTINGRESS_INVALID_THREADID ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                            "FastIngressHelper::VerifyAndUpdate "
                            "invalid firstThread in configuration");
    }

    // Initialize the thread count to 1. This is the total number of
    // threads in the chain. It is initialized to 1 since the first thread
    // has already been considered.
    uint8_t _threadCount = 1;
    
    // Now prime the loop by getting the first next thread.
    uint32_t _currentThread;
    ix_error e = GetChainedThread( _firstThread, _currentThread );
    if (e) {
        return e;
    }

    // Traverse the thread chain. If this succeeds then the chain MAY
    // be setup properly. There will still be some post loop processing.
    // Reasons that the traversal may fail are:
    //   One of the next thread pointers is out of range.
    //   There is a cycle within the chain and it never gets back to the 
    //   beginning.
    //
    // Write the slot numbers array as we go
    if ((e = this->ModifySlotNumForThread(_firstThread, _threadCount-1))) {
        return e;
    }
    if ((e = this->ModifyNextThreadForThread(_firstThread, _currentThread))) {
        return e;
    }

    while ( _currentThread != _firstThread ) {
        _threadCount++;

        // Write the slot numbers array as we go
        if ((e = this->ModifySlotNumForThread(_currentThread, 
                                              _threadCount-1))) {
            return e;
        }

        if ( _currentThread > NUM_MICROTHREADS ||
             _currentThread == FASTINGRESS_INVALID_THREADID ) {
            return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                                "FastIngressHelper::VerifyAndUpdate invalid "
                                "chain at thread = %d", _currentThread);
        }
        if ( _threadCount > m_numThreads ) {
            return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_OOR, 0,
                                "FastIngressHelper::VerifyAndUpdate invalid "
                                "chain: too many threads");
        }
        
        uint32_t _prevThread = _currentThread;
        if ((e = GetChainedThread( _prevThread, _currentThread ))) {
            return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_RANGE, 0,
                                "FastIngressHelper::VerifyAndUpdate invalid "
                                "chain thread = %d", _currentThread);
        }
        if ((e = this->ModifyNextThreadForThread(_prevThread, 
                                                 _currentThread))) {
            return e;
        }
            
    }

    // So the loop succeeded, this just means that there was some
    // chain thru the threads. There is still the chance that the
    // chain is incomplete, ie not all threads are in the chain.
    if ( _threadCount < m_numThreads ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_OOR, 0,
                            "FastIngressHelper::VerifyAndUpdate "
                            "invalid chain, not all threads used");
    }
    return 0;
}


//////////////////////////////////////////////////////////////////////////
// Name:  IsThreadValid
//
// Parameters:
//     IN:  uint32_t thread - The thread to check.
//
// Description:
//     Test a thread id to see if it is within the set of assigned
//     threads for this MEB.
//
// Returns:
//     true if the thread id is valid for this MEB, false otherwise.
//
bool FastIngressHelper::IsThreadValid( uint32_t thread ) {
    for ( int i = 0; i < m_numThreads; ++i ) {
        if ( (unsigned int)m_threads[i] == thread ) {
            return true;
        }
    }
    return false;
}


//////////////////////////////////////////////////////////////////////////
// Name:  GetFirstThreadId
//
// Parameters:
//     None
//
// Description:
//     Gets the first thread id stored in the control block.
//
// Returns:
//     The first thread id.
//
uint32_t FastIngressHelper::GetFirstThreadId() {
    uint32_t _thread;
    ix_error error;

    error = this->GetLinkerVar(m_threads[0] / NUM_THREADS_PER_MICROENGINE,
                               FASTINGRESS_FIRST_THREAD_STR, _thread);

    assert(!error);
    return _thread;
}


//////////////////////////////////////////////////////////////////////////
// Name:  ModifySlotNumForThread 
//
// Parameters:
//     threadID         - The thread ID for which the slot number
//                        linker variable will be modified
//     slotNum          - The slot number to be set
//
// Description:
//     Computes the microengine number and context from the thread ID
//     and modifies the slot number value to the given value
//
// Returns:
//     0 if successful, otherwise a formatted ix_error handle
//
ix_error FastIngressHelper::ModifySlotNumForThread( uint32_t threadID,
                                                    uint32_t slotNum ) {
    CHECK_INIT;
    uint8_t meNum = threadID / NUM_THREADS_PER_MICROENGINE;
    switch (threadID % NUM_THREADS_PER_MICROENGINE) {
        case 0:
            return this->ModifyLinkerVar(meNum, FASTINGRESS_CTX0_SLOT_NUM_STR,
                                         slotNum);
        case 1:
            return this->ModifyLinkerVar(meNum, FASTINGRESS_CTX1_SLOT_NUM_STR,
                                         slotNum);
        case 2:
            return this->ModifyLinkerVar(meNum, FASTINGRESS_CTX2_SLOT_NUM_STR,
                                         slotNum);
        case 3:
            return this->ModifyLinkerVar(meNum, FASTINGRESS_CTX3_SLOT_NUM_STR,
                                         slotNum);
    }
    return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_UNSPECIFIED, 0,
                        "FastIngressHelper::ModifySlotNumForThread "
                        "inconsitent internal state");
}


//////////////////////////////////////////////////////////////////////////
// Name:  ModifyNextThreadForThread 
//
// Parameters:
//     threadID         - The thread ID for which the next thread number
//                        linker variable will be modified
//     nextThread       - The next thread number to be set
//
// Description:
//     Computes the microengine number and context from the thread ID
//     and modifies the next thread number value to the given value
//
// Returns:
//     0 if successful, otherwise a formatted ix_error handle
//
ix_error FastIngressHelper::ModifyNextThreadForThread( uint32_t threadID,
                                                       uint32_t nextThread ) {
    CHECK_INIT;
    uint8_t meNum = threadID / NUM_THREADS_PER_MICROENGINE;
    switch (threadID % NUM_THREADS_PER_MICROENGINE) {
        case 0:
            return this->ModifyLinkerVar(meNum, 
                                         FASTINGRESS_CTX0_NEXT_THREAD_STR,
                                         nextThread);
        case 1:
            return this->ModifyLinkerVar(meNum, 
                                         FASTINGRESS_CTX1_NEXT_THREAD_STR,
                                         nextThread);
        case 2:
            return this->ModifyLinkerVar(meNum, 
                                         FASTINGRESS_CTX2_NEXT_THREAD_STR,
                                         nextThread);
        case 3:
            return this->ModifyLinkerVar(meNum, 
                                         FASTINGRESS_CTX3_NEXT_THREAD_STR,
                                         nextThread);
    }
    return ix_error_new(IX_ERROR_LEVEL_LOCAL, IX_ERROR_STOP, 0,
                        "FastIngressHelper::ModifyNextThreadForThread "
                        "inconsitent internal state");
}
