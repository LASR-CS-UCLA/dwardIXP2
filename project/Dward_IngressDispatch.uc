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
.local dl_reg1 dl_reg2 dl_reg3 dl_buffer_handle dl_next_block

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

flowHashInit ()
connHashInit ()

// for testing stuff only
//br[testing#]
nop
nop

////////////////////////////////////////////////////////////////


; Run the dispatch loop
.while(1)
	ctx_arb[voluntary]

	EthernetIngress[ ]

	ctx_arb[voluntary]

	.if (dl_buffer_handle == IX_BUFFER_NULL)
		.continue
	.endif

	.if (dl_next_block != 1)
		br[DL_Drop#]
	.endif

    Counter()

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

#ifndef NO_DWARD	
	dwardIt()
#else
	alu[dl_next_block, --, B, PACKET_PASS]
#endif

    nop
    br[NearReturn#]

.segment 0
    NearReturn#:
	// End segment hack

	.if (dl_next_block == PACKET_PASS)		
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


.local outResult1 outResult2 peerIP localIP ports

immed32 (peerIP, 0x83b3bb6e)
immed32 (localIP, 0x83b3bb6b)
immed32 (ports, 0x001682b5)

Hash96Bits(outResult1, outResult2, peerIP, localIP, ports)

nop
nop
nop

immed32 (peerIP, 0x83b3bb6e)
immed32 (localIP, 0x83b3bb6b)
immed32 (ports, 0x0)

Hash96Bits(outResult1, outResult2, peerIP, localIP, ports)

nop
nop

.endlocal

#ifdef UNDEF


// test locking stuff

.local sleepTime
immed32 (sleepTime, 9)
spinSleep (sleepTime)

.local ipToLock

;; grab the lock
immed32 (ipToLock, 2)
lockIP (ipToLock)

;; wait 4 sec

immed32 (sleepTime, 4)
spinSleep (sleepTime)

;; unlock
immed32 (ipToLock, 2)
unlockIP (ipToLock)

immed32 (sleepTime, 4)
spinSleep (sleepTime)

immed32 (sleepTime, 6)
spinSleep (sleepTime)

immed32 (ipToLock, 3)
lockIP (ipToLock)

;; wait 6 sec
immed32 (sleepTime, 6)
spinSleep (sleepTime)

immed32 (ipToLock, 3)
unlockIP (ipToLock)

immed32 (sleepTime, 6)
spinSleep (sleepTime)

immed32 (sleepTime, 4)
spinSleep (sleepTime)


immed32 (sleepTime, 6)
spinSleep (sleepTime)

;; lock ip.  we should have to wait on this one
immed32 (ipToLock, 4)
lockIP (ipToLock)

.local addr
immed32 (addr, _SCRATCH_STORAGE_AREA_LOCATION)

.local $x
immed32 ($x, 34)

scratch[write, $x, addr, 3, 1], sig_done
waitForScratch()

.endlocal
.endlocal

;; wait six
immed32 (sleepTime, 6)
spinSleep (sleepTime)

;; unlock
immed32 (ipToLock, 4)
unlockIP (ipToLock)

;; done with test
.endlocal
.endlocal

#endif

//testMath ()

#ifdef UNDEF

.local ad er pIP lIP pt ty keeper

immed32 (pIP, 1)
immed32 (lIP, 2)
immed32 (pt, 2)
immed32 (ty, CONN_TYPE_TCP)

connLookup(ad, er, pIP, lIP, pt, ty)

alu[keeper, --, B, ad]


nop


immed32 (pIP, 1)
immed32 (lIP, 2)
immed32 (pt, 89)
immed32 (ty, CONN_TYPE_UDP)

connLookup(ad, er, pIP, lIP, pt, ty)


nop

//immed32 (pIP, 1)
//immed32 (lIP, 2)
//immed32 (pt, 89)
//immed32 (ty, CONN_TYPE_UDP)

//connLookup(ad, er, pIP, lIP, pt, ty)

nop


;; delete the first one

.local $$x0 $$x1
.xfer_order $$x0 $$x1
immed32($$x0, 1)
immed32 ($$x1, 0)
sdram[write, $$x0, keeper, 0, 1]
.endlocal //$$x0...

immed32 (pIP, 1)
immed32 (lIP, 2)
immed32 (pt, 89)
immed32 (ty, CONN_TYPE_UDP)

connLookup(ad, er, pIP, lIP, pt, ty)

immed32 (pIP, 1)
immed32 (lIP, 23)
immed32 (pt, 89)
immed32 (ty, CONN_TYPE_UDP)

connLookup(ad, er, pIP, lIP, pt, ty)


immed32 (pIP, 1)
immed32 (lIP, 2)
immed32 (pt, 2)
immed32 (ty, CONN_TYPE_TCP)

connLookup(ad, er, pIP, lIP, pt, ty)

nop
nop

.endlocal

#endif

#ifdef UNDEF

.local loc
immed32(loc, _CONN_TABLE_LOCATION)

.local $$x0 $$x1 $$x2 $$x3 $$x4 $$x5 $$x6 $$x7 
.xfer_order $$x0 $$x1 $$x2 $$x3 $$x4 $$x5 $$x6 $$x7 

.local address

alu[address, --, B, 0]

.while (address < 18)

immed32($$x0, 1)
immed32($$x1, 2)
immed32($$x2, 3)
immed32($$x3, 4)
immed32($$x4, 5)
immed32($$x5, 6)
immed32($$x6, 7)
immed32($$x7, 8)

sdram[write, $$x0, loc, address, 4]

alu[address, address, +, 4]

.endw

.endlocal //address
.endlocal //$$x0
.endlocal //loc

#endif



.while (1)
ctx_arb[voluntary]
nop		; segment br prob fix
nop		; segment br prob fix
.endw

//#endif //UNDEF
