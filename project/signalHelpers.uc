// signalHelpers.uc
// Greg Prier
// 6 Feb 2002

// A bunch of functions for use with signals

#ifndef SIGNAL_HELPERS_UC
#define SIGNAL_HELPERS_UC

/////////////////////////////////////////////////////////////////
//                                                             //
//                        Signal Control                       //
//                                                             //
/////////////////////////////////////////////////////////////////


// wait for a signal from an sdram reference.  This allows
//  the uengine to spin until the memory access has completed
//  The nops are needed because the signal is sent 2 cycles 
//  before the registers are valid.  See the br_!signal for
//  more info
// give the optional token sig_done to the memory reference
//  that you are waiting for
#macro waitForSdram ()
	wait#:
	br_!signal[sdram, wait#], guess_branch
	nop
	nop
#endm

// wait for a signal from an sram reference.  This allows
//  the uengine to spin until the memory access has completed
//  The nops are needed because the signal is sent 2 cycles 
//  before the registers are valid.  See the br_!signal for
//  more info
// give the optional token sig_done to the memory reference
//  that you are waiting for
#macro waitForSram ()
	wait#:
	br_!signal[sram, wait#], guess_branch
	nop
	nop
#endm

// wait for a signal from an scratch reference.  This allows
//  the uengine to spin until the memory access has completed
//  The nops are needed because the signal is sent 2 cycles 
//  before the registers are valid.  See the br_!signal for
//  more info
// give the optional token sig_done to the memory reference
//  that you are waiting for
#macro waitForScratch ()
	wait#:
	br_!signal[fbi, wait#], guess_branch
	nop
	nop
#endm

// wait for a signal from an fbi reference.  This allows
//  the uengine to spin until the memory access has completed
//  The nops are needed because the signal is sent 2 cycles 
//  before the registers are valid.  See the br_!signal for
//  more info
// give the optional token sig_done to the memory reference
//  that you are waiting for
// use this for setting csrs and hash calls
#macro waitForFBI ()
	wait#:
	br_!signal[fbi, wait#], guess_branch
	nop
	nop
#endm

/////////////////////////////////////////////////////////////////
//                                                             //
//                   Synchronization Primitives                //
//                                                             //
/////////////////////////////////////////////////////////////////

// use for locking the ip lock vars in scratch.  Part of controlling
//  who works on what ip
#macro down ()

	.local scrAddr
	immed32 (scrAddr, _SCRATCH_STORAGE_AREA_LOCATION)

	.local $lockVal
		
	alu[$lockVal, --, B, 0x1]

tryAgain#:

	scratch[bit_wr, $lockVal, scrAddr, 7, test_and_set_bits], sig_done
	waitForScratch()

	.if ($lockVal == 0x1)
		br[tryAgain#]
	.endif

	;; at this point we have a critical section, because no one
	;;  else is working on this ip

	.endlocal //$lockVal
	
	.endlocal // scratchAddress
	
#endm

// use for unlocking the ip lock vars in scratch.  Part of controlling
//  who works on what ip
#macro up ()

	.local scrAddr
	immed32 (scrAddr, _SCRATCH_STORAGE_AREA_LOCATION)

	.local $lockVal
		
	alu[$lockVal, --, B, 0x1]

	scratch[bit_wr, $lockVal, scrAddr, 7, clear_bits], sig_done
	waitForScratch()
	
	;; at this point we are out of the critical section.

	.endlocal //$lockVal
	
	.endlocal // scratchAddress

#endm

// lock a given ip address.  More succinctly, mark that you are 
//  working on it so that others won't step on you
#macro lockIP (ip)

	.local scrAddress
	immed32 (scrAddress, _SCRATCH_STORAGE_AREA_LOCATION)

	.local $lockIP1 $lockIP2
	.xfer_order $lockIP1 $lockIP2

tryAgain#:
	down ()

	scratch[read, $lockIP1, scrAddress, 5, 2], sig_done
	waitForScratch()

	.if (ip == $lockIP1) || (ip == $lockIP2)
		up ()
		br[tryAgain#]
	.endif

	.if ($lockIP1 == 0)
		alu[$lockIP1, --, B, ip]
		alu[$lockIP2, --, B, $lockIP2]
	.else
		alu[$lockIP1, --, B, $lockIP1]
		alu[$lockIP2, --, B, ip]
	.endif

	scratch[write, $lockIP1, scrAddress, 5, 2], sig_done
	waitForScratch ()

	up ()

	;; at this point we have a critical section, because no one
	;;  else is working on this ip

	.endlocal //$lockIP
	
	.endlocal // scratchAddress

#endm


#define MUTEX_WAS_LOCKED 0
#define MUTEX_WAS_UNLOCKED 1

// try to lock an ip.  If it works the first time it
//  it locked and MUTEX_WAS_UNLOCKED is returned.  If 
//  it fails the ip ISN'T lock and MUTEX_WAS_LOCKED
//  is returned.  This allows one to not busy wait but
//  still grab the lock if it is readily available.
#macro checkAndLockIP (prev, ip)

	.local scrAddress
	immed32 (scrAddress, _SCRATCH_STORAGE_AREA_LOCATION)

	.local $lockIP1 $lockIP2
	.xfer_order $lockIP1 $lockIP2

	down ()

	scratch[read, $lockIP1, scrAddress, 5, 2], sig_done
	waitForScratch()

	.if (ip == $lockIP1) || (ip == $lockIP2)
		immed32 (prev, MUTEX_WAS_LOCKED)
	.else
		immed32 (prev, MUTEX_WAS_UNLOCKED)
		.if ($lockIP1 == 0)
			alu[$lockIP1, --, B, ip]
			alu[$lockIP2, --, B, $lockIP2]
		.else
			alu[$lockIP1, --, B, $lockIP1]
			alu[$lockIP2, --, B, ip]
		.endif

		scratch[write, $lockIP1, scrAddress, 5, 2], sig_done
		waitForScratch ()
	.endif

	up ()

	.endlocal //$lockIP
	
	.endlocal // scratchAddress

#endm

// unlock an ip.
#macro unlockIP (ip)

	.local scrAddress
	immed32 (scrAddress, _SCRATCH_STORAGE_AREA_LOCATION)

	.local $otherIP1 $otherIP2
	.xfer_order $otherIP1 $otherIP2

	down ()
	scratch[read, $otherIP1, scrAddress, 5, 2], sig_done
	waitForScratch()
	
	;; unlock only yours
	.if ($otherIP1 == ip)
		alu[$otherIP1, --, B, 0]
		alu[$otherIP2, --, B, $otherIP2]
	.else
		alu[$otherIP1, --, B, $otherIP1]
		alu[$otherIP2, --, B, 0]
	.endif
	
	scratch[write, $otherIP1, scrAddress, 5, 2], sig_done
	waitForScratch()
	
	up ()

	;; at this point we are out of the critical section.

	.endlocal //$lockIP
	
	.endlocal // scratchAddress

#endm

////////////////////////////////////////////////////

// lock the number of entries fields in scratch
#macro downNumOfEntries ()

	.local scrAddr
	immed32 (scrAddr, _SCRATCH_STORAGE_AREA_LOCATION)

	.local $lockVal
		
	alu[$lockVal, --, B, 0x1]

tryAgain#:

	scratch[bit_wr, $lockVal, scrAddr, 8, test_and_set_bits], sig_done
	waitForScratch()

	.if ($lockVal == 0x1)
		br[tryAgain#]
	.endif

	;; at this point we have a critical section, because no one
	;;  else is working on this ip

	.endlocal //$lockVal
	
	.endlocal // scratchAddress
	
#endm

// unlock the number of entries fields in scratch
#macro upNumOfEntries ()

	.local scrAddr
	immed32 (scrAddr, _SCRATCH_STORAGE_AREA_LOCATION)

	.local $lockVal
		
	alu[$lockVal, --, B, 0x1]

	scratch[bit_wr, $lockVal, scrAddr, 8, clear_bits], sig_done
	waitForScratch()
	
	;; at this point we are out of the critical section.

	.endlocal //$lockVal
	
	.endlocal // scratchAddress

#endm

#ifdef UNDEF
#macro lockIP (ip)

	.local scrAddress
	immed32 (scrAddress, _SCRATCH_STORAGE_AREA_LOCATION)

	.local $lockIP1 $lockIP2
	.xfer_order $lockIP1 $lockIP2

tryAgain#:
	down ()

	scratch[read, $lockIP1, scrAddress, 5, 2], sig_done
	waitForScratch()

	.if (ip == $lockIP1) || (ip == $lockIP2)
		up ()
		br[tryAgain#]
	.endif

	.if ($lockIP1 == 0)
		alu[$lockIP1, --, B, ip]
		alu[$lockIP2, --, B, $lockIP2]
	.else
		alu[$lockIP1, --, B, $lockIP1]
		alu[$lockIP2, --, B, ip]
	.endif

	scratch[write, $lockIP1, scrAddress, 5, 2], sig_done
	waitForScratch ()

	up ()

	;; at this point we have a critical section, because no one
	;;  else is working on this ip

	.endlocal //$lockIP
	
	.endlocal // scratchAddress

#endm
#endif


/////////////////////////////////////////////////////////////////
//                                                             //
//                     Timing Functions                        //
//                                                             //
/////////////////////////////////////////////////////////////////

// sleep a certain number of seconds.  spin lock
//  time is modified
#macro spinSleep (time)

sleepStart#:

	.local cycleCounter
	alu[cycleCounter, --, B, 0]
	
	;; one second
	.local limit
	immed32 (limit, 233000000)

secondStart#:
	alu[--, limit, -, cycleCounter]
	br<=0[secondEnd#]
	;; five stage pipeline, so add some nops so that we
	;;  don't have to guess how many instructions
	;;  the above branch will take
	nop
	nop
	nop
	nop
	alu[cycleCounter, cycleCounter, +, 7]
	br[secondStart#]

secondEnd#:
	alu[time, time, -, 1]

	.if (time == 0)
		br[sleepDone#]
	.endif

	br[sleepStart#]
sleepDone#:

	.endlocal // limit
	.endlocal // cycleCounter

#endm // spinSleep


#endif // SIGNAL_HELPERS_UC
