//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// FastEgress_h.uc - The macros specific to FastEgress
//
// Description:
//    This file contains macros specific to the FastEgress block.  The 
//    EgressDispatch.uc will call the EgressInit, EgressAssign, and EgressFill
//    macros contained here.  They in turn call other macros contained here
//    and in Egress_h.uc, the file that contains generic Egress macros.
//

// If we are running without the workbench, we need to import some variables
// that are otherwise #defined
#ifndef USING_WORKBENCH
.import_var ME_NUMBER
.import_var EGRESS_START_FIFO
.import_var EGRESS_PORT
#endif

//
// Some constants that we may need to tweak
// for optimizing throughput
#define	TX_MAX_NOCHECK      	3	; max mpackets we can send without checking
									; status after transmitting a non-SOP chunk
#define	TX_MAX_NOCHECK_SOP	    4	; max mpackets we can send without checking
									; status after transmitting an SOP chunk
#define TX_PORT_READY_ATTEMPTS  20	; number of attempts to read port ready
									; before declaring the port to be down

//////////////////////////////////////////////////////////////////////////////
// Macro: EgressInit
//
// Parameters:
//		None.
//
// Description:
//      This macro is called by the dispatch loop code when the microengine
//      starts running.  It initializes global state and starts the signalling
//      necessary for the scheduling and fill threads.
//
// Register Usage:
//      3 GPR
#macro EgressInit[ ]
	; If we are running in isolation, we need to set up the IX Bus
	#ifdef DEBUG_XMIT
	.if(ctx() == 0)
		SetUpIXBusTransmitOnly
	.endif
	#endif

	.local myTID thread thread_max temp

	; Find our thread ID and store it in a global
	thread_id[myTID, ME_NUMBER]
	DL_SetThreadID[myTID]
	
    ; one thread does the work and signals the others
    .if(ctx() == 0)
		; Set the scheduler thread ID to this thread ID
		move[@schedTID, myTID]

		; Set the port down mode to 0
		immed[@port_down_mode, 0]

        ; Initialize the current FIFO
        immed32[@egress_current_fifo, EGRESS_START_FIFO]

        ; Initialize the port state. Since this code only services one port, 
		; this state can be held in registers. 
		immed32[@egress_state_valid_sop, 0]
		immed32[@egress_state_buf_ptr, 0]
		immed32[@egress_state_buf_size, 0]
		immed32[@egress_state_buf_handle, 0]

        ; signal all of the threads
        shf_left[thread, ME_NUMBER, 2]
        add[thread_max, thread, 4]
        .while(thread < thread_max)
            _Signal[thread]
            add[thread, thread, 1]
        .endw
    .endif

    ctx_arb[inter_thread]

	; To "prime the pump" of the fill threads, we'll have context #1 signal
	; itself here.  We also prime the pump of the scheduler thread in context
	; #0.
	.if (ctx() == 0)
		_Signal[myTID]
	.endif
	.if (ctx() == 1)
		_Signal[myTID]
	.endif

	; Set up a global register to have the next thread to signal.  This is for
	; the fill threads.  When they leave their critical sections, they signal
	; their next thres.
	add[nextTID, myTID, 1]

	immed[port, EGRESS_PORT]

	; The last thread in the microengine needs to signal relative thread 1.
	and_shf_left[temp, nextTID, 0x3, 0]
	.if (temp == 0)
		sub[nextTID, nextTID, 3]
	.endif

    .endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: EgressAssign
