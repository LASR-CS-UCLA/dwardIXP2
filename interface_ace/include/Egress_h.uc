//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// EgressMEB_h.uc - The egress MEB macros
//
// Description:
//    This file contains macros that are used by both the FastEgress and 
//    SlowEgress building blocks.
//
// Contents:
//    SetUpIXBusTransmitOnly
//    Egress_WaitForFifo
//    Egress_WaitForFifoInvalid
//    Egress_WriteFifo
//    Egress_ValidateFifo
//    Egress_SkipFifo
//    Egress_ReleaseFifo
//    Egress_GetFifo
//


#include "stdmac.uc"
#include "field.uc"
#include "xbuf.uc"
#include "Buf_h.uc"
#include "Utils_h.uc"

// If we are running without the workbench, we need to import some variables
// that are otherwise #defined
#ifndef USING_WORKBENCH
.import_var EGRESS_FIFO_INCREMENT
.import_var EGRESS_FIFO_DIFF
#endif

//////////////////////////////////////////////////////////////////////////////
// Macro: SetUpIXBusTransmitOnly
//
// Parameters:
//     none 
//
// Description:
//     This macro sets up the IX Bus for transmitting only.  It is used
//     basically for debugging purposes.  In a production environment this
//     initialization would be done in the core initialization routines or
//     in the Interface ACE core code
//
// Register Usage:
//     2 GPR
//     1 SRAM
#macro SetUpIXBusTransmitOnly
    .local temp1 temp2 $xfer0
    ; First, need to set up the readybus sequence.  I'm not quite sure what this
    ; does but it appears that it turns on receiving and transmitting and turns
    ; on autopushing of registers to be defined in a later step.
    ; ReadyBus Program:
    ;      0: Rxrdy MAC 0 to 1  (0xdb)
    ;      1: NOP               (0x1f)
    ;      2: Txrdy MAC 0 to 1  (0xd7)
    ;      3: NOP               (0x1f)
    ;      4: NOP               (0x1f)
    ;      5: NOP               (0x1f)
    ;      6: NOP               (0x1f)
    ;      7: NOP               (0x1f)
    ;      8: NOP               (0x1f)
    ;      9: NOP               (0x1f)
    ;      10: NOP              (0x1f)
    ;      11: NOP              (0x1f)

    ;immed[temp2, 0x1fd7]
    ;immed[temp1, 0x1fdb]
    ;immed[temp2, 0x00d7]
    ;immed[temp1, 0x00db]
	immed[temp2, 0x00b7]
	immed[temp1, 0x00bb]
    alu[$xfer0, temp1, +, temp2, <<16]
    csr[write, $xfer0, RDYBUS_TEMPLATE_PROG1], ctx_swap

    ;immed[temp1, 0x1f1f]
    ;immed[temp2, 0x1f1f]
    immed[temp1, 0x0000]
    immed[temp2, 0x0000]
    alu[$xfer0, temp1, +, temp2, <<16]
    csr[write, $xfer0, RDYBUS_TEMPLATE_PROG2], ctx_swap
    csr[write, $xfer0, RDYBUS_TEMPLATE_PROG3], ctx_swap

    ; Set the number of cycles in each iteration of the ReadyBus program
    immed[$xfer0, 0]
    csr[write, $xfer0, RDYBUS_SYNCH_COUNT_DEFAULT], ctx_swap

    ; Now, set the control information for the ReadyBus interface
    ; ER = 1 (Enable ReadyBus Sequencer)
    ; TM = 1 (1-2 MAC Mode)
    ; FM = 1 (64-bit bi-directional IXBus)
    ; MS = 1 (ReadyBus Master)
    ; ML = 0 (Single IXP mode)
    ; ST = 0 (MACs return status after EOP)
    ; EI = 0 (Big Endian)
    ;immed[$xfer0, 0x0f00]
	immed[$xfer0, 0x0900]
    csr[write, $xfer0, RDYBUS_TEMPLATE_CTL], ctx_swap

    ; Set up transmit state machine
    ; XMIT_RDY_CTL
    ; 11:DVB = 0 (No Dual Valid Bit Mode)
    ; Everything else zero since no autopushing
    immed[$xfer0, 0x0]
    csr[write, $xfer0, XMIT_RDY_CTL], ctx_swap

    .endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: Egress_WaitForFifo
