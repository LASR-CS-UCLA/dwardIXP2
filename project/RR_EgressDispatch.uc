//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// EgressDispatch.uc - The dispatch loop for egress side micro blocks.
//
// Description:
//    This file contains the dispatch loop for the egress side micro blocks.
//    The specific example shown here is for IXA SDK 2.0 with Round-Robin scheduling
// 	  among the ports.
//
//    This file is not meant to be a top-level source file.  This file should be
// 	  included in either the FastEgress or the SlowEgress source files.
// 

; Define some constants
#define SA_CONSUME_NUM     63
#define SEQNUM_IGNORE	   31
#define IX_EXCEPTION        0

; Define variables that are global for the dispatch loop
.local dl_reg1 dl_reg2 dl_reg3 dl_buffer_handle dl_next_block rr_active_port

#include "DispatchLoop_h.uc"
#include "DispatchLoopImportVars.h"
#include "EthernetEgress.uc"

; Do initialization
DL_Init[ ]
EgressInit[]
RoundRobin_Init[]

; Only relative thread 0 runs the dispatch loop.  The others fill TFIFOs
.if (ctx()!=0)
	br[fill#]
.endif

; Run the dispatch loop for the scheduler thread (thread 0)
.while(1)
	; SA consume
	DL_SASource[ ]
	.if (dl_buffer_handle == IX_BUFFER_NULL)
		br[Main_Dispatch#]
	.elif (dl_next_block == EGRESS_TAG)
		br[DL_EgressSink#]
	.else
		br[DL_Drop#]
	.endif

Main_Dispatch#:
    ctx_arb[voluntary]
	RoundRobinSource[ ]
    ctx_arb[voluntary]
	.if (dl_buffer_handle == IX_BUFFER_NULL)
		.continue
	.endif

	.if (dl_next_block == 1)
		br[DL_EgressSink#]
	.else
		br[DL_Drop#]
	.endif
	
DL_EgressSink#:
	DL_EgressSink[ ]
	egress_done#:		; for simulation performance measurements
		nop
	.continue

DL_Drop#:
	DL_Drop[ ]

.endw
nop
nop
nop

; This is the fill loop that runs on threads 1, 2, and 3.

fill#:

.while (1)
	;ctx_arb[voluntary]
	EgressFill[ ]
.endw
nop
nop
nop

.endlocal
