/*
**                      INTEL CORPORATION PROPRIETARY INFORMATION
**      This software is supplied under the terms of a license agreement or
**      nondisclosure agreement with Intel Corporation and may not be copied
**      or disclosed except in accordance with the terms of that agreement.
**              Copyright (C) 2000 Intel Corporation. All rights Reserved.
*/

// DispatchLoop_h.uc

#include "stdmac.uc"
#include "Utils_h.uc"
#include "Buf_h.uc"
#include "packetq.uc"

; Global variables for the dispatch loop are packed into 3 registers as shown below
;
; dl_reg1
;        8             8                     16
; +-------------------------------------------------------------+
; | input_port  |buffer_offset |       buffer_length            |
; +-------------------------------------------------------------+
;
; dl_reg2
;        8             8               8              8
; +-------------------------------------------------------------+
; | Ace_tag     | seq_num      |     SAcount  |      rx_stat    |
; +-------------------------------------------------------------+
;
; dl_reg3
;         8            8                     16
; +-------------------------------------------------------------+
; |except_code  |  queue_grp   |          queue_num             |
; +-------------------------------------------------------------+
;
; dl_reg4
;        8              8                    16
; +-------------------------------------------------------------+
; |     unused  |  thread_id   |          flowID                |
; +-------------------------------------------------------------+

;
; The following macros are used to access the packed variables

/////////////////////////////////////////////////////////////////////
// Macro: DL_SetInputPort
//
// Parameters:
//    in_input_port		- (IN) port on which the packet was received.
//    
// Description:
//    This macro is used by source microblocks to set the port on which 
//    the packet was received.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_SetInputPort[in_input_port]
	ld_field[dl_reg1, 1000, in_input_port, <<24]
#endm


/////////////////////////////////////////////////////////////////////
// Macro: DL_GetInputPort
//
// Parameters:
//    out_input_port	- (OUT) port on which the packet was received.
//                        Valid range is 0 to 255.
//
// Description:
//    This macro is used to get the port on which the packet being processed
//    was received.  Valid range is 0 to 255.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_GetInputPort[out_input_port]
	alu_shf[out_input_port, --, B, dl_reg1, >>24]
#endm


/////////////////////////////////////////////////////////////////////
// Macro: DL_SetBufferOffset
//
// Parameters:
//
//    in_buffer_offset		- (IN) The offset of packet data from the start of
//                            of the buffer in SDRAM in bytes.
// Description:
//    This macro is used to set the offset of the packet data from the start of
//    the buffer in SDRAM.  This macro is used by the ingress source blocks to 
//    initialize the offset.  Any microblock that encapsulates/decapsulates the
//    packet should use this macro to update the offset.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_SetBufferOffset[in_buffer_offset]
	ld_field[dl_reg1, 0100, in_buffer_offset, <<16]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_GetBufferOffset
//
// Parameters:
//
//    out_buffer_offset		- (OUT) Offset of the packet data from the
//                            start of the packet buffer in SDRAM in bytes.
// Description:
//    This macro is used to get the offset of the packet data from the start
//    of the packet buffer.  This can be combined with Buf_GetData to obtain
//    the pointer to the packet data in SDRAM.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_GetBufferOffset[out_buffer_offset]
	ld_field_w_clr[out_buffer_offset, 0001, dl_reg1, >>16]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_SetBufferLength
//
// Parameters:
//
//    in_buffer_length	- (IN) the length of the packet in bytes.
//
// Description:
//    This macro is used to set the length of the packet data.
//    This macro is used by the ingress source blocks to 
//    initialize the length.  Any microblock that encapsulates/decapsulates the
//    packet should use this macro to update the length.
//
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_SetBufferLength[in_buffer_length]
	ld_field[dl_reg1, 0011, in_buffer_length]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_GetBufferLength
//
// Parameters:
//
//	  out_buffer_length		- (OUT) the length of the packet in bytes.
//
// Description:
//    This macro is used to get the length of the packet in bytes.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_GetBufferLength[out_buffer_length]
	alu[out_buffer_length, 0, +16, dl_reg1]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_SetAceTag
//
// Parameters:
//
//	  in_ace_tag	- (IN) The tag of the ACE the buffer is destined to
//                    on the SA
//
// Description:
//    This macro is used to set the ACE tag of the destination microACE
//    when the packet is sent to the SA.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_SetAceTag[in_ace_tag]
	ld_field[dl_reg2, 1000, in_ace_tag, <<24]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_GetAceTag
