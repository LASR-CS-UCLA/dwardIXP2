//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// SlowIngress_h
//
// Description:
//    This file contains the SlowIngress building block.  This building
//    block, like all others, is externally available through the
//    SlowIngress() and SlowIngress_Init() macros.
//
//    A single SlowIngress block can be used to deal with at most
//    four (4) physical interfaces (presumably 10/100 Ethernet in
//    the case of the evaluation board).  The term "Slow" is used in
//    the context of the type of receive requests issued.
//
//    Each of the threads in the microengine own one and only one port.
//    This assumption is built into the structure of the code.
//
// Contents:
//    SlowIngress_Init()        - Should be called once, and only once,
//                                before any calls to SlowIngress()
//                                are made
//    SlowIngress()             - The actual source building block.
//                                This block returns no exception and
//                                returns one of the INGRESS_RET_XXXX
//                                values based on the classification
//                                of the Ethernet II type.  See
//                                _Ingress_Classify
//
// Assumptions:
//    These macros require the control block (static linker variables
//    and SRAM memory) to be properly initialized and available.
//    Refer to the IX SDK 2.0 Ingress building blocks internal design document
//    and/or the FastIngressHelper class.

#include "stdmac.uc"
#include "dram.uc"
#include "field.uc"
#include "xbuf.uc"

#include "Ingress_h.uc"
#include "SlowIngressControlBlock.h"
#include "RegisterMap_h.uc"
#include "Buf_h.uc"
#include "Utils_h.uc"

// Debuging macro
#macro INCR_PKT_CNTR(buffer_handle, port)
#ifdef DEBUG_INGRESS
    .if (buffer_handle != IX_BUFFER_NULL)
        scratch[incr, --, port, 0, 1]
    .endif
#endif
#endm

// It is imperative that we don't issue a rcv_request on
// a 440 (Octal MAC) port that does not have data.  This
// can happen by virtue of the fact that we are polling the
// rcv_rdy_lo bits, which are in turn, a polled-value of the
// hardware.  If we read stale rcv_rdy_lo values, and issue
// a rcv_request, the 440 will send a signal to the last
// thread that successfully issued a rcv request.  Since
// there can only be one such signal (START_RECEIVE) in the
// system at a time, this will effectively lock the entire
// processor.  Thus this delay is to ensure that we don't
// run too fast.  It is inserted in paths that can have
// a quick "turn around".  That is, read rcv_rdy_lo, then
// loop back and do so again.  
#macro RDY_BUS_DELAY(DELAY_CNT)
.local n
    immed32[n, DELAY_CNT]
    .repeat
        alu[n, n, -, 1]
        ctx_arb[voluntary]
    .until(n <= 0)
.endlocal
#endm

