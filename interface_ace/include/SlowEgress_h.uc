//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// SlowEgress_h.uc - The macros specific to SlowEgress
//
// Description:
//    This file contains macros specific to the SlowEgress block.  The 
//    EgressDispatch.uc will call the EgressInit, EgressAssign, and EgressFill
//    macros contained here.  They in turn call other macros contained here
//    and in Egress_h.uc, the file that contains generic Egress macros.
//


// If we are running without the workbench, we need to import some variables
// that are otherwise #defined
#ifndef USING_WORKBENCH
.import_var ME_NUMBER
.import_var EGRESS_CONTROL_BLOCK
.import_var EGRESS_START_FIFO
.import_var EGRESS_START_PORT
.import_var EGRESS_F2P_SHIFT
#endif

//////////////////////////////////////////////////////////////////////////////
// Macro: EgressInit
//
// Parameters:
//		None.
//
// Description:
//      This macro is called by the dispatch loop code when the microengine
//      starts running.  It initializes global state and the port state stored
//      in global registers.
//
// Register Usage:
//      4 GPR
#macro EgressInit[ ]
	; If we are running in isolation, we need to set up the IX Bus
	#ifdef DEBUG_XMIT
	.if(ctx() == 0)
		SetUpIXBusTransmitOnly
	.endif
	#endif

	immed[--, EGRESS_CONTROL_BLOCK]   ; deprecated import vars
	immed[--, EGRESS_FIFO_DIFF]

	; Find our thread ID and store it in a global
	.local myTID thread thread_max temp
	thread_id[myTID, ME_NUMBER]
	DL_SetThreadID[myTID]

	; Since the fill threads signal each other in a round-robin order, we will
	; set up a resister so each fill thread knows the thread ID of the next 
	; fill thread.  The last thread in the microengine needs to signal relative 
	; thread 1.
	add[nextTID, myTID, 1]
	and_shf_left[temp, nextTID, 0x3, 0]
	.if (temp == 0)
		sub[nextTID, nextTID, 3]
	.endif

    ; one thread does the work and signals the others
    .if(ctx() == 0)
		; Initialize the port state
		immed32[@egress_state_valid_sop0, 0]
		immed32[@egress_state_buf_ptr0, 0]
		immed32[@egress_state_buf_size0, 0]
		immed32[@egress_state_handle0, 0]
		immed32[@egress_state_valid_sop1, 0]
		immed32[@egress_state_buf_ptr1, 0]
		immed32[@egress_state_buf_size1, 0]
		immed32[@egress_state_handle1, 0]
		immed32[@egress_state_valid_sop2, 0]
		immed32[@egress_state_buf_ptr2, 0]
		immed32[@egress_state_buf_size2, 0]
		immed32[@egress_state_handle2, 0]
		immed32[@egress_state_valid_sop3, 0]
		immed32[@egress_state_buf_ptr3, 0]
		immed32[@egress_state_buf_size3, 0]
		immed32[@egress_state_handle3, 0]
		immed32[@egress_state_valid_sop4, 0]
		immed32[@egress_state_buf_ptr4, 0]
		immed32[@egress_state_buf_size4, 0]
		immed32[@egress_state_handle4, 0]
		immed32[@egress_state_valid_sop5, 0]
		immed32[@egress_state_buf_ptr5, 0]
		immed32[@egress_state_buf_size5, 0]
		immed32[@egress_state_handle5, 0]
		immed32[@egress_state_valid_sop6, 0]
		immed32[@egress_state_buf_ptr6, 0]
		immed32[@egress_state_buf_size6, 0]
		immed32[@egress_state_handle6, 0]
		immed32[@egress_state_valid_sop7, 0]
		immed32[@egress_state_buf_ptr7, 0]
		immed32[@egress_state_buf_size7, 0]
		immed32[@egress_state_handle7, 0]

        ; signal all of the threads
        shf_left[thread, ME_NUMBER, 2]
        add[thread_max, thread, 4]
        .while(thread < thread_max)
            _Signal[thread]
            add[thread, thread, 1]
        .endw
    .endif

    ctx_arb[inter_thread]

	; Each fill thread has a register that says what FIFO they are working on.
	; On each iteration, they will advance their FIFO element pointer to
	; 3 * EGRESS_FIFO_INCREMENT.  Since they do this increment before they do
	; any other work, we initialize their fifo values to the one before the 
	; first one we want them to work on.
	immed32[fifo, EGRESS_START_FIFO]
	add[fifo, fifo, 16]
	.if (ctx() == 1)
		sub[fifo, fifo, EGRESS_FIFO_INCREMENT]
		sub[fifo, fifo, EGRESS_FIFO_INCREMENT]
		sub[fifo, fifo, EGRESS_FIFO_INCREMENT]
		_Signal[myTID] ; This gets the signal rotation going
	.endif
	.if (ctx() == 2)
		sub[fifo, fifo, EGRESS_FIFO_INCREMENT]
		sub[fifo, fifo, EGRESS_FIFO_INCREMENT]
	.endif
	.if (ctx() == 3)
		sub[fifo, fifo, EGRESS_FIFO_INCREMENT]
	.endif

	.endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: EgressAssign