//
// Parameters:
//
//    out_ace_tag	- (OUT) The ace tag of the destination micro ACE component
//                    on the SA.
// Description:
//    This macro is used by DL_SASink[] to extract the tag of the destination
//    microACE when the buffer is sent to the SA.
//
// Returns:
//
// Context:
//
// Comments:
//     

#macro DL_GetAceTag[out_ace_tag]
	ld_field_w_clr[out_ace_tag, 0001, dl_reg2, >>24]
#endm




/////////////////////////////////////////////////////////////////////
// Macro: DL_SetSAcount
//
// Parameters:
//	   in_SAcount	- (IN) the polling interval count for polling the queue
//                    from the SA to ME.
//
// Description:
//     This macro is used to set the polling interval count for polling the
//     the SA-to-ME ring.  This count is initialized in the DL_Init[ ] macro
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_SetSAcount[in_SAcount]
	ld_field[dl_reg2, 0010, in_SAcount, <<8]
#endm


/////////////////////////////////////////////////////////////////////
// Macro: DL_GetSAcount
//
// Parameters:
//    out_SAcount	- (OUT) the polling interval count for the SA-to-ME ring.
//
// Description:
//	   This macro is used to get the polling interval count for polling the
//     the SA-to-ME ring.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_GetSAcount[out_SAcount]
	ld_field_w_clr[out_SAcount, 0001, dl_reg2, >>8]
#endm


/////////////////////////////////////////////////////////////////////
// Macro: DL_IncrAndGetSAcount
//
// Parameters:
//    out_SAcount	- (OUT) the polling interval count for the SA-to-ME ring.
//
// Description:
//	   This macro is used to get the polling interval count for polling the
//     the SA-to-ME ring.  This macro increments the SAcount before returning.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_IncrAndGetSAcount[out_SAcount]
	DL_GetSAcount[out_SAcount]
	alu[out_SAcount, out_SAcount, +8, 1]
	DL_SetSAcount[out_SAcount]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_SetSeqNum
//
// Parameters:
//    in_seq_num	- (IN) seq number in the range 0 to 31.
//
// Description:
//    This macro is used to set the enqueue sequence number for a packet
//    received on a fast port.  For packets received from the SA on a
//    dispatch loop with a fast ingress source block, the seq number is
//    set to SEQNUM_IGNORE
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_SetSeqNum[in_seq_num]
	ld_field[dl_reg2, 0100, in_seq_num, <<16]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_GetSeqNum
//
// Parameters:
//    out_seq_num	- (OUT) The sequence number in the range 0 to 31
//
// Description:
//    This macro is used to get the sequence number of a packet recieved 
//    on a fast port.  For packets received from the SA this macro returns
//    SEQNUM_IGNORE
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_GetSeqNum[out_seq_num]
	ld_field_w_clr[out_seq_num, 0001, dl_reg2, >>16]
#endm




/////////////////////////////////////////////////////////////////////
// Macro: DL_SetRxStat
//
// Parameters:
//    in_rxstat		- (IN) the receive status flags for the packet
//
// Description:
//    This macro is used by the ingress source microblocks to set the 
//    receive status flags for a packet.  
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_SetRxStat[in_rxstat]
	ld_field[dl_reg2, 0001, in_rxstat]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_GetRxStat
//
// Parameters:
//    out_rxstat	- (OUT) The receive status flags for the packet being
//                    processed.
//
// Description:
//    This macro is used to get the receive status flags for the packet being
//    processed.  This macro is used by DL_SASink to write the rxstat to the
//    packet meta data in SRAM.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_GetRxStat[out_rxstat]
	alu[out_rxstat, 0, +8, dl_reg2]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_SetQueueGrp
//
// Parameters:
//    in_queue_grp		- (IN) Queue group identifier for the packet being
//                        processed.
//
// Description:
//    This macro is used to set the queue group identifier for the packet being
//    processed.  This value should be hardcoded to 0 for IXA SDK 2.0.    
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_SetQueueGrp[in_queue_grp]
	ld_field[dl_reg3, 0100, in_queue_grp, <<16]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_GetQueueGrp
//
// Parameters:
//    out_queue_grp		- (OUT) the queue group identifier for the packet
//
// Description:
//    This macro is used to get the queue group identifier for the packet
//    being processed.  This value is 0 for IXA SDK 2.0.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_GetQueueGrp[out_queue_grp]
	ld_field_w_clr[out_queue_grp, 0001, dl_reg3, >>16]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_SetQueueNum
