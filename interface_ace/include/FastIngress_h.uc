//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// FastIngress_h
//
// Description:
//    This file contains the FastIngress source building block.  This
//    building block, like all others, is externally available through
//    the FastIngress() and FastIngress_Init() macros.
//
//    A single FastIngress block can be used to deal with one
//    physical interface (presumably Gigabit Ethernet in the case of the
//    evaluation board).  The term "Fast" is used in the context of
//    the type of recieve requests issued.  I.e., "Fast port" recieve
//    requests are issued by this block.
//
// Contents:
//    FastIngress_Init()        - Should be called once, and only once,
//                                before any calls to FastIngress(...)
//                                are made
//    FastIngress()             - The actual source building block.
//                                This block returns no exceptions and
//                                returns one of the INGRESS_RET_XXXX
//                                values based on the classification
//                                of the Ethernet II type.  See
//                                _Ingress_Classify
//
// Assumptions:
//    These macros require the control block (static linker variables
//    and SRAM memory) to be properly initialized and available.
//    Refer to the IXA SDK 2.0 Ingress building blocks internal design document
//    and/or the FastIngressHelper class.

#include "stdmac.uc"
#include "dram.uc"
#include "field.uc"
#include "xbuf.uc"

#include "Ingress_h.uc"
#include "FastIngressControlBlock.h"
#include "RegisterMap_h.uc"
#include "Buf_h.uc"
#include "Utils_h.uc"

// Debuging macro
#macro INCR_PKT_CNTR(buffer_handle, port)
#ifdef DEBUG_INGRESS
    .local addr
        .if (buffer_handle != IX_BUFFER_NULL)
            move(addr, port)
            scratch[incr, --, addr, 0, 1]
        .endif
    .endlocal
#endif
#endm