// This macro will consume a start receive signal, if present.
// It is used as a safety net to catch start_receive signals
// sent from the IXF440 that we don't expect
#macro CONSUME_START_RCV()
.local $ignored
    br_!signal[start_receive, skip#], guess_branch
    nop
    csr[read, $ignored, rcv_cntl], ctx_swap
    skip#:
.endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// IMPORTED VARIABLES (static control block)
//////////////////////////////////////////////////////////////////////////////
#include "SlowIngressImportVars.h"

//////////////////////////////////////////////////////////////////////////////
// PUBLIC INTERFACE
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// Function: SlowIngress_Init
//
// Parameters:
//    None
//
// Description:
//    This routine performs the one-time initialization for the SlowIngress
//    source block.  It must be called only once and before SlowIngress
//    is invoked for the first time.  The code bootstraps the processing
//    chains, i.e., it loads up the various global registers needed by
//    the main processing loop
//
// Returns:
//    N/A
//
// Context:
//
// Comments:
//    This routine will declare 4 absolute registers, and one 
//    global thread-local register
//
//    One might reasonable ask why we use absolute registers instead
//    of thread local registers.  It is true that we could simplify
//    the code considerably by using thread locals (i.e., everywhere
//    you see a @_slow_ingress_rcv_state_ctxY, just use a thread local).
//    The problem is that we require a critical section.  In order
//    to efficiently implement a critical section, we need an
//    absolute register.  However, once we use one absolute, we have
//    essentially "allocated" 4.  So we might as well use
//    all 4.
#macro SlowIngress_Init()
; #macro SlowIngress_Init()
    .local myTID
        thread_id(myTID, ME_NUMBER)
        DL_SetThreadID(myTID)
    .endlocal
    br!=ctx[0, wait_for_signal#]

    ; _slow_ingress_rcv_state_ctx0 holds our rcv_rdy critical section
    ; _slow_ingress_rcv_state_ctx1 holds our rcv_rec critical section,
    ; both cleared here.
    ; BE SURE TO CHANGE _SlowIngress_WriteState if you move these
    ; critical sections around
#define SLOWINGRESS_RCV_RDY_CRITSECT @_slow_ingress_rcv_state_ctx0, INGRESS_RCV_STATE_CRITSECT_BOFFSET
#define SLOWINGRESS_RCV_REC_CRITSECT @_slow_ingress_rcv_state_ctx1, INGRESS_RCV_STATE_CRITSECT_BOFFSET
    immed32(@_slow_ingress_rcv_state_ctx0, INGRESS_VALID_EMPTY_STATE)
    immed32(@_slow_ingress_rcv_state_ctx1, INGRESS_VALID_EMPTY_STATE)
    immed32(@_slow_ingress_rcv_state_ctx2, INGRESS_VALID_EMPTY_STATE)
    immed32(@_slow_ingress_rcv_state_ctx3, INGRESS_VALID_EMPTY_STATE)
    
    ; Each thread has the current buffer it is working on
    immed32[_slow_ingress_buf_handle, IX_BUFFER_NULL]
    
    ; Signal every thread in this ME
    .local tid i
        DL_GetThreadID(tid)
        immed32(i, 0)
        .repeat
            _Signal(tid)
            alu[tid, tid, +, 1]
            alu[i, i, +, 1]
        .until (i == 4)
    .endlocal

    wait_for_signal#:
    ctx_arb[inter_thread]
	nop
	nop
#endm


//////////////////////////////////////////////////////////////////////////////
// Function: SlowIngress
//
// Parameters:
//    None, but the "global" dl_buffer_handle variable will be set to either 
//    IX_BUFFER_NULL or a valid buffer handle.
//
// Description:
//    This routine is the processing block of all the threads cooperating
//    to reassemble incoming packets on the given physical ports.
//
// Returns:
//    A valid buffer handle, with a next_block of 
//      INGRESS_RET_IP
//      INGRESS_RET_ARP
//      INGRESS_RET_UNKNOWN
//    and never an exception or exception code
//
// Context:
//
// Comments:
//    It is required the SlowIngress_Init() be invoked once, and only once
//    before this macro is ever called.
#macro SlowIngress()
; #macro SlowIngress()
.local port mac_filters_addr rfifo_slot flags rcv_cntrl local_thread_num 
    ; Assume we will fail on this pass
    immed32(dl_buffer_handle, IX_BUFFER_NULL)

    .local $flags
        ; Load various portions of our control block into local registers
        _SlowIngress_SetupControlBlockVals(local_thread_num, port, mac_filters_addr, rfifo_slot, $flags, sig_done)
 
        ;  Here, the critical section protects the reads of the rcv_rdy bits.
        // This prevents the FBI from slowing down trying to process
        // reads of the rcv_rdy bits
        .local $rcv_rdy
            _SlowIngress_CritsectEnter(SLOWINGRESS_RCV_RDY_CRITSECT)
            csr[read, $rcv_rdy, rcv_rdy_lo], ctx_swap
            _SlowIngress_CritsectExit(SLOWINGRESS_RCV_RDY_CRITSECT)
            alu_shf_right(--, 1, AND, $rcv_rdy, port)
            br=0[no_data_avail#]
        .endlocal

        ;  Issue the receive and wait for it to complete
        // The critical section here protects from stalling the microengine due
        // to too many outstanding rcv requests.  The FBI only has a 2-element
        // deep rcv request queue and all of the microengines must carefully
        // use it.  The hardware will push-back (i.e., stall) a microengine
        // if the queue is full and it issues a rcv request.  The trouble is
        // we don't want another thread in this ME to also issue a rcv request
        // and have it stall because then the hardware is unable to properly
        // wake up the microengines.
        CONSUME_START_RCV()
        _SlowIngress_CritsectEnter(SLOWINGRESS_RCV_REC_CRITSECT)
        .local myTID
            DL_GetThreadID(myTID)
            Ingress_IssueRcvReq(port, myTID, rfifo_slot, 0)
        .endlocal
        Ingress_WaitForRcvReq(rcv_cntrl)
        _SlowIngress_CritsectExit(SLOWINGRESS_RCV_REC_CRITSECT)
    
        ; wait for the read of the flags to complete
        ctx_arb[sram]
        move(flags, $flags)
    .endlocal

    ; Check for discard from either the a failed receive request,
    ; or the port being disabled
    br_bset[rcv_cntrl, RCV_CNTL_RFAIL_BIT, discard#], defer[1]
    alu[--, flags, AND, INGRESS_FLAGS_UP]
    br!=0[no_discard#], guess_branch
    discard#:
    .local ignored buf_handle
        ; Read the old state and free the old buffer if valid
        _SlowIngress_ReadState(ignored, buf_handle, local_thread_num)
        .if (buf_handle != 0)
            Buf_Dispose(buf_handle)
			immed32(ignored, INGRESS_VALID_EMPTY_STATE)
			_SlowIngress_WriteState(local_thread_num, ignored, 0)
        .endif

        // The discard path has a "quick turn around".  That
        // is, it will quickly loop back and issue another
        // receive request.  See the comments for RDY_BUS_DELAY,
        // but this might result in issuing a request on
        // stale rcv ready bits.
		RDY_BUS_DELAY(30)

        // I have found that when both the RFAIL and RERR
        // bits are set, the 440 has sent us 2 start
        // receive signals.  I have to consume that one here
        // otherwise the system will lock.  Note that if
        // the 440 does not send this signal, the system
        // will also lock
		br_bclr[rcv_cntrl, RCV_CNTL_RERR_BIT, end#], guess_branch
		nop
        Ingress_WaitForRcvReq(rcv_cntrl)        
        nop
        br[end#]
    .endlocal
    no_discard#:

    ;  Process the mpacket
    _SlowIngress_ProcessMpkt(dl_buffer_handle, rcv_cntrl, port, mac_filters_addr, flags, local_thread_num)

    INCR_PKT_CNTR(dl_buffer_handle, port)

	nop		; segment br prob fix
	nop		; segment br prob fix
    br[end#]
.endlocal

no_data_avail#:
    ; We still must catch the sram signal from the read of the flags
    ctx_arb[sram]

end#:
#endm


//////////////////////////////////////////////////////////////////////////////
// PRIVATE INTERFACE
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// Function: _SlowIngress_SetupControlBlockVals
//
// Parameters:
//    out_local_thread_num  -(OUT) The ME-relative thread number
//    out_port              -(OUT) The port to issue the rcv request on
//    out_mac_addr_filters  -(OUT) The mac addr filter list address
//    out_rfifo_slot        -(OUT) The rfifo slot for this thread
//    out_flags             -(OUT) Where the flags for this context will be
//                                 read into.  Must be an SRAM tranfer
//                                 register.  The calling routine must
//                                 also catch the SRAM signal.
//    in_read_token         -(IN) The option token to add to the SRAM read
//                                of the flags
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
#macro _SlowIngress_SetupControlBlockVals(out_local_thread_num, out_port, out_mac_addr_filters, out_rfifo_slot, out_flags, in_read_token)
; #macro _SlowIngress_SetupControlBlockVals(
;               out_local_thread_num,
;               out_port, 
;               out_mac_addr_filters, 
;               out_rfifo_slot, 
;               out_flags,
;               in_read_token)
    br=ctx[1, ctx1#]
    br=ctx[2, ctx2#]
    br=ctx[3, ctx3#]

    ; ctx0
    immed32(out_rfifo_slot,  _SLOW_INGRESS_CTX0_RFIFO_SLOT)
    immed32(out_port, _SLOW_INGRESS_CTX0_PORT_NUM)
    br[finish#]

    ctx1#:
    ; ctx1
    immed32(out_rfifo_slot,  _SLOW_INGRESS_CTX1_RFIFO_SLOT)
    immed32(out_port, _SLOW_INGRESS_CTX1_PORT_NUM)
    br[finish#]

    ctx2#:
    ; ctx2
    immed32(out_rfifo_slot,  _SLOW_INGRESS_CTX2_RFIFO_SLOT)
    immed32(out_port, _SLOW_INGRESS_CTX2_PORT_NUM)
    br[finish#]

    ctx3#:
    ; ctx3
    immed32(out_rfifo_slot,  _SLOW_INGRESS_CTX3_RFIFO_SLOT)
    immed32(out_port, _SLOW_INGRESS_CTX3_PORT_NUM)

    finish#:

    .local cntl_blk offset
        local_csr_rd[active_ctx_sts]
        immed[out_local_thread_num, 0]
        alu[out_local_thread_num, out_local_thread_num, AND, 0x3]

        immed32(cntl_blk, _SLOW_INGRESS_CONTROL_BLOCK)

        ; Start the read of the flags
        alu[offset, out_local_thread_num, +, SLOWINGRESS_CNTLBLK_FLAGS_WOFFSET]
        sram[read, out_flags, cntl_blk, offset, 1], in_read_token

        ; Setup the mac addr filter address
        immed32(out_mac_addr_filters, _SLOW_INGRESS_MAC_FILTER_TABLE)
    .endlocal    
#endm
 

//////////////////////////////////////////////////////////////////////////////
// Function: _SlowIngress_ReadState
//
// Parameters:
//    out_state             - (OUT) The state from the given slot
//    out_buf_handle        - (OUT) The buffer handle from the slot
//    in_slot_num           - (IN) The slot from which to read the state
//
// Description:
//    This macro will read the state from the appropriate global register
//    No validation is done.  This macro does not use the incoming port
//    map (cookie), it is assumed that the caller has already done this for
//    us
//
// Returns:
//    The state from the given slot (2 words)
//
// Context:
//
// Comments:
#macro _SlowIngress_ReadState(out_state, out_buf_handle, in_slot_num)
; #macro _SlowIngress_ReadState(
;               out_state, 
;               out_buf_handle, 
;               in_unused_cookie, 
;               in_slot_num)
.local jump_val
    alu[jump_val, --, B, in_slot_num, <<1]
    jump[jump_val, ctx0#], targets[ctx0#, ctx1#, ctx2#, ctx3#]
    ctx0#:
        move(out_state, @_slow_ingress_rcv_state_ctx0)
        br[end#]
    ctx1#:
        move(out_state, @_slow_ingress_rcv_state_ctx1)
        br[end#]
    ctx2#:
        move(out_state, @_slow_ingress_rcv_state_ctx2)
        br[end#]
    ctx3#:
        move(out_state, @_slow_ingress_rcv_state_ctx3)
        br[end#]
end#:
    move(out_buf_handle, _slow_ingress_buf_handle)
.endlocal
#endm


//////////////////////////////////////////////////////////////////////////////
// Function: _SlowIngress_WriteState
//
// Parameters:
//    in_slot_num       - (IN) The slot from which to write the state
//    in_state          - (IN) The state for the given slot
//    in_buf_handle     - (IN) The buffer handle word of the given slot
//
// Description:
//    This macro will write the state into the appropriate global
//    registers.
//
// Returns:
//    N/A
//
// Context:
//
// Comments:
//  
#macro _SlowIngress_WriteState(in_slot_num, in_state, in_buf_handle)
; macro _SlowIngress_WriteState(
;               in_slot_num, 
;               in_state, 
;               in_buf_handle)
.local valid_state critsect_bit
    alu[valid_state, in_state, OR, 1, <<INGRESS_RCV_STATE_VALID_BOFFSET]

    ; We must preserve the critical section bit
    alu[valid_state, valid_state, AND~, 1, <<INGRESS_RCV_STATE_CRITSECT_BOFFSET]

    .if (in_slot_num == 0)
            move(critsect_bit, @_slow_ingress_rcv_state_ctx0)
            alu[critsect_bit, critsect_bit, AND, 1, <<INGRESS_RCV_STATE_CRITSECT_BOFFSET]
            alu[valid_state, valid_state, OR, critsect_bit]
            move(@_slow_ingress_rcv_state_ctx0, valid_state)
    .elif (in_slot_num == 1)
            move(critsect_bit, @_slow_ingress_rcv_state_ctx1)
            alu[critsect_bit, critsect_bit, AND, 1, <<INGRESS_RCV_STATE_CRITSECT_BOFFSET]
            alu[valid_state, valid_state, OR, critsect_bit]
            move(@_slow_ingress_rcv_state_ctx1, valid_state)
    .elif (in_slot_num == 2)
            move(@_slow_ingress_rcv_state_ctx2, valid_state)
    .elif (in_slot_num == 3)
            move(@_slow_ingress_rcv_state_ctx3, valid_state)
    .endif
    move(_slow_ingress_buf_handle, in_buf_handle)
.endlocal
#endm


//////////////////////////////////////////////////////////////////////////////
// Function: _SlowIngress_CritsectEnter
//
// Parameters:
//    io_abs_reg            - (IN/OUT) Absolute register containing the
//                                     semaphore
//    in_bit_num            - (IN) The bit number in io_abs_reg used for
//                                 the semaphore
//
// Description:
//    This macro block until the given bit in the given absolute register
//    is zero.  It will then set the bit and return. 
//
// Returns:
//    The io_abs_reg with the given bit_num set.
//
// Context:
//
// Comments:
//    This is not the IXPblock version because we can only use
//    one bit of the register.  It is slightly slower due to
//    this constraint
#macro _SlowIngress_CritsectEnter(io_abs_reg, in_bit_num)
; #macro _SlowIngress_CritsectEnter(
;               io_abs_reg, 
;               in_bit_num)
.local reg
begin#:
    move(reg, io_abs_reg)
    alu_shf_right(--, 1, AND, reg, in_bit_num)
    br=0[end#], guess_branch
    ctx_arb[voluntary]
    nop ;
    nop ; added due to restriction in instruction sequencing for 2k
    br[begin#]
end#:
    alu_shf_left(reg, reg, OR, 1, in_bit_num)
    move(io_abs_reg, reg)
.endlocal
#endm


//////////////////////////////////////////////////////////////////////////////
// Function: _SlowIngress_CritsectExit
//
// Parameters:
//    io_abs_reg            - (IN/OUT) Absolute register containing the
//                                     semaphore
//    in_bit_num            - (IN) The bit number in out_abs_reg used for
//                                 the semaphore
//
// Description:
//    This macro block assumes that the calling thread owns the given
//    sempaphore and clears ownership (i.e, the bit in the absolute register) 
//
// Returns:
//    The io_abs_reg with the given bit_num set.
//
// Context:
//
// Comments:
#macro _SlowIngress_CritsectExit(io_abs_reg, in_bit_num)
; #macro _SlowIngress_CritsectExit(
;               io_abs_reg, 
;               in_bit_num)
.local reg
    move(reg, io_abs_reg)
    alu_shf_left(reg, reg, AND~, 1, in_bit_num)
    move(io_abs_reg, reg)
.endlocal
#endm   


//////////////////////////////////////////////////////////////////////////////
// Function: _SlowIngress_ProcessMpkt
//
// Parameters:
//    io_buf_handle         - (IN/OUT) The buffer handle updated and/or created
//    in_rcv_cntrl          - (IN) The value of the rcv_cntl register obtained
//                            from a successful receive request.  This
//                            is likely obtained from a successful call to
//                            Ingress_WaitForRcvCntl.  This macro should only
//                            be called if the receive control is error-free
//    in_port               - (IN) The port the mpkt is being received on
//    in_mac_filters_addr   - (IN) A pointer to the MAC address filter hash
//                            table
//    in_flags              - (IN) The flags for the port being operated on
//    in_slot_num           - (IN) The slot number (ME local thread number)
//
// Description:
//    This routine takes a given mpacket that has already been moved into an 
//    rfifo element and moves it into memory, and updates the buffer meta 
//    information appropriately.
//
//    This routine uses the _SlowIngress_ReadState and _SlowIngress_WriteState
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
#macro _SlowIngress_ProcessMpkt(io_buf_handle, in_rcv_cntrl, in_port, in_mac_filters_addr, in_flags, in_slot_num)
; #macro _FastIngress_ProcessMpkt(
;               io_buf_handle, 
;               in_rcv_cntrl, 
;               in_port, 
;               in_mac_filters_addr, 
;               in_flags, 
;               in_slot_num)
.local buf_data_ptr mpkt_count rfifo rx_stat cls_result

    ; Extract the rfifo element from the rcv_cntrl
    alu[rfifo, RCV_CNTL_RFIFO1_MASK, AND, in_rcv_cntrl, >>RCV_CNTL_RFIFO1_SHIFT]
    immed[mpkt_count, 0]

    ; Restore our previous state
    _SlowIngress_ReadState(state, io_buf_handle, in_slot_num)

    ; Start of packet   
    .if (BIT(in_rcv_cntrl, RCV_CNTL_SOP_BIT) == 1)
        ; If we get a spurious SOP (or missing EOP actually), don't leak memory
        alu[--, io_buf_handle, -, 0]
        br=0[alloc_buffer#], guess_branch
        Buf_Dispose(io_buf_handle)

        alloc_buffer#:
        ; Allocate space for a new buffer
        Buf_Alloc(io_buf_handle)
        br=0[end#] // We couldn't allocate memory, bail

        ; Start the data transfer.
        Ingress_InternalGetDataPtr(buf_data_ptr, io_buf_handle)
        Ingress_TransferData(buf_data_ptr, rfifo, sig_done)

        ; Read in the DMAC and ethernet type and perform filtering and
        ; classification
        Ingress_AnalyzeFirstMpkt(rx_stat, cls_result, rfifo, in_mac_filters_addr, in_flags, in_port)
        br!=0[no_discard#], guess_branch
        
        ; Discard due to MAC filtering
        Buf_Dispose(io_buf_handle)
        immed32(io_buf_handle, IX_BUFFER_NULL)
        br[wait_end#]
        no_discard#:

        ; Write out per mpacket state, if necessary
        br_bset[in_rcv_cntrl, RCV_CNTL_EOP_BIT, do_eop_processing#], guess_branch
        ;.if (BIT(in_rcv_cntrl, RCV_CNTL_EOP_BIT) != 1)
            ; Save the state for the next time around
            ; Current state is mpkt_count = 1, buf_handle = our new buffer handle,
            alu[state, 1, OR, rx_stat, <<INGRESS_RCV_STATE_RXSTAT_BOFFSET]
            alu[state, state, OR, cls_result, <<INGRESS_RCV_STATE_CLSRESULT_BOFFSET]
            _SlowIngress_WriteState(in_slot_num, state, io_buf_handle) 
            immed32(io_buf_handle, IX_BUFFER_NULL)
            br[wait_end#]
        ;.endif

    .else  // !SOP   

        ; If we get a spurious EOP, just ignore it
        alu[--, io_buf_handle, -, IX_BUFFER_NULL]
        br!=0[valid_mpacket#], guess_branch
        RDY_BUS_DELAY(30)
        br[end#]
        valid_mpacket#:

        ; Get a pointer to the data
        Ingress_InternalGetDataPtr(buf_data_ptr, io_buf_handle)
        
        ; Calculate the buffer data pointer for where this mpkt should go
        ; The calcuation is buf_data_ptr + rcv_state->mkpt_count* 8
        .local mask
            immed[mask, INGRESS_RCV_STATE_MPKT_COUNT_BMASK]
            alu[mpkt_count, mask, AND, state, >>INGRESS_RCV_STATE_MPKT_COUNT_BOFFSET]
            alu[buf_data_ptr, buf_data_ptr, +, mpkt_count, <<NUM_BYTES_IN_MPKT_SHIFT]
            
            ; Start the data transfer.
            Ingress_TransferData(buf_data_ptr, rfifo, sig_done)

            ; Write the state out if necessary          
            br_bset[in_rcv_cntrl, RCV_CNTL_EOP_BIT, restore_eop_state#]

            // !SOP & !EOP
            alu[mpkt_count, mpkt_count, +, 1]
            alu[state, state, AND~, mask, <<INGRESS_RCV_STATE_MPKT_COUNT_BOFFSET]
            alu[state, state, OR, mpkt_count, <<INGRESS_RCV_STATE_MPKT_COUNT_BOFFSET]
            _SlowIngress_WriteState(in_slot_num, state, io_buf_handle)
            immed32(io_buf_handle, IX_BUFFER_NULL)
            br[wait_end#]
        .endlocal
    .endif

    ; Restore EOP state
    restore_eop_state#:
    .local empty_state
        immed[empty_state, 0]
        _SlowIngress_WriteState(in_slot_num, empty_state, IX_BUFFER_NULL)
    .endlocal
    .local mask
        immed32(mask, INGRESS_RCV_STATE_RXSTAT_MASK)
        alu[rx_stat, mask, AND, state, >>INGRESS_RCV_STATE_RXSTAT_BOFFSET]
        immed32(mask, INGRESS_RCV_STATE_CLSRESULT_MASK)
        alu[cls_result, mask, AND, state, >>INGRESS_RCV_STATE_CLSRESULT_BOFFSET]
    .endlocal

    ; If EOP, update the buffer length field
    do_eop_processing#:
        ; Compute the final buffer size and place it in the descriptor
        .local eop_bytes tot_bytes
            ; read the number of valid bytes in this last mpkt
            immed[eop_bytes, RCV_CNTL_VALIDBYTES_MASK] ; set a mask to get the bytes
            alu[eop_bytes, eop_bytes, AND, in_rcv_cntrl, >>RCV_CNTL_VALIDBYTES_SHIFT]
            ; The number of bytes is: rcv_state->mpkt_count* 64 + eop_bytes + 1
            alu[tot_bytes, 1, +, mpkt_count, <<6]
            alu[tot_bytes, tot_bytes, +, eop_bytes]
         
            ; Write back the new bytes field
            .local pad sop_seq
                immed32(pad, BUF_HEADER_PAD)
                immed32(sop_seq, SEQNUM_IGNORE)
                Buf_WriteLastMpktMetaData(io_buf_handle, in_port, tot_bytes, sop_seq, rx_stat, cls_result, pad)
            .endlocal
        .endlocal

wait_end#:
    ctx_arb[sdram] ; wait for mpacket
end#:
.endlocal
#endm


