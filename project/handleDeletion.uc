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
DL_Init[]
EthernetIngress_Init[]

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;;              Only Run One Thread
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
///////////////////////////////////////////////////

.local threadID
DL_GetThreadID [threadID]

;; the thread id is different for each microengine
;;  Since four threads per microengine, we can pull
;;  out the relative thread id by grabbing the first
;;  two bits.  In other words, threadID % 4

.local mask
immed32 (mask, 0x3)
alu[threadID, threadID, and, mask]

.endlocal // mask

.if (threadID != 0)
	.while (1)
		ctx_arb[voluntary]
		nop		; segment br prob fix
		nop		; segment br prob fix
	.endw
.endif
.endlocal // threadID

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;;        General Control Loop
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

.while (1)

	// get the current time
	.local $currentTime_lo, $currentTime_hi
	.xfer_order $currentTime_lo, $currentTime_hi

	; Read current time
	csr[read, $currentTime_lo, cycle_cnt], sig_done
	waitForFBI ()

	.local scratchAddress
	immed32 (scratchAddress, _SCRATCH_STORAGE_AREA_LOCATION)
	
	;; check connection entries
	.local $numConnEntries $cleanEntries
	.xfer_order $numConnEntries $cleanEntries

	scratch[read, $numConnEntries, scratchAddress, 3, 2], sig_done
	waitForScratch ()

	.local limit
	immed32 (limit, CONN_TABLE_CLEANING_THRESH)

	.if ($numConnEntries >= limit) || ($cleanEntries == 1)
		cleanConnEntries (limit)
	.endif
	.endlocal // limit

	.endlocal // $numConnEntries

	;; check flow entries
	.local $numFlowEntries $cleanEntries
	.xfer_order $numFlowEntries $cleanEntries

	scratch[read, $numFlowEntries, scratchAddress, 1, 2], sig_done
	waitForScratch ()

	.local limit
	immed32 (limit, FLOW_TABLE_CLEANING_THRESH)
	.if ($numFlowEntries >= limit) || ($cleanEntries == 1)
		cleanFlowEntries (limit)
	.endif

	.endlocal // limit
	.endlocal // $numFlowEntries $cleanEntries

	.local $zero
	immed32 ($zero, 0)

	scratch[write, $zero, scratchAddress, 2, 1], sig_done
	waitForScratch ()
	scratch[write, $zero, scratchAddress, 4, 1], sig_done
	waitForScratch ()
	.endlocal // zero

	.endlocal //scratchAddress
	
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;
	;;         sleep until next clean check
	;;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	.local cycleCounter
	alu[cycleCounter, --, B, $currentTime_lo]
	
	;; Read current time again
	csr[read, $currentTime_lo, cycle_cnt], sig_done
	waitForFBI ()

	.if ($currentTime_lo > cycleCounter)
		alu[cycleCounter, $currentTime_lo, -, cycleCounter]
	.else
		.local rest
		immed32 (rest, 0xffffffff)
		alu[rest, rest, -, cycleCounter]
		alu[cycleCounter, rest, +, $currentTime_lo]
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

	.endlocal // $currentTime_lo ...
.endw

.endlocal // reg1
.endlocal // default regs