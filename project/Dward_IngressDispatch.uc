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

#ifdef UNDEF

.local threadID
DL_GetThreadID [threadID]

.if (threadID > 1)
	nop
	nop
	.while (1)
		ctx_arb[voluntary]
	.endw
//	ctx_arb[kill]
	nop
	nop
.endif
.endlocal

#endif

// for testing stuff only
//br[testing#]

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



.local $$gregtest

immed32[$$gregtest, 4]

alu[$$gregtest, $$gregtest, +, 1]
alu[$$gregtest, $$gregtest, +, 1]

.endlocal

.local indexOut errorCode val temp3

immed32[val, 0x0a010007]

.while (1)

	immed32 [temp3, 3]
	tableLookup (indexOut, errorCode, val)

	alu[val, val, - , 1]
	
.endw

		tableLookup (indexOut, errorCode, val)

.endlocal //indexOut ...


////////////////////////////////////////////////////
///   testing stuff
////////////////////////////////////////////////////



// testing stuff

.local base
	// update the list info
	immed32[base, _SCRATCH_STORAGE_AREA_LOCATION]

	.local $head $number
	.xfer_order $head $number

	scratch[read, $head, base, 0, 2], no_option

	immed32[$head, 2]
	alu[$number, --, B, 31]

	scratch[write, $head, base, 0, 2], no_option
	.endlocal

	// update the first value

	// these appear to be quad word offsets, which isn't
	//  what the docs say...
	immed32[base, _FLOW_TABLE_ENTRIES_LOCATION]

	.local $$rec_from $$rec_bytes $$sent_from $$sent_bytes
	.xfer_order $$rec_from $$rec_bytes $$sent_from $$sent_bytes

	sdram[read, $$rec_from, base, 0, 2], no_option

	immed32[$$rec_from, 5]
	immed32[$$rec_bytes, 6]
	immed32[$$sent_from, 7]
	immed32[$$sent_bytes, 8]

	sdram[write, $$rec_from, base, 0, 2], sig_done ;no_option
//	ctx_arb[sdram]				// wait for the write to complete

	waitForSdram ()	
//	wait1#:
//	br_!signal[sdram, wait#], guess_branch
//	nop
//	nop
	
	sdram[read, $$rec_from, base, 16, 2], no_option

	immed32[$$rec_from, 10]
	immed32[$$rec_bytes, 11]
	immed32[$$sent_from, 12]
	immed32[$$sent_bytes, 13]

	sdram[write, $$rec_from, base, 16, 2], sig_done ;no_option

	waitForSdram ()

//	ctx_arb[sdram]

	.endlocal

.endlocal
	



.while (1)
ctx_arb[voluntary]
nop		; segment br prob fix
nop		; segment br prob fix
.endw

//#endif //UNDEF