//
// Parameters:
//		in_buffer_handle   The buffer handle to assign to the fill threads.
//      in_port            The port to transmit the buffer on.  Since this
//                         block only handles one port, this parameter is
//                         ignored.
//
// Description:
//      This macro is called by the dispatch loop code in the dispatch loop
//      context.  It waits for the fill threads to complete the buffer they
//      are working on and then assigns the buffer to them by putting the
//      buffer information in the global port state.
//
// Register Usage:
//      5 GPR
//      1 SRAM
#macro EgressAssign[in_buffer_handle, in_port]
	; Get the buffer pointer and size for this buffer. Then wait for the
	; state to be invalid and set it up
	.local buf_ptr byte_offset buf_size valid_bit old_buffer_handle
		Buf_GetData[buf_ptr, in_buffer_handle]
		DL_GetBufferOffset[byte_offset]
		DL_GetBufferLength[buf_size]
		alu[buf_ptr, byte_offset, +, buf_ptr, <<3]

		; The fill threads will inter-thread signal when they are ready for
		; another buffer
		waiting_for_fill_thread#:
		; The following mess of code is just a way to do ctx_arb[inter_thread]
		; without having to context swap if the signal has been done
		br_!signal[inter_thread, wait_for_inter_thread#]
		br[got_signal#]
		wait_for_inter_thread#:
		ctx_arb[inter_thread]
		got_signal#:

		; Now we dispose of the last transmitted packet
		move[old_buffer_handle, @egress_state_buf_handle]
		.if(old_buffer_handle != 0)
			Buf_Dispose[old_buffer_handle]
		.endif

		move[@egress_state_buf_size, buf_size]
		move[@egress_state_buf_ptr, buf_ptr]
		;move[@egress_state_buf_ptr, byte_offset]
		move[@egress_state_buf_handle, in_buffer_handle]
		; turn on SOP and VALID
		immed[@egress_state_valid_sop, 0x3]
		assigned_to_fill_threads#:
	.endlocal

#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: EgressFill
//
// Parameters:
//      None.
//
// Description:
//      This macro is called by the dispatch loop code in the fill loop 
//      context.  It retrieves a single packet chunk from global state, if
//      available, and then transmits it on the port this code is assigned
//      to.
//
// Register Usage:
//      14 GPR
//      2 SRAM
#macro EgressFill[ ]
	.local fifo valid chunk_ptr chunk_size sop eop ef_temp port_ready fifo_diff
	; We need to get a fifo to work on and a packet chunk to work on.  We lock
	; this down so that the packet chunks come out in order on the wire.
	getting_packet_chunk#:

	; Get the fifo that this thread iteration should work on.
	; **** NOTE ****
	; It is important that there be no context swaps between Egress_GetFifo
	; and FastEgress_GetPacketChunk.  There must be mutual exclusion in this 
	; section of code.
	Egress_GetFifo[fifo, 0]

	; If we are in port down mode, we first check the port ready bit.  If the
	; bit is back on, we assume the port is back up and we continue normal
	; operation.  Otherwise we skip this TFIFO
	move[ef_temp, @port_down_mode]
	.if(ef_temp == 1)
		Egress_CheckPortReady(port_ready, port)
		.if(port_ready == 1)
			immed[@port_down_mode, 0]
		.else
			br[skip_tfifo#]
		.endif
	.endif

	; Get a packet chunk to work on.  This chunk comes from the global port
	; state contained in global registers.  The state is initially put there
	; by the fill macro and then retrieved and updated by this macro.
	FastEgress_GetPacketChunk[valid, chunk_ptr, chunk_size, sop, eop]

	got_packet_chunk#:

	; if (valid != 1) branch to skip_tfifo#,  we only need to look
	; at the lower byte.
	br!=byte[valid, 0, 1, skip_tfifo#]

	; If this is an eop, we signal the scheduler to give us another packet
	; if not, then just write the tfifo.
	br!=byte[eop, 0, 1, write_tfifo#]

	; If this is the last packet chunk, we signal the scheduler thread to tell
	; it to assign the next packet chunk
	.local loc_schedTID
	move[loc_schedTID, @schedTID]
	_Signal[loc_schedTID]
	.endlocal

write_tfifo#:

	; Write the packet chunk to the tfifo.  
	Egress_WriteFifo[chunk_ptr, chunk_size, fifo, EGRESS_PORT, sop, eop]

	after_tfifo#:
	; Now that the data is in the FIFO entry, we must be careful not to 
	; overflow the MAC, while still putting data in as fast as we can.  At this
	; point, we have 3 options.
	; (1) If this packet chunk is a SOP, we need to wait for all the data in
	;     the TFIFO entries to be sent to the IXF1002.  This is because it can
	;     only handle 2 SOP chunks at a time.  When it has 2 SOP chunks in its
	;     buffers, it deasserts TX_RDY.  In order to get a good reading of 
	;     TX_RDY, we have to wait for all the chunks to be in the IXF1002.
	;     Note: This will be fixed in the D revision of the IXF1002.  Then case
	;     #1 should be the same as case #2 or #3.
	; (2) If this is not an SOP packet chunk and if we have checked the TX_RDY 
	;     bits recently, we don't need necessarily do so again.  When TX_RDY
	;     is high, it indicates room for 7 packet chunks.  This is true when
	;     the second byte of FFO_TSHD is 0x1b.  The @tx_can_skip_check
	;     manages this.  If it is >0, we don't have to check the TFIFO pointer
	;     or the TX_RDY bit.
	; (3) If this is not an SOP packet chunk and @tx_can_skip_check is 0, then
	;     we wait for the TFIFO pointer to pass all but the last chunk of data,
	;     wait for TX_RDY to go high, and then reset @tx_can_skip_check.

	; First, we use an inter-thread signal to keep us from beating up the FBI
	ctx_arb[inter_thread]

	; Check if this is SOP
	br=byte[sop, 0, 1, need_to_check_port_sop#]

	; Check if we can skip this check
	.local skip
		move[skip, @tx_can_skip_check]
		sub[skip, skip, 1]
		br=0[need_to_check_port#], defer [1]
		move[@tx_can_skip_check, skip]
	.endlocal
	br[after_fifo_wait#]


need_to_check_port#:
	; Wait for the assigned fifo and port to be ready for data.
	immed[@tx_can_skip_check, TX_MAX_NOCHECK]
	shf_left[fifo_diff, EGRESS_FIFO_DIFF, 1]
	Egress_WaitForFifoAndPort[port_ready, fifo, fifo_diff, port, TX_PORT_READY_ATTEMPTS]
	br[after_fifo_wait#]


need_to_check_port_sop#:
	; Wait for the assigned fifo and port to be ready for data.
	immed[@tx_can_skip_check, TX_MAX_NOCHECK_SOP]
	Egress_WaitForFifoAndPort[port_ready, fifo, EGRESS_FIFO_DIFF, port, TX_PORT_READY_ATTEMPTS]

	;
	; Once we get here it is okay to validate the data
	;

after_fifo_wait#:
	; The SDRAM signal was created by Egress_WriteFifo
    ctx_arb[sdram]

	; If the port was not ready after we checked it TX_PORT_READY_ATTEMPTS,
	; then we declare the port to be down and write a skip in this TFIFO
	.if(port_ready == 0)
		immed[@port_down_mode, 1]
		; To keep the signalling correct, we have to signal ourselves first
		.local myTID
			DL_GetThreadID[myTID]
			_Signal[myTID]
		.endlocal
		br[skip_tfifo#]
	.endif

	; And then validate the fifo so the data goes out on the wire
	Egress_ValidateFifo[fifo]
	_Signal[nextTID]	

	br[end#]

	; We get to here if there is currently no data on the input queue that 
	; GetPacketChunk tried on this iteration.
skip_tfifo#:

	; This basically writes an error control word in the fifo.
	Egress_SkipFifo[fifo]
	ctx_arb[inter_thread]
    Egress_WaitForFifo[fifo, 2]

	; In the case of skipping the fifo, we don't care if the port is ready or
	; not because no data is going to be sent

skip_wait_done#:
	Egress_ValidateFifo[fifo]
	_Signal[nextTID]	

	skip_done#:
	end#:

	.endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: FastEgress_GetPacketChunk
//
// Parameters:
//     out_valid          1 if the chunk is valid.  0 otherwise.
//     out_chunk_ptr      A pointer to the packet chunk in SDRAM.  This pointer
//                        is byte addressed.
//     out_chunk_size     The size of the retrieved chunk
//     out_sop            1 if the packet is the start of a new packet
//     out_eop            1 if the packet is the end of a packet
//
// Description:
//      This macro gets a packet chunk to transmit.  Chunks are
//      64 bytes or less.  If there is no data ready to be transmitted, the
//      out_valid parameter is 0. This macro looks in the global registers
//      that hold the port state to determine if there is data to transmit.
//
// Register Usage:
//      1 GPR
#macro FastEgress_GetPacketChunk[out_valid, out_chunk_ptr, out_chunk_size, out_sop, out_eop]
    .local gpc_temp 

	; Check and see if there is a valid packet in the state
	; this is done by checking bit 1 of egress_state_valid_sop.
	; if it is not set, then goto done.
	move[gpc_temp, @egress_state_valid_sop]
	br_bclr[gpc_temp, 1, done#], defer[1]
	immed[out_valid, 0]

	immed[out_valid, 1]

	move[out_chunk_ptr, @egress_state_buf_ptr]
	and_shf_left[out_sop, gpc_temp, 0x1, 0]

	move[out_chunk_size, @egress_state_buf_size]
	; If the cuunk size is <= 64, this is EOP and the state can be cleared.
	; Otherwise, the chunk is not EOP and the state must be properly updated.
    .if(out_chunk_size <= 64)
        immed[out_eop, 1]
		immed[@egress_state_valid_sop, 0]
    .else
	    immed[out_eop, 0]
        alu[gpc_temp, out_chunk_size, -, 1, <<6]
		move[@egress_state_buf_size, gpc_temp]
        immed[out_chunk_size, 64]
        alu[gpc_temp, out_chunk_ptr, +, 1, <<6]
		move[@egress_state_buf_ptr, gpc_temp]
		; A 2 here indicates the next chunk is not SOP, but the state is still
		; valid.
		immed[@egress_state_valid_sop, 2]
    .endif

    done#:

    .endlocal
#endm