//
// Parameters:
//    in_queue_num		- (IN) The queue number of the packet being processed.
//
// Description:
//    This macro is used to set the queue number for the packet being processed.
//    For IXA SDK 2.0 this should be set to the output port number. 
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_SetQueueNum[in_queue_num]
	ld_field[dl_reg3, 0011, in_queue_num]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_GetQueueNum
//
// Parameters:
//    out_queue_num		- (OUT) The queue number for the packet being processed.
//                        Valid range is 0 to 255.
//
// Description:
//    This macro is used to get the queue number for the packet being processed.
//    For IXA SDK 2.0 this is the same as the output port number.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_GetQueueNum[out_queue_num]
	alu[out_queue_num, 0, +16, dl_reg3]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_SetOutputPort
//
// Parameters:
//    in_output_port	- (IN) The port number on which the packet is to be
//                        transmitted.
//
// Description:
//    This macro is used to set the output port number for the packet being processed.
//    For IXA SDK 2.0 this will be the same as the queue number. 
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_SetOutputPort[in_output_port]
	DL_SetQueueNum[in_output_port]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_GetOutputPort
//
// Parameters:
//    out_output_port	- (OUT) The port number over which the packet is to be
//                        transmitted.  Valid range is 0 to 255.
//
// Description:
//    This macro is used to get the output port for the packet being processed.
//    For IXA SDK 2.0 this is the same as the queue number.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_GetOutputPort[out_output_port]
	DL_GetQueueNum[out_output_port]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_SetExceptionCode
//
// Parameters:
//	  in_exception_code		- (IN) the exception code set by a microblock
//                            when the packet is sent to the SA.  Valid
//                            range is 0 to 255.
//
// Description:
//    This macro is used to set an opaque 8-bit exception code which will
//    be passed to the microACE SA component when the packet is sent to
//    it.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_SetExceptionCode[in_exception_code]
	ld_field[dl_reg3, 1000, in_exception_code, <<24]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_GetExceptionCode
//
// Parameters:
//    out_exception_code	- (OUT) the exception code set by the microblock
//                            when the packet is sent to the SA.
//
// Description:
//    This macro is used by DL_SASink to get the exception code set by a 
//    microblock when the packet is sent to the SA.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_GetExceptionCode[out_exception_code]
	ld_field_w_clr[out_exception_code, 0001, dl_reg3, >>24]
#endm


/////////////////////////////////////////////////////////////////////
// Macro: DL_SetThreadID
//
// Parameters:
//
//    in_thread_id	- (IN) the thread id from 0 to 23.
//
// Description:
//    This macro is used to store the thread id in a global register.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_SetThreadID[in_thread_id]
	ld_field[dl_reg4, 0100, in_thread_id, <<16]
#endm


/////////////////////////////////////////////////////////////////////
// Macro: DL_GetThreadID
//
// Parameters:
//     out_thread_id	-(OUT) the thread id from 0 to 23.
//	  
// Description:
//     This returns the id of the thread calling the macro.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_GetThreadID[out_thread_id]
	ld_field_w_clr[out_thread_id, 0001, dl_reg4, >>16]
#endm


/////////////////////////////////////////////////////////////////////
// Macro: DL_SetFlowID
//
// Parameters:
//	  in_flow_id		- (IN) the flowID for the packet in the range
//                         0 to 65535
//
// Description:
//    This macro is used to by a classifier to set the flowID for the packet.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_SetFlowID[in_flow_id]
	ld_field[dl_reg4, 0011, in_flow_id]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_GetFlowID
//
// Parameters:
//    out_flow_id	- (OUT) the flowID
//
// Description:
//    This macro returns the flowID of the packet. 
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_GetFlowID[out_flow_id]
	alu[out_flow_id, 0, +16, dl_reg4]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_SASink
//
// Parameters:
//
// Description:
//    This macro is called whenever a microblock returns the value
//    IX_EXCEPTION.  This macro queues the buffer to a ring that is
//    is dequeued by the resource manager on the SA.  The microblock
//    may set the exception code by calling DL_SetExceptionCode 
//    before returning IX_EXCEPTION.  If the ring to SA is full, the
//    packet is dropped.  
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_SASink[ ]
.local ace_tag full exception_code length 
	DL_GetAceTag[ace_tag]
	DL_GetExceptionCode[exception_code]
	DL_GetBufferLength[length]

	; Need to write one SRAM word in packet buffer meta data 
	; containing <input_port, output_port, rxstat, offset>
