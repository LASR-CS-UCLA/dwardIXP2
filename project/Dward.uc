/////////////////////////////////////////////////////////////////////////////
//          INTEL CORPORATION PROPRIETARY INFORMATION   
//  This software is supplied under the terms of a license agreement or 
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 2000 Intel Corporation. All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// Count - The initialization and transform block for the 
//				    Count microblock
//
// Description:
//    This file contains the Count_Init and Counting
//	  macros that collectively implement the Counting
//    microblock
//
// Contents:
//    Count_Init		- One-time initialization for the
//								  Counter.  Must be called once,
//								  and only once, before any calls
//								  to Counting are made.
//    Counting			- The actual counting operation.
//								  
//

#ifndef _COUNT_
#define _COUNT_
#include "stdmac.uc"
#include "field.uc"
#include "xbuf.uc"
#include "endian.uc"
#include "ip.uc"

#include "Buf_h.uc"
#include "DwardControlBlock.h"
#include "DwardImportVars.h"
#include "Dward-internal_h.uc"
#include "Debug_h.uc"

//////////////////////////////////////////////////////////////////////////////
// IMPORTED VARIABLES (static control block)
//////////////////////////////////////////////////////////////////////////////
#include "DwardImportVars.h"

#macro Counter_Init()
	// use this so that the var importer has something to do for
	//  the symbol.  just for testing


#endm

	.local test_reg
	immed32[test_reg, _FLOW_TABLE_STARTING_LOCATION]
	immed32[test_reg, 1]
	.endlocal

#macro Counter()
.local input_port exception_code stats_addr
	DL_GetInputPort[input_port]
	immed[dl_next_block, 1]
	DL_SetQueueNum[input_port]
	immed32[stats_addr, _COUNT_STATS_BLOCK]
	Count_IncrementPacketCounter[stats_addr]
.endlocal
#endm

#endif