#macro CHECK_AND_WAIT(signal_name)
    br_!signal[signal_name, wait#]
    br[no_wait#]
wait#:
    ctx_arb[signal_name]
no_wait#:
#endm

//////////////////////////////////////////////////////////////////////////////
// IMPORTED VARIABLES (static control block)
//////////////////////////////////////////////////////////////////////////////
#include "FastIngressImportVars.h"

//////////////////////////////////////////////////////////////////////////////
// PUBLIC INTERFACE
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// Function: FastIngress_Init
//
// Parameters:
//    None
//
// Description:
//    This routine performs the one-time initialization for the FastIngress
//    source block.  It must be called only once and before FastIngress
//    is invoked for the first time.  The code bootstraps the processing
//    chains, i.e., it signals the first thread in the chain so that it
//    does not get "stuck" waiting for a signal from its previous thread.
//
// Returns:
//    N/A
//
// Context:
//
// Comments:
#macro FastIngress_Init()
; #macro FastIngress_Init()
.local myTID
    ; Setup the thread id global register so that we don't have to do
    ; it each and every time through the dispatch loop
    thread_id(myTID, ME_NUMBER)
    DL_SetThreadID(myTID)

    critsect_init(@_fastingress_req_inflight)
    immed32(_fastingress_next_bufhandle, IX_BUFFER_NULL)

    ; Signal the first thread to bootstrap the FastIngress chaining
    .if (myTID == _FAST_INGRESS_FIRST_THREAD)
    
        // We require explicit thread mode and the workbench back end
        // seems to clear this
        #ifdef INIT_RCV_RDY_CTL
        .local $xfer
            immed32[$xfer, 0x4000]
            csr[write, $xfer, rcv_rdy_ctl], ctx_swap
        .endlocal
        #endif

        ; Signal the first thread to bootstrap the FastIngress chaining
        _Signal(myTID)

        ; Increment the enqueue sequence number since it should start at 1
        #if (_FAST_INGRESS_SEQ_NUM == 1)
            fast_wr[1, incr_enq_num1]
        #endif
        #if (_FAST_INGRESS_SEQ_NUM == 2)
            fast_wr[1, incr_enq_num2]
        #endif
    .endif
.endlocal
#endm


//////////////////////////////////////////////////////////////////////////////
// Function: FastIngress
//
// Parameters:
//    None, but the "global" dl_buffer_handle variable will be set to either 
//    IX_BUFFER_NULL or a valid buffer handle.
//
// Description:
//    This routine is the processing block of all the threads cooperating
//    to reassemble incoming packets on the given gigabit Ethernet port.
//
//    It is required that the controller writes all of the state slots to
//    be invalid except for the last slot, which should be valid.
//
// Returns:
//    A valid buffer handle, with a dl_next_block of 
//      INGRESS_RET_IP
//      INGRESS_RET_ARP
//      INGRESS_RET_UNKNOWN
//    and never an exception or exception code
//
// Context:
//
// Comments:
//    It is required the FastIngress_Init() be invoked once, and only once
//    before this macro is ever called.
#macro FastIngress()
; #macro FastIngress()
.local state_store_addr mac_addr_filters_addr rfifo_slot slot_num prev_slot_num next_thread flags rcv_cntrl
    ; Assume we will fail on this pass
    immed32(dl_buffer_handle, IX_BUFFER_NULL)

    .local $next_buf $flags myTID
        ; See if we can pre-allocate a buffer handle
        .if (_fastingress_next_bufhandle == IX_BUFFER_NULL)
            sram[pop, $next_buf, _fastingress_next_bufhandle, 0, IX_STACK_BUFFERS]
        .endif

        ; Load various portions of our control block into local registers
        _FastIngress_SetupControlBlockVals(state_store_addr, mac_addr_filters_addr, rfifo_slot, slot_num, prev_slot_num, next_thread, $flags, ctx_swap)

        ; Wait for a signal telling me to run
        CHECK_AND_WAIT(inter_thread)

        ; Issue the receive request and wait for it to complete
        DL_GetThreadID(myTID)
        critsect_enter(@_fastingress_req_inflight)
        Ingress_IssueRcvReq(_FAST_INGRESS_PORT, myTID, rfifo_slot, _FAST_INGRESS_SEQ_NUM)
        ;  Signal our next thread to run.  
        // This can occur anytime after the
        // issuing of the receive request, however its placement (timing)
        // can have significant impacts on performance
        _Signal(next_thread)
        Ingress_WaitForRcvReq(rcv_cntrl)
  
        ; If necessary, wait for the read of the flags, 
        ; and potentially the pop, to complete
        // Uncomment the following if you use sig_done in the SetupControlBlock
        // call above.  Right now the timing is that it is faster without this
        //CHECK_AND_WAIT(sram)
        move(flags, $flags)

        ; See if we were able to pre-allocate a buffer
        .if (_fastingress_next_bufhandle == IX_BUFFER_NULL)
            .local sentinal
                immed32(sentinal, IX_SRAM_STACK_SENTINAL)
                .if (sentinal != $next_buf)
                    move(_fastingress_next_bufhandle, $next_buf)
                .endif
            .endlocal
        .endif
    .endlocal

    ;  Check for canceled rcv request
    // This occurs because we are issuing fast (i.e., speculative) rcv 
    // requests, if this occurs, we just pass the state along
    .local thmsg prev_state
        alu[thmsg, RCV_CNTL_THMSG_MASK, AND, rcv_cntrl, >>RCV_CNTL_THMSG_SHIFT]
        alu[--, thmsg, -, CANCELED_RCV_REQ_MSG]
        br!=0[valid_thmsg#], guess_branch
        ;.if (thmsg == CANCELED_RCV_REQ_MSG) guess_branch
            xbuf_alloc($state, 2)
            _FastIngress_ReadState($state, state_store_addr, prev_slot_num)
            move($state[0], $state[0])
            move($state[1], $state[1])
            _FastIngress_WriteState($state, state_store_addr, slot_num, ctx_swap)
            xbuf_free($state)
            immed32(dl_buffer_handle, IX_BUFFER_NULL)
            critsect_exit(@_fastingress_req_inflight)
            br[end#]           
        ;.endif
        valid_thmsg#:
    .endlocal
    critsect_exit(@_fastingress_req_inflight)

    ; Check for discard from either the rcv control or the interface being down
    br_bset[rcv_cntrl, RCV_CNTL_RFAIL_BIT, discard#], defer[1]
    alu[--, flags, AND, INGRESS_FLAGS_UP]
    br!=0[no_discard#], guess_branch

    discard#:
    xbuf_alloc($state, 2)
    ; Read the old state and free the old buffer if valid
    _FastIngress_ReadState($state, state_store_addr, prev_slot_num)
    alu[$state[0], $state[0], OR, 1, <<INGRESS_RCV_STATE_DISCARD_BOFFSET] ; set discard bit

    ; Free any pending buffers
    .if ($state[1] != 0)
        Buf_Dispose($state[1])
    .endif
    move($state[1], 0)

    ; Write the new discarded state and empty buffer
   	_FastIngress_WriteState($state, state_store_addr, slot_num, ctx_swap)
    ; Get the sequence number so we can advance it.  If we are a SOP, get it
    ; from the rcv cntrl, otherwise from the previous state
    .local sop_seq_num
        .if (BIT(rcv_cntrl, RCV_CNTL_SOP_BIT) == 1)    // SOP
            alu[sop_seq_num, RCV_CNTL_SOP_SEQ_MASK, AND, rcv_cntrl, >>RCV_CNTL_SOP_SEQ_SHIFT]
        .elif (BIT($state[0], INGRESS_RCV_STATE_DISCARD_BOFFSET) != 1)
            alu[sop_seq_num, INGRESS_RCV_STATE_SOP_SEQ_MASK, AND, $state[0], >>INGRESS_RCV_STATE_SOP_SEQ_BOFFSET] ; get the sequence number
        .else
            immed32(sop_seq_num, SEQNUM_IGNORE)
        .endif  
        INGRESS_ADV_SEQ_NUM(sop_seq_num)
    .endlocal
    xbuf_free($state)
    br[end#]
    
    no_discard#:
    ; Process the mpacket
    .local port
        immed32(port, _FAST_INGRESS_PORT)
        _FastIngress_ProcessMpkt(dl_buffer_handle, _fastingress_next_bufhandle, rcv_cntrl, port, mac_addr_filters_addr, flags, prev_slot_num, slot_num, state_store_addr)
    .endlocal
.endlocal

incr_cntr#:
INCR_PKT_CNTR(dl_buffer_handle, _FAST_INGRESS_PORT)
end#:
#endm


//////////////////////////////////////////////////////////////////////////////
// PRIVATE INTERFACE
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// Function: _FastIngress_SetupControlBlockVals
//
// Parameters:
//    out_state_store       -(OUT) The state store base address
//    out_mac_addr_filters  -(OUT) The mac addr filter list base address
//    out_rfifo_slot        -(OUT) The rfifo slot for this thread
//    out_slot_num          -(OUT) The slot number for this thread
//    out_prev_slot_num     -(OUT) The previous slot number for this thread
//    out_next_thread       -(OUT) The next thread in the chain
//    out_flags             -(OUT) An SRAM transfer register to read the
//                                 flags into
//    in_read_token         -(IN) The optional token to add to the sram
//                                read of the flags
//
// Description:
//    This routine reads in various pieces of the control block (both static
//    and dynamic) into registers.
//
// Returns:
//    See parameters
//
// Context:
//
// Comments:
#macro _FastIngress_SetupControlBlockVals(out_state_store,  out_mac_addr_filters, out_rfifo_slot, out_slot_num, out_prev_slot_num, out_next_thread, out_flags, in_read_token)
; #macro _FastIngress_SetupControlBlockVals(
;               out_cntrl_blk, 
;               out_state_store, 
;               out_mac_addr_filters, 
;               out_rfifo_slot, 
;               out_slot_num, 
;               out_prev_slot_num, 
;               out_next_thread, 
;               out_flags,
;               in_read_token)
.local cntl_blk
    immed32(cntl_blk, _FAST_INGRESS_CONTROL_BLOCK)
    immed32(out_mac_addr_filters, _FAST_INGRESS_MAC_FILTER_TABLE)

    ; Start the read of the flags field
    sram[read, out_flags, cntl_blk, FASTINGRESS_CNTLBLK_FLAGS_WOFFSET, 1], in_read_token
    alu[out_state_store, cntl_blk, +, FASTINGRESS_CNTLBLK_STATESTORE_WOFFSET]

    br=ctx[1, ctx1#]
    br=ctx[2, ctx2#]
    br=ctx[3, ctx3#]

    ; ctx0
    immed[out_rfifo_slot,  _FAST_INGRESS_CTX0_RFIFO_SLOT]
    immed[out_slot_num,    _FAST_INGRESS_CTX0_SLOT_NUM]
    immed[out_next_thread, _FAST_INGRESS_CTX0_NEXT_THREAD]
    br[finish#]

ctx1#:
    ; ctx1
    immed[out_rfifo_slot,  _FAST_INGRESS_CTX1_RFIFO_SLOT]
    immed[out_slot_num,    _FAST_INGRESS_CTX1_SLOT_NUM]
    immed[out_next_thread, _FAST_INGRESS_CTX1_NEXT_THREAD]
    br[finish#]

ctx2#:
    ; ctx2
    immed[out_rfifo_slot,  _FAST_INGRESS_CTX2_RFIFO_SLOT]
    immed[out_slot_num,    _FAST_INGRESS_CTX2_SLOT_NUM]
    immed[out_next_thread, _FAST_INGRESS_CTX2_NEXT_THREAD]
    br[finish#]

ctx3#:
    ; ctx3
    immed[out_rfifo_slot,  _FAST_INGRESS_CTX3_RFIFO_SLOT]
    immed[out_slot_num,    _FAST_INGRESS_CTX3_SLOT_NUM]
    immed[out_next_thread, _FAST_INGRESS_CTX3_NEXT_THREAD]

finish#:
    
    .if (out_slot_num != 0)
        alu[out_prev_slot_num, out_slot_num, -, 1]
    .else
        .local num_slots
            immed32[num_slots, _FAST_INGRESS_NUM_SLOTS]
            alu[out_prev_slot_num, num_slots, -, 1]
        .endlocal
    .endif
.endlocal
#endm
 

 //////////////////////////////////////////////////////////////////////////////
// Function: _FastIngress_ReadState
//
// Parameters:
//    io_state              - (OUT) An array of two SRAM tranfer registers
//                                  into which to read the state.
//                                  The write side of the first transfer
//                                  register will be set to an invalid
//                                  state                           
//    in_state_store_addr   - (IN) A pointer to the state array
//    in_slot_num           - (IN) The slot from which to read the state
//
// Description:
//    This macro will block until the state is valid, read it, then 
//    invalidate it
//
// Returns:
//    The state from the given slot
//
// Context:
//
// Comments:
#macro _FastIngress_ReadState(io_state, in_state_store_addr, in_slot_num)
; #macro _FastIngress_ReadState(
;               io_state, 
;               in_state_store_addr, 
;               in_slot_num,
;               CONST_READ_BUFHANDLE)
.local slot_offset
    ; Compute the slot offset (based on the size of the state data structure)
    alu_shf_left(slot_offset, in_state_store_addr, +, in_slot_num, INGRESS_RCV_STATE_WSIZE_SHIFT)
    
    ; wait for the valid bit to become 1 and then clear it
    alu[io_state[0], --, B, 1, <<INGRESS_RCV_STATE_VALID_BOFFSET]
    repeat#:
        sram[bit_wr, io_state[0], slot_offset, 0, test_and_clear_bits]
        sram[read, io_state[1], slot_offset, 1, 1], ctx_swap
        br_bclr[io_state[0], INGRESS_RCV_STATE_VALID_BOFFSET, repeat#]
.endlocal
#endm


//////////////////////////////////////////////////////////////////////////////
// Function: _FastIngress_WriteState
//
// Parameters:
//    in_state          - (IN) An array of two SRAM transfer registers that 
//                             this macro should write into the given state
//                             array
//    in_state_store    - (IN) A pointer to the state array
//    in_slot_num       - (IN) The slot from which to write the state
//    in_opt_token      - (IN) The token to apply to the write operation
//
// Description:
//    This macro will write the state into the given slot.
//
// Returns:
//    N/A
//
// Context:
//
// Comments:
//  
#macro _FastIngress_WriteState(in_state, in_state_store, in_slot_num, in_opt_token)
; #macro _FastIngress_WriteState(
;               in_state, 
;               in_state_store, 
;               in_slot_num, 
;               in_opt_token)
.local slot_offset
    ; Compute the slot offset (based on the size of the state data structure)
    shf_left(slot_offset, in_slot_num, INGRESS_RCV_STATE_WSIZE_SHIFT)
    sram[write, in_state[0], in_state_store, slot_offset, 2], in_opt_token
.endlocal
#endm


//////////////////////////////////////////////////////////////////////////////
// Function: _FastIngress_ProcessMpkt
//
// Parameters:
//    io_buf_handle         - (IN/OUT) The buffer handle updated and/or created
//    io_new_buf_handle     - (IN/OUT)  On input, if not IX_BUFFER_NULL and
//                            if this is an SOP, will be used as the new
//                            buffer handle.  In this case, this parameter will
//                            be set to IX_BUFFER_NULL
//    in_rcv_cntrl          - (IN) The value of the rcv_cntl register obtained
//                            from a successful receive request.  This
//                            is likely obtained from a successful call to
//                            Ingress_WaitForRcvCntl.  This macro should only
//                            be called if the receive control is error-free
//    in_port               - (IN) The port the mpkt is being received on
//    in_mac_filters_addr   - (IN) A pointer to the MAC address filter hash
//                            table
//    in_flags              - (IN) The flags for the port being operated on
//    in_prev_slot_num      - (IN) The slot from which to read the reassembly
//                            state
//    in_next_slot_num      - (IN) The slot to write the reassembly state in
//    in_state_store_cookie - (IN) A cookie passed to the read and write
//                            state macros 
//
// Description:
//    This routine takes a given mpacket that has already been moved into an 
//    rfifo element and moves it into memory, and updates the buffer meta 
//    information appropriately.
//
//    This routine uses the FastIngress_ReadState and FastIngress_WriteState
//    as well as the FastIngress_SaveSOPState and FastIngress_RestoreSOPState
//    macros for reassembly state issues.
//
// Returns:
//    The buffer handle of either the newly created buffer, or of the
//    processed buffer, if EOP.  If not EOP, the buffer handle will
//    be set to IX_BUFFER_NULL
//
// Context:
//
// Comments:
//    This macro assumes that the rcv_cntrl value is free of errors (e.g.,
//    RFAIL and RERR)
#macro _FastIngress_ProcessMpkt(io_buf_handle, io_new_buf_handle, in_rcv_cntrl, in_port, in_mac_filters_addr, in_flags, in_prev_slot_num, in_next_slot_num, in_state_store_cookie)
; #macro _FastIngress_ProcessMpkt(
;               io_buf_handle, 
;               io_new_buf_handle, 
;               in_rcv_cntrl, 
;               in_port, 
;               in_mac_filters_addr, 
;               in_flags, 
;               in_prev_slot_num, 
;               in_next_slot_num, 
;               in_state_store_cookie)
.local buf_data_ptr mpkt_count rfifo rx_stat cls_result
    xbuf_alloc($state, 2)

    ; This is a performance optimization, write a valid state
    ; if we are EOP immediately, this lets the next person ahead
    ; of us start going on the next SOP immediately
    // Note we don't signal here.  The read state below will ensure that this
    // write completes without changing the transfer register.  Actually, the
    // read state does change the xfer register, but it sets it to a valid
    // empty state, which is identical to what we set here.
    .if (BIT(in_rcv_cntrl, RCV_CNTL_EOP_BIT) == 1)
        alu[$state[0], --, B, 1, <<INGRESS_RCV_STATE_VALID_BOFFSET] // Valid, empty state
        immed32($state[1], 0) // Empty buffer handle
        _FastIngress_WriteState($state, in_state_store_cookie, in_next_slot_num, no_signal)
    .endif

    ; Extract the rfifo element from the rcv_cntrl
    alu[rfifo, RCV_CNTL_RFIFO1_MASK, AND, in_rcv_cntrl, >>RCV_CNTL_RFIFO1_SHIFT]
    immed[mpkt_count, 0]

    ; First we take care of state maintenance.  Depending on if we are
    ; SOP, EOP, or neither, we need to read and possibly write our
    ; per mpacket state.  All paths need to read state, so we do
    ; that first
    _FastIngress_ReadState($state, in_state_store_cookie, in_prev_slot_num)
    
    ; Now, only !EOP needs to write state
    .if (BIT(in_rcv_cntrl, RCV_CNTL_SOP_BIT) == 1)    // SOP
        ; Allocate space for a new buffer, if needed
        .if (io_new_buf_handle != IX_BUFFER_NULL)
            move(io_buf_handle, io_new_buf_handle)
            immed32(io_new_buf_handle, IX_BUFFER_NULL)
        .else
            Buf_Alloc(io_buf_handle)
            br!=0[alloc_successful#], guess_branch
            ;.if (io_buf_handle == IX_BUFFER_NULL)
                .if (BIT(in_rcv_cntrl, RCV_CNTL_EOP_BIT) != 1)
                    ; we could not get any memory, so write an empty, valid, discarded state and return
                    .local empty_state
                        immed32(empty_state, INGRESS_VALID_EMPTY_STATE)
                        alu[$state[0], empty_state, OR, 1, <<INGRESS_RCV_STATE_DISCARD_BOFFSET] // Valid, discard state
                    .endlocal
                    immed32($state[1], 0) // Empty buffer handle
                    _FastIngress_WriteState($state, in_state_store_cookie, in_next_slot_num, ctx_swap)
                .endif
                ; Advance the sequence number
                .local sop_seq_num
                    alu[sop_seq_num, RCV_CNTL_SOP_SEQ_MASK, AND, in_rcv_cntrl, >>RCV_CNTL_SOP_SEQ_SHIFT]
                    INGRESS_ADV_SEQ_NUM(sop_seq_num)
                .endlocal
                br[end#]
            ;.endif
            alloc_successful#:
        .endif

        ; Write out per mpacket state, if necessary
        br_bset[in_rcv_cntrl, RCV_CNTL_EOP_BIT, reassemble_sop#], guess_branch
        ;.if (BIT(in_rcv_cntrl, RCV_CNTL_EOP_BIT) != 1)
            ; Save the state for the next thread to pick up.
            ; Current state is mpkt_count = 1, buf_handle = our new buffer handle,
            ; sop_seq extracted from receive control register           
            .local state
                alu[state, RCV_CNTL_SOP_SEQ_MASK, AND, in_rcv_cntrl, >>RCV_CNTL_SOP_SEQ_SHIFT]
                alu[state, 1, OR, state, <<INGRESS_RCV_STATE_SOP_SEQ_BOFFSET]
                alu[$state[0], state, OR, 1, <<INGRESS_RCV_STATE_VALID_BOFFSET]
                move($state[1], io_buf_handle)
            .endlocal
            _FastIngress_WriteState($state, in_state_store_cookie, in_next_slot_num, no_signal) // The SOP state save will ensure this completes
        ;.endif

        reassemble_sop#:
        ; Start the data transfer.
        Ingress_InternalGetDataPtr(buf_data_ptr, io_buf_handle)
        Ingress_TransferData(buf_data_ptr, rfifo, sig_done)

        ; Read in the DMAC and ethernet type and perform filtering and
        ; classification
        .local sop_seq
            alu[sop_seq, RCV_CNTL_SOP_SEQ_MASK, AND, in_rcv_cntrl, >>RCV_CNTL_SOP_SEQ_SHIFT]
            Ingress_AnalyzeFirstMpkt(rx_stat, cls_result, rfifo, in_mac_filters_addr, in_flags, in_port)
            br!=0[no_discard#], guess_branch
        
            ; Discard due to MAC filtering
            .if (BIT(in_rcv_cntrl, RCV_CNTL_EOP_BIT) != 1)
                _FastIngress_SaveSOPState(in_state_store_cookie, sop_seq, rx_stat, cls_result, 1)
                nop // 2k control store sequencing restriction
            .else
                Buf_Dispose(io_buf_handle)
            .endif
            INGRESS_ADV_SEQ_NUM(sop_seq)
            ctx_arb[sdram]
            immed32(io_buf_handle, IX_BUFFER_NULL)
            nop // 2k control store sequencing restriction
            br[end#]
            no_discard#:

            ; Save rx_stat and cls_result for the EOP thread
            br_bset[in_rcv_cntrl, RCV_CNTL_EOP_BIT, skip_sop_state_save#], guess_branch
            ;.if (BIT(in_rcv_cntrl, RCV_CNTL_EOP_BIT) != 1)
                _FastIngress_SaveSOPState(in_state_store_cookie, sop_seq, rx_stat, cls_result, 0)
                nop // 2k control store sequencing restriction
            ;.endif
            skip_sop_state_save#:
        .endlocal
    .else  // !SOP    

        ; Check for an early discard
        br_bclr[$state[0], INGRESS_RCV_STATE_DISCARD_BOFFSET, no_early_discard#], guess_branch
        ; Discarded packet, so simply pass the discarded state along
        move($state[0], $state[0])
        move($state[1], $state[1])
        _FastIngress_WriteState($state, in_state_store_cookie, in_next_slot_num, ctx_swap)
        nop // 2k control store sequencing restriction
        nop // 2k control store sequencing restriction
        br[end#]

        no_early_discard#:
        move(io_buf_handle, $state[1])
        .local mask
            immed[mask, INGRESS_RCV_STATE_MPKT_COUNT_BMASK]
            br_bset[in_rcv_cntrl, RCV_CNTL_EOP_BIT, reassemble_notsop#], defer[1]  
            alu[mpkt_count, mask, AND, $state[0], >>INGRESS_RCV_STATE_MPKT_COUNT_BOFFSET]

            // !SOP & !EOP
            .local state
                alu[mpkt_count, mpkt_count, +, 1]
                alu[state, $state[0], AND~, mask, <<INGRESS_RCV_STATE_MPKT_COUNT_BOFFSET]
                alu[state, state, OR, mpkt_count, <<INGRESS_RCV_STATE_MPKT_COUNT_BOFFSET]
                alu[$state[0], state, OR, 1, <<INGRESS_RCV_STATE_VALID_BOFFSET]
                alu[mpkt_count, mpkt_count, -, 1]  // mpkt count needs to be -1 the number of mpkts
                move($state[1], $state[1])
            .endlocal
        .endlocal
        _FastIngress_WriteState($state, in_state_store_cookie, in_next_slot_num, ctx_swap)

#if 1
        // TESTING, adding in delay loops on true middle packets helps performance
        .local $xfer addr
            immed[addr, 0]
            scratch[read, $xfer, addr, 0, 1], ctx_swap
        .endlocal
        // END TESTING
#endif

        reassemble_notsop#:
        ; Get a pointer to the data
        Ingress_InternalGetDataPtr(buf_data_ptr, io_buf_handle)

        ; Calculate the buffer data pointer for where this mpkt should go
        ; The calcuation is buf_data_ptr + rcv_state->mkpt_count* 8
        alu[buf_data_ptr, buf_data_ptr, +, mpkt_count, <<NUM_BYTES_IN_MPKT_SHIFT]

        ; Start the data transfer.
        Ingress_TransferData(buf_data_ptr, rfifo, sig_done)
    .endif

    ; check for EOP, and update the buffer length field
    .if (BIT(in_rcv_cntrl, RCV_CNTL_EOP_BIT) == 1)
        ; Compute the final buffer size and place it in the descriptor
        .local eop_bytes tot_bytes
            ; read the number of valid bytes in this last mpkt
            immed[eop_bytes, RCV_CNTL_VALIDBYTES_MASK] ; set a mask to get the bytes
            alu[eop_bytes, eop_bytes, AND, in_rcv_cntrl, >>RCV_CNTL_VALIDBYTES_SHIFT]
            ; The number of bytes is: rcv_state->mpkt_count* 64 + eop_bytes + 1
            alu[tot_bytes, 1, +, mpkt_count, <<6]
            alu[tot_bytes, tot_bytes, +, eop_bytes]
         
            ; Write back the new bytes field
            .local sop_seq temp 
                br_bset[in_rcv_cntrl, RCV_CNTL_SOP_BIT, write_dispatch_loop_vars#], guess_branch, defer[1]
                ;.if (BIT(in_rcv_cntrl, RCV_CNTL_SOP_BIT) == 1)
                    alu[sop_seq, RCV_CNTL_SOP_SEQ_MASK, AND, in_rcv_cntrl, >>RCV_CNTL_SOP_SEQ_SHIFT]
                ;.else
                    alu[sop_seq, RCV_CNTL_SOP_SEQ_MASK, AND, $state[0], >>INGRESS_RCV_STATE_SOP_SEQ_BOFFSET]
                    // Read rxstat and cls_result from the SOP thread
                    _FastIngress_RestoreSOPState(rx_stat, cls_result, in_state_store_cookie, sop_seq)
                    br=0[skip_late_discard#], guess_branch
                    ; .if (discard)
                        Buf_Dispose(io_buf_handle)
                        immed32(io_buf_handle, IX_BUFFER_NULL)
                    ;endif
                    skip_late_discard#:
                ;.endif
                write_dispatch_loop_vars#:
                immed32[temp, BUF_HEADER_PAD]
                Buf_WriteLastMpktMetaData(io_buf_handle, in_port, tot_bytes, sop_seq, rx_stat, cls_result, temp)
            .endlocal
        .endlocal
    .else
        immed32(io_buf_handle, IX_BUFFER_NULL)
    .endif
    ctx_arb[sdram] ; wait for mpacket
    xbuf_free($state)
end#:
.endlocal
#endm


//////////////////////////////////////////////////////////////////////////////
// Function: _FastIngress_RestoreSOPState
//
// Parameters:
//    out_rxstat            - (OUT) The receive status word from the SOP
//                            thread
//    out_cls_result        - (OUT) The classification results from the
//                            SOP thread
//    in_state_store        - (IN) The base address of the state array.
//                            The SOP/EOP state array is after the main
//                            per-thread reassembly state
//    in_slot_num           - (IN) The SOP sequence number from which to read
//                            the above state
//
// Description:
//    This routine reads the state saved from the SOP thread specifically
//    for the EOP thread.
//
// Returns:
//    The rxstat and classification results, and it sets the zero condition
//    code based on if the SOP thread signaled a late discard.
//
// Context:
//
// Comments:
#macro _FastIngress_RestoreSOPState(out_rxstat, out_cls_result, in_state_store, in_slot_num)
; #macro _FastIngress_RestoreSOPState(
;               out_rxstat, 
;               out_cls_result, 
;               in_state_store, 
;               in_slot_num)
.local slot_offset
    ; Compute the slot offset (based on the size of the state data structure)
    alu_shf_left(slot_offset, in_state_store, +, in_slot_num, FASTINGRESS_CNTLBLK_SOPEOP_STATE_SIZE_WSHIFT)
    xbuf_alloc($state_xfer, 1)

    ; wait for the valid bit to become 1 and then clear it
    alu[$state_xfer[0], --, B, 1, <<INGRESS_RCV_STATE_VALID_BOFFSET]
    repeat#:
        sram[bit_wr, $state_xfer[0], slot_offset, FASTINGRESS_CNTLBLK_SOPEOP_STATESTORE_WOFFSET, test_and_clear_bits], ctx_swap
    br_bclr[$state_xfer[0], INGRESS_RCV_STATE_VALID_BOFFSET, repeat#]

    ; Set output words
    ld_field_w_clr[out_rxstat, 0001, $state_xfer[0], >>8]
    ld_field_w_clr[out_cls_result, 0001, $state_xfer[0]]
    ; Set the condition code based on discard
    alu[--, 1, AND, $state_xfer[0], >>INGRESS_RCV_STATE_DISCARD_BOFFSET]
    xbuf_free($state_xfer)
.endlocal
#endm


//////////////////////////////////////////////////////////////////////////////
// Function: _FastIngress_SaveSOPState
//
// Parameters:
//    in_state_store        - (IN) The base address of the state array.
//                            The SOP/EOP state array is after the main
//                            per-thread reassembly state
//    in_slot_num           - (IN) The SOP sequence number from which to read
//                            the above state
//    in_rxstat             - (IN) The receive status word from the SOP
//                            thread
//    in_cls_result         - (IN) The classification results from the
//                            SOP thread
//    CONST_DISCARD         - (IN) If 1, will set the discard bit in the state
//    
//
// Description:
//    This routine writes SOP to EOP state into a special array based on
//    SOP sequence number.  The EOP thread then picks it up and uses
//    this information to finally return the new buffer.
//
// Returns:
//    N/A
//
// Context:
//
// Comments:
#macro _FastIngress_SaveSOPState(in_state_store, in_slot_num, in_rxstat, in_cls_result, CONST_DISCARD)
; #macro _FastIngress_SaveSOPState(
;               in_state_store, 
;               in_slot_num, 
;               in_rxstat, 
;               in_cls_result, 
;               CONST_DISCARD)
.local slot_offset tempstate
    ; Compute the slot offset (based on the size of the state data structure)
    alu_shf_left(slot_offset, FASTINGRESS_CNTLBLK_SOPEOP_STATESTORE_WOFFSET, +, in_slot_num, FASTINGRESS_CNTLBLK_SOPEOP_STATE_SIZE_WSHIFT)
    xbuf_alloc($state_xfer, 1)

    ; ensure that the new state is valid
    alu[tempstate, in_cls_result, OR, 1, <<INGRESS_RCV_STATE_VALID_BOFFSET] 
    ld_field[tempstate, 0010, in_rxstat, <<8]
    #if (CONST_DISCARD == 1)
        alu[tempstate, tempstate, OR, 1, <<INGRESS_RCV_STATE_DISCARD_BOFFSET] ; set discard bit
    #endif
    move($state_xfer[0], tempstate)
    sram[write, $state_xfer[0], in_state_store, slot_offset, 1], ctx_swap, defer[1]
    nop
    xbuf_free($state_xfer)
.endlocal
#endm