.local input_port output_port offset rxstat $meta meta_ptr temp
	DL_GetInputPort[input_port]
	DL_GetQueueNum[output_port]
	DL_GetBufferOffset[offset]
	DL_GetRxStat[rxstat]
	ld_field[temp, 0001, input_port]
	ld_field[temp, 0010, output_port, <<8]
	ld_field[temp, 0100, rxstat, <<16]
	ld_field[temp, 1000, offset, <<24]
	move[$meta, temp]
	Buf_GetMeta[meta_ptr, dl_buffer_handle]
	sram[write, $meta, meta_ptr, BUF_DESC_IFNUM_OFFSET, 1], ctx_swap
.endlocal

	DL_WaitForSeqNum[ ]
	Buf_SendToSA[full, dl_buffer_handle, ace_tag, exception_code, length]
	.if (full != 0)
		Buf_Dispose[dl_buffer_handle]
	.endif
    DL_IncrSeqNum[ ]
.endlocal
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_MESink
//
// Parameters:
//
// Description:
//    This macro is called at the end of a dispatch loop to pass the
//    packet onto the next microblock group.  This macro queues the
//    packet onto a ME-to-ME ring.  For IXA SDK 2.0, the ring is determined
//    by the output port number.  If the ring is full, the packet is
//    dropped.
//
// Returns:
//
// Context:
//
// Comments:
//  

