//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// IngressDispatch.uc - The dispatch loop for ingress side micro blocks.
//
// Description:
//    This file contains the dispatch loop for the ingress side micro blocks.
//    The specific example shown here is for the IXA SDK 2.0 ingress side processing.
//
//    This file is not meant to be a top-level source file.  This file should be
// 	  included in either the FastIngress or the SlowIngress source files.
// 

; Define some constants
#define SA_CONSUME_NUM     31
#define SEQNUM_IGNORE	   31
#define IX_EXCEPTION  		0

; Define variables that are global for the dispatch loop
.local 	dl_reg1 dl_reg2 dl_reg3 dl_buffer_handle dl_next_block

#include "DispatchLoop_h.uc"
#include "DispatchLoopImportVars.h"
#include "EthernetIngress.uc"

#include "mathFunctions.uc"

#include "Dward.uc"

;#ifdef SIMULATION
;#include "Simulator_Init_h.uc"
;SimulatorIngress_Init[]
;#endif SIMULATION

; Do initialization
;initialize the variables for the dispatch loop
DL_Init[]
EthernetIngress_Init[]
Counter_Init[]

// for testing stuff only
//br[testing#]
nop
nop

////////////////////////////////////////////////////////////////


; Run the dispatch loop
.while(1)
	ctx_arb[voluntary]

	EthernetIngress[ ]
	.if (dl_buffer_handle == IX_BUFFER_NULL)
		.continue
	.endif

	.if (dl_next_block != 1)
		br[DL_Drop#]
	.endif

	// since our code is more than 1024 instructions,
	//  we need it to span multiple segments
	//  We have to explicitely tell the assembler
	//  which segment to put the code into, and we
	//  do that here

	// Begin segment hack   
    nop
    br[FarEntry#]
.segment 1
    FarEntry#:
    Counter()
    nop
    br[NearReturn#]

.segment 0
    NearReturn#:
	// End segment hack

	.if (dl_next_block == PASS_PACKET)
		br[DL_MESink#]
	.else
		br[DL_Drop#]
	.endif

DL_MESink#:

	; we are going to send packets inbound on port 1 to 
	;  outbound on port 2 and vice versa
	.local outputPort incomingPort
	DL_GetInputPort[incomingPort]
	.if (incomingPort == 0)
		immed32[outputPort, 1]
	.elif (incomingPort == 1)
		immed32[outputPort, 0]
	.endif

	DL_SetOutputPort[outputPort]

	// beats me, but the comments in the function say to
	//  do this so I do it. :)
	DL_SetQueueNum[outputPort]

	.endlocal

	DL_MESink[ ]	;this macro is called at the end of the dispatch loop to pass the packet onto the next microblock group
	nop
	.continue

DL_Drop#:
	DL_Drop[ ]	;this macro is used by the dispatch loop to stop processing of a buffer

.endw
nop
nop
nop
.endlocal



//#ifdef UNDEF

testing#:

///////////////////////////////////////////////////
//   Use only to run on one thread
///////////////////////////////////////////////////

.local threadID
DL_GetThreadID [threadID]

.if (threadID != 0)
	.while (1)
		ctx_arb[voluntary]
		nop		; segment br prob fix
		nop		; segment br prob fix
	.endw
.endif
.endlocal

////////////////////////////////////////////////////
///   testing stuff
////////////////////////////////////////////////////

testMath ()




.while (1)
ctx_arb[voluntary]
nop		; segment br prob fix
nop		; segment br prob fix
.endw

//#endif //UNDEF