//
// Parameters:
//     in_fifo            The fifo to wait for
//	   wanted_diff		  difference to wait for. 
//
// Description:
//     This macro waits for the XMIT_PTR to be within wanted_diff of the specified 
//     fifo.
//
// Register Usage:
//     1 GPR
//     1 SRAM
#macro Egress_WaitForFifo[in_fifo, wanted_diff]
    .local $status_reg diff
    
    ; The MACs only allow a certain amount of data and a certain number of
    ; packets (2) to be in the transmit fifo for a particular port at a time.
    ; If it is not ready for packets it will de-assert the ready bit.  In order
    ; to get an accurate reading of the ready bit, we have to wait for the IX
    ; Bus TFIFO to put all of its packets for a particular port into the 
    ; transmit MAC.
	read_register#:
    	csr[read, $status_reg, XMIT_PTR], ctx_swap
		;
		; We want to compute the different between the in_fofo nd the current
		; location.  We avoid doing branches by doing the following.  First
		; add the queue size (16) to the in_fifo.  This always makes in_fifo>status.
		; then we subtract the current location. and mask off the upper bits
		; (outside of queue size).  This will work for both wrapped and unwrapped
		; values.  
		alu[diff, in_fifo, +, 16]
        alu[diff, diff, -, $status_reg]
		alu[diff, diff, AND, 0xf]

		alu[--, diff, -, wanted_diff]
		br>=0[read_register#]
    .endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: Egress_WaitForFifoInvalid
//
// Parameters:
//     in_fifo      The fifo to wait for. 
//
// Description:
//     This macro waits for the specified fifo to become invalid.  This 
//     indicates that the transmit state machine is done processing it.
//
// Register Usage:
//     2 GPR
//     1 SRAM
#macro Egress_WaitForFifoInvalid[in_fifo]
    .local tfifo_busy $xmit_rdy temp1

    ; wait for the bit in XMIT_RDY_CTL to clear
    immed[tfifo_busy, 1]
    .while(tfifo_busy != 0)
        csr[read, $xmit_rdy, XMIT_RDY_CTL], ctx_swap, defer[1]
        alu[temp1, --, B, 0x1, <<16]
        alu_shf_right[tfifo_busy, temp1, AND, $xmit_rdy, in_fifo]
    .endw

    .endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: Egress_WaitForPortReady
//
// Parameters:
//     in_port      The port to wait for. 
//
// Description:
//     This macro waits for the XMIT_RDY bit for the specified port to become
//     1, indicating the MAC is ready for more data.
//
// Register Usage:
//     1 SRAM
#macro Egress_WaitForPortReady[in_port]
    .local $status_reg 

    ; Wait for this port to be ready
	check_xmit_rdy#:
    csr[read, $status_reg, XMIT_RDY_LO], ctx_swap
    alu_shf_right[--, 0x1, AND, $status_reg, in_port]
	br=0[check_xmit_rdy#]

    .endlocal
#endm

#macro Egress_CheckPortReady[out_port_ready, in_port]
    .local $status_reg 

    csr[read, $status_reg, XMIT_RDY_LO], ctx_swap
    alu_shf_right[out_port_ready, 0x1, AND, $status_reg, in_port]

    .endlocal
#endm

#macro Egress_WaitForFifoAndPort[out_port_ready, in_fifo, wanted_diff, in_port, in_port_ready_attempts]
    .local $xmitptr $port_rdy diff ready_attempts
    
    ; The MACs only allow a certain amount of data and a certain number of
    ; packets (2) to be in the transmit fifo for a particular port at a time.
    ; If it is not ready for packets it will de-assert the ready bit.  In order
    ; to get an accurate reading of the ready bit, we have to wait for the IX
    ; Bus TFIFO to put all of its packets for a particular port into the 
    ; transmit MAC.
	move[ready_attempts, in_port_ready_attempts]
	immed[out_port_ready, 0]
	read_xmit_ptr#:
   		csr[read, $xmitptr, XMIT_PTR]
       	csr[read, $port_rdy, XMIT_RDY_LO], ctx_swap, defer[1]
		alu[diff, in_fifo, +, 16]
        alu[diff, diff, -, $xmitptr]
		alu[diff, diff, AND, 0xf]

		alu[--, diff, -, wanted_diff]
		br>=0[read_xmit_ptr#]
	    alu_shf_right[--, 0x1, AND, $port_rdy, in_port]
		br!=0[done_port_ready#], guess_branch
	read_xmit_rdy#:
		sub[ready_attempts, ready_attempts, 1]
		br=0[done_port_not_ready#]
       	csr[read, $port_rdy, XMIT_RDY_LO], ctx_swap
	    alu_shf_right[--, 0x1, AND, $port_rdy, in_port]
		br=0[read_xmit_rdy#]
	
	done_port_ready#:
	immed[out_port_ready, 1]
	
	done_port_not_ready#:
	;nop
	;nop
	;nop
	;scratch[incr, --, in_fifo, 16, 1]

    .endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: Egress_WriteFifo
//
// Parameters:
//      in_data         The pointer to the data to write to the TFIFO.  This
//                      pointer should be byte-addressed
//      in_bytes        The number of bytes to write into the TFIFO element
//      in_fifo         The fifo element to write to
//      in_port         The port the data should be transmitted on
//      in_sop          1 if this chunk is the start of a packet
//      in_eop          1 if this chunk is the end of a packet
//
// Description:
//      This macro writes the specified data into a fifo element.  It also
//      writes the control word for that element.
//
// Register Usage:
//     6 GPR
//     2 SRAM
#macro Egress_WriteFifo[in_data, in_bytes, in_fifo, in_port, in_sop, in_eop]
    .local temp1 quadwords last_bytes control_word offset data
    xbuf_alloc[$fifo_control, 2]

    ; Figure out the number of quadwords - 1
    alu[temp1, in_bytes, -, 1]
    alu[quadwords, --, B, temp1, >>3]
    ; Figure out the number of bytes in last quadword - 1
    alu[last_bytes, temp1, AND, 0x7]

	; Calculate the offset and the data pointer
	alu[data, --, B, in_data, >>3]
	alu[offset, in_data, AND, 0x7]

    ; Now write the packet into the tfifo
    alu[temp1, --, B, in_fifo, <<7]
    alu[temp1, temp1, +, 0x1, <<20]
	alu[temp1, temp1, +, offset, <<12]
    alu[--, temp1, +, quadwords, <<16]
    sdram[t_fifo_wr, --, data, 0, 1], indirect_ref, sig_done
	;ctx_arb[voluntary]

    ; Now that the packet is in the tfifo, we need to write the control word in
    ; the tfifo
    immed[$fifo_control[1], 0]
    alu[control_word, in_port, OR, in_eop, <<9]
    alu[control_word, control_word, +, in_sop, <<8]
    alu[control_word, control_word, +, quadwords, <<13]
    alu[control_word, control_word, +, last_bytes, <<10]

    move[$fifo_control[0], control_word]
    immed[temp1, 128]
    alu[temp1, temp1, +, in_fifo, <<1]
    t_fifo_wr[$fifo_control[0], temp1, 0, 1], ctx_swap

    ;Debug_Assert(!BIT(control_word, 18));
    ;Debug_Assert(!BIT(control_word, 17));
    ;Debug_Assert(!BIT(control_word, 16));
    ;Debug_Journal[control_word]

    ;ctx_arb[sdram]

    xbuf_free[$fifo_control]
    .endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: Egress_ValidateFifo
//
// Parameters:
//      in_fifo         The fifo element to validate
//
// Description:
//      This macro validates a transmit fifo.  This indicates to the hardware 
//      state machine that it should process the element.
//
// Register Usage:
//     2 GPR
#macro Egress_ValidateFifo[in_fifo]
    .local temp1

    ; Now validate the tfifo
    immed[temp1, 0x8000]
    alu[--, temp1, OR, in_fifo, <<5]
    fast_wr[0, xmit_validate], indirect_ref
    .endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: Egress_SkipFifo
//
// Parameters:
//      in_fifo         The fifo element to skip
//
// Description:
//      This macro tells the transmit state machine to skip processing a fifo
//      element by writing an error code in the control word and validating
//      the element.
//
// Register Usage:
//     2 GPR
//     2 SRAM
#macro Egress_SkipFifo[in_fifo]
    .local temp1 temp2
    xbuf_alloc[$fifo_control, 2]

    ; To skip this tfifo, we just assert ERR in the control word.  This will
    ; cause the transmit state machine to skip this tfifo
    immed[$fifo_control[1], 0]
    immed[$fifo_control[0], 128]
    immed[temp2, 128]
    alu[temp1, temp2, +, in_fifo, <<1]
    t_fifo_wr[$fifo_control[0], temp1, 0, 1], ctx_swap

    xbuf_free[$fifo_control]
    .endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: Egress_GetFifo
//
// Parameters:
//     out_fifo     The fifo to work on.
//     LOCK			1 if this macro should lock down the fifo. 
//
// Description:
//     This macro uses global state to assign a fifo to an egress
//     thread.  This is atomic within a microengine so that there is no need 
//     for external synchronization.  Use the locking mechanism only if the
//     fill threads have the potential to catch up to one another.
//
// Register Usage:
//     2 GPR
#macro Egress_GetFifo[out_fifo, LOCK]
    .local gf_temp fifo_busy

    ; Now, wait for the next one to free
    move[out_fifo, @egress_current_fifo]
	; If the LOCK constant is 1, this section of code will spin on a bit in
	; a global register until it clears, indicating that the thread working
	; on the FIFO is done with it.
	#if (LOCK == 1)
	    move[gf_temp, @fifos_being_serviced]
	    alu_shf_right[fifo_busy, 1, AND, gf_temp, out_fifo]
	    .while(fifo_busy == 1)
	        ctx_arb[voluntary]
	        move[out_fifo, @egress_current_fifo]
	        move[gf_temp, @fifos_being_serviced]
	        alu_shf_right[fifo_busy, 1, AND, gf_temp, out_fifo]
	    .endw

	    ; Finally, mark the fifo busy
	    alu_shf_left[gf_temp, gf_temp, OR, 1, out_fifo]
	    move[@fifos_being_serviced, gf_temp]
	#endif

    ; Compute the new fifo
    add[gf_temp, out_fifo, EGRESS_FIFO_INCREMENT]
	alu[gf_temp, gf_temp, AND, 0xf]
    move[@egress_current_fifo, gf_temp]

    .endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Macro: Egress_ReleaseFifo
//
// Parameters:
//     in_fifo     The fifo this thread is no longer working on.
//
// Description:
//     This macro releases a fifo to be used by another thread.  Only use this
//     macro if you are using Egress_GetFifo with LOCK = 1.
//
// Register Usage:
//     1 GPR
#macro Egress_ReleaseFifo[in_fifo]
	.local rf_temp
    ; Unreserve the fifo by clearing the reserved bit
    move[rf_temp, @fifos_being_serviced]
    alu_shf_left[rf_temp, rf_temp, AND~, 1, in_fifo]
    move[@fifos_being_serviced, rf_temp]
	.endlocal
#endm