#macro DL_MESink[ ]
.local queue_grp queue_num full  
	DL_GetQueueGrp[queue_grp]
	DL_GetOutputPort[queue_num]
	immed[full, FAST_PORT1]
	alu[--, queue_num, -, full]
	br=0[fast_port#], guess_branch, defer[1]
	immed[full, FAST_PORT2]
	alu[--, queue_num, -, full]
	br=0[fast_port#], guess_branch
	Buf_Enqueue_Slow[full, queue_grp, queue_num, dl_buffer_handle, dl_reg1]
	nop		// 2k control store restriction
	nop		// 2k control store restriction
	br[done_enq#]
fast_port#:
	Buf_Enqueue_Fast[full, queue_grp, queue_num, dl_buffer_handle, dl_reg1]
done_enq#:
	alu[--, full, -, 0]
	br=0[end#], guess_branch
	Buf_Dispose[dl_buffer_handle]

	;.if (full != 0)
	;	Buf_Dispose[dl_buffer_handle]
	;.endif
end#:
.endlocal
#endm


/////////////////////////////////////////////////////////////////////
// Macro: DL_SASource
//
// Parameters:
//
// Description:
//    This macro is called at the beginning of the dispatch loop to 
//    poll the SA-to-ME ring and dequeue packets from that ring.  This
//    macro polls the SA-to-ME ring once every SA_CONSUME_NUM times through
//    the dispatch loop.  SA_CONSUME_NUM can be between 0 and 63 and can
//    be used to tune the performance for packets coming from the SA.  Only
//    the thread indicated by SA_CONSUME_THREAD will poll and dequeue from
//    the SA-to-ME ring.  This limits the performance hit caused by all
//    threads trying to dequeue every so often.  On the ingress side dispatch
//    loop, SA_CONSUME_THREAD is the first fast ingress thread.  On the egress
//    side, SA_CONSUME_THREAD is the scheduler thread.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_SASource[ ]
.local tempa buffer_length frame_offset fastport_seqnum SAcount $meta meta_ptr output_port input_port myTID
	immed[dl_buffer_handle, IX_BUFFER_NULL]
	DL_GetThreadID[myTID]
	alu[--, myTID, -, SA_CONSUME_THREAD]
	br!=0[end#], guess_branch
		DL_IncrAndGetSAcount[SAcount]
		immed[tempa, SA_CONSUME_NUM]
		alu[--, tempa, -, SAcount]
		br!=0[end#], guess_branch
			immed[SAcount, 0]
			DL_SetSAcount[SAcount]
			Buf_GetFromSA[dl_buffer_handle, dl_next_block, frame_offset, buffer_length]
			; Read the buffer meta word containing the output_port
			.if (dl_buffer_handle != IX_BUFFER_NULL)				
				immed[fastport_seqnum, SEQNUM_IGNORE]
				DL_SetBufferOffset[frame_offset]
				DL_SetSeqNum[fastport_seqnum]
				DL_SetBufferLength[buffer_length]
				Buf_GetMeta[meta_ptr, dl_buffer_handle]
				sram[read, $meta, meta_ptr, BUF_DESC_IFNUM_OFFSET, 1], ctx_swap
				alu[input_port, 0, +8, $meta]
				alu[output_port, 0, +8, $meta, >>8]
				DL_SetInputPort[input_port]
				DL_SetQueueNum[output_port]
			.endif
end#:
.endlocal
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_EgressSink
//
// Parameters:
//
// Description:
//    This macro is called at the end of the egress side dispatch loop.
//    This macro assigns a packet for transmit by one of the three transmit
//    threads.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_EgressSink[ ]
.local output_port temp
	DL_GetQueueNum[output_port]
	EgressAssign[dl_buffer_handle, output_port]
	;immed32[temp, 0x19]
	;scratch[incr, --, temp, 0, 1]
.endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Function: DL_Drop
//
//
// Description:
//    This macro is used by a dispatch loop to stop processing of a buffer and
//    return the buffer's storage to the "heap" (freestore)
//
// Returns:
//    N/A
//
// Context:
//
// Comments:
//  
#macro DL_Drop[ ]
; macro DL_Drop[ ]
	DL_WaitAndIncrSeqNum[ ]
	Buf_Dispose[dl_buffer_handle]
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_Init
//
// Parameters:
//
// Description:
//    This macro is used to initialize the variables for the dispatch loop.
//
// Returns:
//
// Context:
//
// Comments:
//     FIX:: This macro should also initialize the thread IDs.  
//
#macro DL_Init[ ]
	immed[dl_reg1, 0]
	immed[dl_reg2, 0]
	immed[dl_reg3, 0]
	immed[dl_buffer_handle, IX_BUFFER_NULL]
	immed[dl_next_block, IX_EXCEPTION]

	;xbuf_alloc[$$frame_header, 8]

	; initialize
	.local SAcount queue_grp
	immed[SAcount, 0]
	DL_SetSAcount[SAcount]
	immed[queue_grp, 0]
	DL_SetQueueGrp[queue_grp]
	.endlocal
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_WaitAndIncrSeqNum
//
// Parameters:
//
// Description:
//    This primitive blocks until the current dispatch loop sequence
//    number is active and then increments it.  In essence, this routine
//    both obtains the sequence number "lock" and immediately releases
//    it.  This should only be used where critical operations do not
//    need to occur between the lock take and release.
//    This is done to maintain packet sequencing.
//	  The build flag _FAST_INGRESS_SEQ_NUM should be defined to 1 for the
//	  the first fast port and 2 for the second fast port.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_WaitAndIncrSeqNum[ ]
    DL_WaitForSeqNum[ ]
    DL_IncrSeqNum[ ]
#endm


/////////////////////////////////////////////////////////////////////
// Macro: DL_WaitForSeqNum
//
// Parameters:
//
// Description:
//    This primitive blocks until the current sequence number is
//    active.  This maintains packet ordering within the fast
//    ports.  The build flag _FAST_INGRESS_SEQ_NUM should be defined 
//    to 1 for the the first fast port and 2 for the second fast port.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_WaitForSeqNum[ ]
#ifdef _FAST_INGRESS_SEQ_NUM
.local seqnum
	DL_GetSeqNum[seqnum]
	alu[--, seqnum, -, SEQNUM_IGNORE]
	br=0[end#]
#if (_FAST_INGRESS_SEQ_NUM == 1)
	_packetq_fast_seq_check[seqnum, ENQUEUE_SEQ1]
#endif
#if (_FAST_INGRESS_SEQ_NUM == 2)
	_packetq_fast_seq_check[seqnum, ENQUEUE_SEQ2]
#endif
end#:
.endlocal
#endif
#endm

/////////////////////////////////////////////////////////////////////
// Macro: DL_IncrSeqNum
//
// Parameters:
//
// Description:
//    This primitive increments the hardware sequence number.  This
//    should only be done after a call to DL_WaitForSeqNum and effectively
//    means that the current buffer has been either enqueued or dropped.
//	  The build flag _FAST_INGRESS_SEQ_NUM should be defined to 1 for the
//	  the first fast port and 2 for the second fast port.
//
// Returns:
//
// Context:
//
// Comments:
//  
#macro DL_IncrSeqNum[ ]
#ifdef _FAST_INGRESS_SEQ_NUM
.local seqnum
	DL_GetSeqNum[seqnum]
	alu[--, seqnum, -, SEQNUM_IGNORE]
	br=0[end#]
#if (_FAST_INGRESS_SEQ_NUM == 1)
	fast_wr[3, INCR_ENQ_NUM1]
#endif
#if (_FAST_INGRESS_SEQ_NUM == 2)
	fast_wr[3, INCR_ENQ_NUM2]
#endif
end#:
.endlocal
#endif
#endm
