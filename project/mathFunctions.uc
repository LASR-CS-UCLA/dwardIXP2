;; mathFunctions.uc
;; Greg Prier
;; 20 Jan 2002

;; a bunch of math functions needed for dward

#ifndef MATH_FUNCTIONS_UC
#define MATH_FUNCTIONS_UC


;; D-Ward uses the value a/(a + b) to control
;;  how quickly stuff is rate limited, etc.
;;  We need a way to caluculate this and apply
;;  it to an integer value
;; Args:
;; result		the result of inputValue * a / (a + b)
;; inputValue	value to reduced
;; inputA		A in the above equation
;; inputB		B in the above equation
#macro AoverAplusB (outResult, inputValue, inputA, inputB)

	;; C	denominator
	;; reducingValue	the value to be added, if needed,
	;;  				to the result on each interation
	;; outputMask		which digit currently working on
	;; result			declared here so that we don't have
	;;					register overlap when outResult is
	;;					inputValue
	.local A C reducingValue outputMask result

	;; check boundary conditions
	.if (inputA == 0)
		alu[result, --, B, 0]
		br[endC#]
	.endif

	.if (inputB == 0)
		alu[result, --, B, inputValue]
		br[endC#]
	.endif

	;; initialize registers
	alu [A, --, B, inputA, <<1]

	alu [C, inputA, +, inputB]

	;; we will start with result at zero and 
	;;  add to it as need be on each iteration
	alu [result, --, B, 0]

	;; the fraction will always be between 0 and
	;;  1 and the boundary conditions above force
	;;  this range to be exclusive.  So, start with
	;;  the reducingValue at 1/2 of the inputValue
	;;  because this will be the first round of the
	;;  divide cycle below
	alu_shf[reducingValue, --, B, inputValue, >>1]

	;; loop variable
	alu[outputMask, --, B, 1]

	;; 16 allows for four interations in the loop
	.while (outputMask < 16)
		.if (A >= C)
			alu[result, result, +, reducingValue]

			alu[A, A, -, C]
		.endif
		
		alu_shf[A, --, B, A, <<1]
		
		alu_shf[outputMask, --, B, outputMask, <<1]
		alu_shf[reducingValue, --, B, reducingValue, >>1]
	.endw

endC#:

	alu[outResult, --, B, result]

	.endlocal // A C ....

#endm  //AoverAplusB

// calculate a - b
#macro subtract64bits (result_hi, result_lo, a_hi, a_lo, b_hi, b_lo)

	alu[result_lo, --, ~B, b_lo]
	alu[result_hi, --, ~B, b_hi]

	;; load carry
	.local t
	immed32 (t, 0xffffffff)
	alu[--, t, +, 1]
	;; carry is now 1
	.endlocal //t

	alu[result_lo, a_lo, +carry, result_lo]
	alu[result_hi, a_hi, +carry, result_hi]

#endm

/// for testing purposes only
#macro testMath ()

	.local varA varB res loops addition

	alu [loops, --, B, 0]

	immed32(varA, 100000)
	immed32(varB, 0)
	immed32 (addition, 50000)

	; while loop
	.while (loops < 10)
		; call to function
		AoverAplusB (res, varA, varA, varB)

		alu[loops,loops,+,1]
		alu[varB, varB, +, addition]
		nop
		nop
		nop
	.endw
	
	.endlocal

#endm


#endif // MATH_FUNCTIONS_UC