//
// Parameters:
//		in_buffer_handle   The buffer handle to assign to the fill threads.
//      in_port            The port to transmit the buffer on.  
//
// Description:
//      This macro is called by the dispatch loop code in the dispatch loop
//      context.  If the fill threads are working on a buffer for this port
//      already, it waits for the fill threads to complete the buffer they
//      are working on and then assigns the buffer to them by putting the
//      buffer information in the port state stored in global registers.
//
// Register Usage:
//      8 GPR
#macro EgressAssign[in_buffer_handle, in_port]
	; Get the buffer pointer and size for this buffer. Then wait for the
	; state to be invalid and set it up
	.local buf_ptr buf_size state_valid control_block byte_offset rel_port
		Buf_GetData[buf_ptr, in_buffer_handle]
		DL_GetBufferOffset[byte_offset]
		DL_GetBufferLength[buf_size]
		alu[buf_ptr, byte_offset, +, buf_ptr, <<3]
	    
		; Turn the port number into a relative port number.
		sub[rel_port, in_port, EGRESS_START_PORT]

		; Now we wait for the port state to become invalid so we can write
		; new data
		immed[state_valid, 1]
		.while (state_valid != 0)
			SlowEgress_GetPortState[state_valid, --, --, --, --, rel_port]
            ctx_arb[voluntary]
		.endw

		; Now that the port state is invalid, we write the new buffer into its
		; state
		SlowEgress_SavePortState[1, 1, buf_size, buf_ptr, in_buffer_handle, rel_port]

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
//      available, and then transmits it on the port it is supposed to go
//      out on.  It rotates through the ports in order, servicing a different
//      one for each packet chunk.
//
// Register Usage:
//      14 GPR
//      2 SRAM
#macro EgressFill[ ]
	.local valid chunk_ptr chunk_size sop eop abs_port rel_port buf_handle
	; We need to get a fifo to work on and a packet chunk to work on.  

	ctx_arb[voluntary]
	getting_packet_chunk#:

	; Compute the FIFO this thread should work on.
	add[fifo, fifo, EGRESS_FIFO_INCREMENT]
	add[fifo, fifo, EGRESS_FIFO_INCREMENT]
	add[fifo, fifo, EGRESS_FIFO_INCREMENT]
	and_shf_right[fifo, fifo, 0xf, 0]

	SlowEgress_ComputePort[abs_port, rel_port, fifo]

	; Get a packet chunk to work on.  This chunk comes from the port state
	; stored in global registers.  The state is initially put there by the 
	; fill macro and then retrieved and updated by this macro.
	SlowEgress_GetPacketChunk[valid, chunk_ptr, chunk_size, sop, eop, buf_handle, rel_port]

	got_packet_chunk#:

	alu[--, --, B, valid]
	br=0[skip_tfifo#]

	writing_tfifo#:
	; Write the packet chunk to the tfifo.  
	Egress_WriteFifo[chunk_ptr, chunk_size, fifo, abs_port, sop, eop]

	; We have a critical section around WaitForFifo to prevent other fill 
	; threads from unneccesarily beating up on the XMIT_PTR.
	; wait for our turn
	ctx_arb[inter_thread]
	Egress_WaitForFifo[fifo, 8]

	; Signal next thread to go
	_Signal[nextTID]

	; Wait for the assigned port to be ready for data.
	Egress_WaitForPortReady[abs_port]

	; This is the sdram signal generated by Egress_WriteFifo
	ctx_arb[sdram]

	; And then validate the fifo so the data goes out on the wire
	Egress_ValidateFifo[fifo]

    ; If this packet is complete, we discard it
	.if (eop == 1)
		Buf_Dispose[buf_handle]
	.endif

	br[end#]

	; We get to here if there is currently no data on the input queue that 
	; GetPacketChunk tried on this iteration.
	skip_tfifo#:

	; This basically writes an error control word in the fifo and validates it.
	Egress_SkipFifo[fifo]

	; Even when skipping, we need to participate in the signalling mutual
	; exclusion scheme mentioned above.
	ctx_arb[inter_thread]
	Egress_WaitForFifo[fifo, 8]
	_Signal[nextTID]

	Egress_ValidateFifo[fifo]

	end#:

	.endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: SlowEgress_ComputePort
//
// Parameters:
//     out_abs_port    The port to work on
//     out_rel_port    The port to work on relative to the EGRESS_START_PORT
//     in_fifo         The fifo we are working on
//
// Description:
//      This macro gets the the port to work on, based on a calculation with
//      the fifo and the mode we are in.
//
// Register Usage:
//		1 GPR
#macro SlowEgress_ComputePort[out_abs_port, out_rel_port, in_fifo]
	.local shft

	immed32[shft, EGRESS_F2P_SHIFT]
	and_shf_right[out_rel_port, 0x7, in_fifo, shft]
	add[out_abs_port, EGRESS_START_PORT, out_rel_port]

	.endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: SlowEgress_GetPacketChunk
//
// Parameters:
//     out_valid          1 if the chunk is valid.  0 otherwise.
//     out_chunk_ptr      A pointer to the packet chunk in SDRAM.  This pointer
//                        is byte addressed.
//     out_chunk_size     The size of the retrieved chunk
//     out_sop            1 if the packet is the start of a new packet
//     out_eop            1 if the packet is the end of a packet
//     out_handle         The buffer handle for the current buffer
//     in_port            The port to get the packet for
//
// Description:
//      This macro gets a packet chunk to transmit.  Chunks are
//      64 bytes or less.  If there is no data ready to be transmitted, the
//      out_valid parameter is 0. This macro looks in the global registers
//      that hold the port state to determine if there is data to transmit.
//
// Register Usage:
//      5 GPR
#macro SlowEgress_GetPacketChunk[out_valid, out_chunk_ptr, out_chunk_size, out_sop, out_eop, out_handle, in_port]
    .local new_bytes_left new_valid new_chunk_ptr

	; Read the state for this port
	SlowEgress_GetPortState[out_valid, out_sop, out_chunk_size, out_chunk_ptr, out_handle, in_port]
	
	; Check and see if there is a valid packet in the state
	alu[--, out_valid, -, 0]
	br=0[done#]

	; If the cuunk size is <= 64, this is EOP and the state can be cleared.
	; Otherwise, the chunk is not EOP and the state must be properly updated.
    .if(out_chunk_size <= 64)
        immed[out_eop, 1]
		immed[new_valid, 0]
    .else
	    immed[out_eop, 0]
		immed[new_valid, 1]
        alu[new_bytes_left, out_chunk_size, -, 1, <<6]
        immed[out_chunk_size, 64]
        alu[new_chunk_ptr, out_chunk_ptr, +, 1, <<6]
    .endif

	SlowEgress_SavePortState[new_valid, 0, new_bytes_left, new_chunk_ptr, out_handle, in_port]

	done#:

    .endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: SlowEgress_GetPortState
//
// Parameters:
//     out_valid          1 if the state indicates a valid state
//     out_sop            1 if the state indicate a start-of-packet
//     out_bytes_left     The number of bytes left in the buffer
//     out_buf_ptr        The SDRAM byte pointer to the buffer data
//     out_handle         The buffer handle for the current buffer
//     in_port            The port to get the state for
//
// Description:
//      This macro gets the current state of the buffer in progress for a
//		particular port.
//
// Register Usage:
//      1 GPR
#macro SlowEgress_GetPortState[out_valid, out_sop, out_bytes_left, out_buf_ptr, out_handle, in_port]
	.local gps_temp
		; Since we can't access registers like arrays, here we have to jump
		; based on the port number to code that will load the correct state
		; into registers.  We shift the port by 3 because the set of 
		; instructions for each port is 8 instructions long.
		shf_left[gps_temp, in_port, 3]
		jump[gps_temp, port0#], targets [port0#, port1#, port2#, port3#, port4#, port5#, port6#, port7#]
		
		port0#:
			alu[gps_temp, --, B, @egress_state_valid_sop0]
			alu[out_bytes_left, --, B, @egress_state_buf_size0]
			alu[out_buf_ptr, --, B, @egress_state_buf_ptr0]
			alu[out_handle, --, B, @egress_state_handle0]
			br[done#]
			nop
			nop
			nop
		port1#:
			alu[gps_temp, --, B, @egress_state_valid_sop1]
			alu[out_bytes_left, --, B, @egress_state_buf_size1]
			alu[out_buf_ptr, --, B, @egress_state_buf_ptr1]
			alu[out_handle, --, B, @egress_state_handle1]
			br[done#]
			nop
			nop
			nop
		port2#:
			alu[gps_temp, --, B, @egress_state_valid_sop2]
			alu[out_bytes_left, --, B, @egress_state_buf_size2]
			alu[out_buf_ptr, --, B, @egress_state_buf_ptr2]
			alu[out_handle, --, B, @egress_state_handle2]
			br[done#]
			nop
			nop
			nop
		port3#:
			alu[gps_temp, --, B, @egress_state_valid_sop3]
			alu[out_bytes_left, --, B, @egress_state_buf_size3]
			alu[out_buf_ptr, --, B, @egress_state_buf_ptr3]
			alu[out_handle, --, B, @egress_state_handle3]
			br[done#]
			nop
			nop
			nop
		port4#:
			alu[gps_temp, --, B, @egress_state_valid_sop4]
			alu[out_bytes_left, --, B, @egress_state_buf_size4]
			alu[out_buf_ptr, --, B, @egress_state_buf_ptr4]
			alu[out_handle, --, B, @egress_state_handle4]
			br[done#]
			nop
			nop
			nop
		port5#:
			alu[gps_temp, --, B, @egress_state_valid_sop5]
			alu[out_bytes_left, --, B, @egress_state_buf_size5]
			alu[out_buf_ptr, --, B, @egress_state_buf_ptr5]
			alu[out_handle, --, B, @egress_state_handle5]
			br[done#]
			nop
			nop
			nop
		port6#:
			alu[gps_temp, --, B, @egress_state_valid_sop6]
			alu[out_bytes_left, --, B, @egress_state_buf_size6]
			alu[out_buf_ptr, --, B, @egress_state_buf_ptr6]
			alu[out_handle, --, B, @egress_state_handle6]
			br[done#]
			nop
			nop
			nop
		port7#:
			alu[gps_temp, --, B, @egress_state_valid_sop7]
			alu[out_bytes_left, --, B, @egress_state_buf_size7]
			alu[out_buf_ptr, --, B, @egress_state_buf_ptr7]
			alu[out_handle, --, B, @egress_state_handle7]
			br[done#]

	done#:

		alu[out_valid, 0x1, AND, gps_temp, >>1]
		alu[out_sop, 0x1, AND, gps_temp]

	.endlocal

#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: SlowEgress_SavePortState
//
// Parameters:
//     in_valid           1 if the state indicates a valid state
//     in_sop             1 if the state indicate a start-of-packet
//     in_bytes_left      The number of bytes left in the buffer
//     in_buf_ptr         The SDRAM byte pointer to the buffer data
//     in_handle          The buffer handle for the current buffer
//     in_port            The port to get the state for
//
// Description:
//      This macro saves the current state of the buffer in progress for a
//		particular port.
//
// Register Usage:
//      2 GPR
#macro SlowEgress_SavePortState[in_valid, in_sop, in_bytes_left, in_buf_ptr, in_handle, in_port]
	.local gps_temp, jump_index
		; Since we can't access registers like arrays, here we have to jump
		; based on the port number to code that will load the correct state
		; into registers.  We shift the port by 3 because the set of 
		; instructions for each port is 8 instructions long.
		alu[gps_temp, --, B, in_sop]
		alu[gps_temp, gps_temp, OR, in_valid, <<1]
		shf_left[jump_index, in_port, 3]
		jump[jump_index, port0#], targets [port0#, port1#, port2#, port3#, port4#, port5#, port6#, port7#]
		
		port0#:
			alu[@egress_state_valid_sop0, --, B, gps_temp]
			alu[@egress_state_buf_size0, --, B, in_bytes_left]
			alu[@egress_state_buf_ptr0, --, B, in_buf_ptr]
			alu[@egress_state_handle0, --, B, in_handle]
			br[done#]
			nop
			nop
			nop
		port1#:
			alu[@egress_state_valid_sop1, --, B, gps_temp]
			alu[@egress_state_buf_size1, --, B, in_bytes_left]
			alu[@egress_state_buf_ptr1, --, B, in_buf_ptr]
			alu[@egress_state_handle1, --, B, in_handle]
			br[done#]
			nop
			nop
			nop
		port2#:
			alu[@egress_state_valid_sop2, --, B, gps_temp]
			alu[@egress_state_buf_size2, --, B, in_bytes_left]
			alu[@egress_state_buf_ptr2, --, B, in_buf_ptr]
			alu[@egress_state_handle2, --, B, in_handle]
			br[done#]
			nop
			nop
			nop
		port3#:
			alu[@egress_state_valid_sop3, --, B, gps_temp]
			alu[@egress_state_buf_size3, --, B, in_bytes_left]
			alu[@egress_state_buf_ptr3, --, B, in_buf_ptr]
			alu[@egress_state_handle3, --, B, in_handle]
			br[done#]
			nop
			nop
			nop
		port4#:
			alu[@egress_state_valid_sop4, --, B, gps_temp]
			alu[@egress_state_buf_size4, --, B, in_bytes_left]
			alu[@egress_state_buf_ptr4, --, B, in_buf_ptr]
			alu[@egress_state_handle4, --, B, in_handle]
			br[done#]
			nop
			nop
			nop
		port5#:
			alu[@egress_state_valid_sop5, --, B, gps_temp]
			alu[@egress_state_buf_size5, --, B, in_bytes_left]
			alu[@egress_state_buf_ptr5, --, B, in_buf_ptr]
			alu[@egress_state_handle5, --, B, in_handle]
			br[done#]
			nop
			nop
			nop
		port6#:
			alu[@egress_state_valid_sop6, --, B, gps_temp]
			alu[@egress_state_buf_size6, --, B, in_bytes_left]
			alu[@egress_state_buf_ptr6, --, B, in_buf_ptr]
			alu[@egress_state_handle6, --, B, in_handle]
			br[done#]
			nop
			nop
			nop
		port7#:
			alu[@egress_state_valid_sop7, --, B, gps_temp]
			alu[@egress_state_buf_size7, --, B, in_bytes_left]
			alu[@egress_state_buf_ptr7, --, B, in_buf_ptr]
			alu[@egress_state_handle7, --, B, in_handle]
			br[done#]

	done#:

	.endlocal

#endm
