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

#endif // SIGNAL_HELPERS_UC
