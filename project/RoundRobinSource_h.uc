//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// RoundRobin.uc - A scheduler that schedules packets from different ports in
//				   a round robin fashion.  Each port is represented by a single 
//                 queue.
//
// Description:
//    

#macro RoundRobin_Init[ ]
	immed32[rr_active_port, RR_START_PORT]
#endm

#macro RoundRobinSource[ ]
.local $active_bitvec queue_grp queue_num

	immed[dl_buffer_handle, IX_BUFFER_NULL]

	; Read the active bit vector for the group of queues
	DL_GetQueueGrp[queue_grp]

#if 0
	.local bitvec_addr
	immed[bitvec_addr, SCRATCH_QUEUE_BASE]
	scratch[read, $active_bitvec, bitvec_addr, queue_grp, 1], ctx_swap
	.endlocal

	; Check if the current port has packets
	alu[--, rr_active_port, B, 0]
	alu[--, 1, AND, $active_bitvec, >>indirect]
	br=0[incr_port#]
#endif


	Buf_Dequeue[queue_grp, rr_active_port, dl_buffer_handle, dl_reg1]
	DL_SetQueueNum[rr_active_port]

incr_port#:
	; Increment active_port based on the ports assigned to this dispatch loop
	.if (rr_active_port == RR_END_PORT)
		immed32[rr_active_port, RR_START_PORT]
	.else
		alu[rr_active_port, rr_active_port, +, RR_PORT_INCR]
	.endif

	immed[dl_next_block, 1]
.endlocal

#endm