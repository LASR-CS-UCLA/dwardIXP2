// handleDeletion.uc
// Greg Prier
// 6 Feb 2003


; Define some constants
#define SA_CONSUME_NUM     31
#define SEQNUM_IGNORE	   31
#define IX_EXCEPTION  		0

; Define variables that are global for the dispatch loop
.local dl_reg1 dl_reg2 dl_reg3 dl_buffer_handle dl_next_block

#include "DispatchLoop_h.uc"
#include "DispatchLoopImportVars.h"
#include "EthernetIngress.uc"

#include "signalHelpers.uc"
#include "deletion.uc"
#include "DwardControlBlock.h"

; Do initialization
;initialize the variables for the dispatch loop
;;DL_Init[]
;;EthernetIngress_Init[]

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;;              Only Run One Thread
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
///////////////////////////////////////////////////

.local threadID
;;DL_GetThreadID [threadID]

;;#macro thread_id(out_tid, in_ueng_id)
	.local	_thread_mask
		immed[_thread_mask, 3]
		local_csr_rd[ACTIVE_CTX_STS]
		alu[out_tid, _thread_mask, and, 0]	// 0 here is replaced by ctx#
		alu[threadID, --, B, out_tid]
	.endlocal


;; the thread id is different for each microengine
;;  Since four threads per microengine, we can pull
;;  out the relative thread id by grabbing the first
;;  two bits.  In other words, threadID % 4

;;.local mask
;;immed32 (mask, 0x3)
;;alu[threadID, threadID, and, mask]

;;.endlocal // mask

.if (threadID != 0)
	.while (1)
		ctx_arb[voluntary]
		nop		; segment br prob fix
		nop		; segment br prob fix
	.endw
.endif
.endlocal // threadID


// testing
//br[testing#]


#ifdef NO_DWARD
	br[noDward#]
#endif

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;;        General Control Loop
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

.while (1)

	// get the current time
	.local $currTime_lo, $currTime_hi
	.xfer_order $currTime_lo, $currTime_hi

	; Read current time
	csr[read, $currTime_lo, cycle_cnt], sig_done
	waitForFBI ()

	.local scratchAddress
	immed32 (scratchAddress, _SCRATCH_STORAGE_AREA_LOCATION)
	
	;; check connection entries
	.local $numConnEntries $cleanEntries
	.xfer_order $numConnEntries $cleanEntries

	;; don't need to lock because we will correct for descrepancies
	;;  later
	scratch[read, $numConnEntries, scratchAddress, 3, 2], sig_done
	waitForScratch ()

	.local limit
	immed32 (limit, CONN_TABLE_CLEANING_THRESH)

//	.if ($numConnEntries >= limit) || ($cleanEntries == 1)

		alu[limit, --, B, $numConnEntries]

		cleanConnEntries (limit, $currTime_lo, $currTime_hi)

		;; limit now has the number of entries that are left, 
		;;  from this threads point of view.  Others could have
		;;  been added from the other ME that we don't know
		;;  about.  To account for this we reread the num of 
		;;  entries stored in memory, compare it to the original,
		;;  and adjust it accordingly
		.local original
		alu[original, --, B, $numConnEntries]

		;; have to lock because we need an atomic read, modify,
		;;  a write cycle
		downNumOfEntries ()

		;; only read one
		scratch[read, $numConnEntries, scratchAddress, 3, 1], sig_done
		waitForScratch ()

		.local diff
		;; the number in memory can only be larger since we are
		;;  the only thread deleting and the other threads (ME) 
		;;  can only add. This is therefore safe.
		alu[diff, $numConnEntries, -, original]

//		alu[original, original, +, diff]

		;; limit has the number the table now has.  Add diff into
		;;  this
		alu[$numConnEntries, limit, +, diff]

		.endlocal // diff
//		alu[$numConnEntries, --, B, original]

		scratch[write, $numConnEntries, scratchAddress, 3, 1], sig_done
		waitForScratch ()

		upNumOfEntries()

		.endlocal // original		

//	.endif
	.endlocal // limit

	.endlocal // $numConnEntries

	;; check flow entries
	.local $numFlowEntries $cleanEntries
	.xfer_order $numFlowEntries $cleanEntries

	scratch[read, $numFlowEntries, scratchAddress, 1, 2], sig_done
	waitForScratch ()

	.local limit
	immed32 (limit, FLOW_TABLE_CLEANING_THRESH)
//	.if ($numFlowEntries >= limit) || ($cleanEntries == 1)

		alu[limit, --, B, $numFlowEntries]

		cleanFlowEntries (limit, $currTime_lo, $currTime_hi)

		;; limit now has the number of entries that are left, 
		;;  from this threads point of view.  Others could have
		;;  been added from the other ME that we don't know
		;;  about.  To account for this we reread the num of 
		;;  entries stored in memory, compare it to the original,
		;;  and adjust it accordingly
		.local original
		alu[original, --, B, $numFlowEntries]

		;; have to lock because we need an atomic read, modify,
		;;  a write cycle
		downNumOfEntries ()

		;; only read one
		scratch[read, $numFlowEntries, scratchAddress, 3, 1], sig_done
		waitForScratch ()

		.local diff
		;; the number in memory can only be larger since we are
		;;  the only thread deleting and the other threads (ME) 
		;;  can only add. This is therefore safe.
		alu[diff, $numFlowEntries, -, original]

//		alu[original, original, +, diff]

		;; limit has the number the table now has.  Add diff into
		;;  this
		alu[$numFlowEntries, limit, +, diff]

		.endlocal // diff
//		alu[$numFlowEntries, --, B, original]

		scratch[write, $numFlowEntries, scratchAddress, 3, 1], sig_done
		waitForScratch ()

		upNumOfEntries()

		.endlocal // original

//	.endif

	.endlocal // limit
	.endlocal // $numFlowEntries $cleanEntries

	;; reset the clean entries flags
	.local $zero
	immed32 ($zero, 0)

	scratch[write, $zero, scratchAddress, 2, 1], sig_done
	waitForScratch ()
	scratch[write, $zero, scratchAddress, 4, 1], sig_done
	waitForScratch ()

	;; update that we completed a loop run
    scratch[incr, --, scratchAddress, 15, 1], no_signal

	.endlocal // zero

	.endlocal //scratchAddress

	
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;
	;;         sleep until next clean check
	;;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	.local cycleCounter
	alu[cycleCounter, --, B, $currTime_lo]
	
	;; Read current time again
	csr[read, $currTime_lo, cycle_cnt], sig_done
	waitForFBI ()

	.if ($currTime_lo > cycleCounter)
		alu[cycleCounter, $currTime_lo, -, cycleCounter]
	.else
		.local rest
		immed32 (rest, 0xffffffff)
		alu[rest, rest, -, cycleCounter]
		alu[cycleCounter, rest, +, $currTime_lo]
		.endlocal //rest
	.endif

	;; now, cycleCounter has the time that has elapsed while
	;;  running the loops

	.local limit
	immed32 (limit, DATA_STRUCTURE_CLEAN_PERIOD)

sleepStart#:
	alu[--, limit, -, cycleCounter]
	br<=0[sleepEnd#]
	;; five stage pipeline, so add some nops so that we
	;;  don't have to guess how many instructions
	;;  the above branch will take
	nop
	nop
	nop
	nop
	alu[cycleCounter, cycleCounter, +, 7]
	br[sleepStart#]

sleepEnd#:

	.endlocal // limit

	.endlocal // $currTime_lo ...
.endw



//////////////////////////////////
//// testing area
testing#:

#ifdef UNDEF

;; subtraction test

.local a_hi a_lo b_hi b_lo coll_hi coll_lo

immed32 (a_hi, 19)
immed32 (a_lo, 2000000000)
immed32 (b_hi, 15)
immed32 (b_lo, 4000000000)


alu[b_lo, --, ~B, b_lo]
alu[b_hi, --, ~B, b_hi]

;; load carry
.local t
immed32 (t, 0xffffffff)
alu[--, t, +, 1]
;; carry is now 1
.endlocal //t

alu[coll_lo, a_lo, +carry, b_lo]
alu[coll_hi, a_hi, +carry, b_hi]

nop
nop

immed32 (a_hi, 19)
immed32 (a_lo, 4000000000)
immed32 (b_hi, 15)
immed32 (b_lo, 2000000000)

alu[b_lo, --, ~B, b_lo]
alu[b_hi, --, ~B, b_hi]

;; load carry
.local t
immed32 (t, 0xffffffff)
alu[--, t, +, 1]
;; carry is now 1
.endlocal //t

alu[coll_lo, a_lo, +carry, b_lo]
alu[coll_hi, a_hi, +carry, b_hi]

nop
nop

.endlocal 
#endif


#ifdef UNDEF
	;; wait 17 seconds
	.local sleepTime
	.local ipToLock

	immed32 (sleepTime, 17)
	spinSleep(sleepTime)

	immed32 (ipToLock, 1)
	lockIP (ipToLock)

	immed32 (sleepTime, 9)
	spinSleep(sleepTime)

	immed32 (ipToLock, 1)
	unlockIP (ipToLock)


	immed32 (sleepTime, 13)
	spinSleep(sleepTime)

	immed32 (ipToLock, 4)
	lockIP (ipToLock)

.local addr
immed32 (addr, _SCRATCH_STORAGE_AREA_LOCATION)

.local $x
immed32 ($x, 20)

scratch[write, $x, addr, 3, 1], sig_done
waitForScratch()

.endlocal
.endlocal

	immed32 (sleepTime, 12)
	spinSleep(sleepTime)

	immed32 (ipToLock, 4)
	unlockIP (ipToLock)

	.endlocal
	.endlocal


#endif

noDward#:

	.while (1)
		nop
	.endw



.endlocal // reg1
.endlocal // default regs