//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// DispatchLoopImportVars.h
//
// Description:
//    This file contains a list of the imported linker variables 
//    necessary for the DispatchLoop. There
//    are two lists in the file that need to be kept in sync.
//    The first list is for the microcode and contains the actual
//    .import_var statements.  The second list is the strings
//    used by the core/linker to patch these symbols.  Don't change
//    one without the other.

#ifndef _DISPATCHLOOPIMPORTVARS_H_
#define _DISPATCHLOOPIMPORTVARS_H_

// First the core symbols
#ifndef MICROCODE

#define SA_CONSUME_THREAD_STR		"SA_CONSUME_THREAD"
#define L2_TAG_STR					"L2_TAG"
#define IPV4_TAG_STR				"IPV4_TAG"
#define INAT_TAG_STR				"INAT_TAG"
#define ONAT_TAG_STR				"ONAT_TAG"
#define EGRESS_TAG_STR				"EGRESS_TAG"
#define IP5TUPLE_TAG_STR			"IP5TUPLE_TAG"
#define MPLSMARKER_TAG_STR			"MPLSMARKER_TAG"
#define MPLSSWITCH_TAG_STR			"MPLSSWITCH_TAG"
#define DSCP_TAG_STR				"DSCP_TAG"
#define TBMETER_TAG_STR				"TBMETER_TAG"
#define WRED_TAG_STR				"WRED_TAG"
#define RING_META_BASE_STR			"RING_META_BASE"
#define RING_DATA_BASE_STR			"RING_DATA_BASE"
#define RING_TO_SA_STR				"RING_TO_SA"
#define RING_FROM_SA_STR			"RING_FROM_SA"
#define SCRATCH_QUEUE_BASE_STR		"SCRATCH_QUEUE_BASE"
#define RR_START_PORT				"RR_START_PORT"
#define RR_END_PORT					"RR_END_PORT"
#define RR_PORT_INCR				"RR_PORT_INCR"
#define FAST_PORT1					"FAST_PORT1"
#define FAST_PORT2					"FAST_PORT2"

#else

#ifndef USING_WORKBENCH

.import_var	SA_CONSUME_THREAD
.import_var	L2_TAG
.import_var IPV4_TAG
.import_var INAT_TAG
.import_var ONAT_TAG
.import_var EGRESS_TAG
.import_var IP5TUPLE_TAG
.import_var MPLSMARKER_TAG
.import_var MPLSSWITCH_TAG
.import_var DSCP_TAG
.import_var TBMETER_TAG
.import_var WRED_TAG
.import_var RING_META_BASE
.import_var RING_DATA_BASE
.import_var RING_TO_SA
.import_var RING_FROM_SA
.import_var SCRATCH_QUEUE_BASE
.import_var RR_START_PORT
.import_var RR_END_PORT
.import_var RR_PORT_INCR
.import_var IX_SRAM_STACK_SENTINAL
.import_var RM_SHARE_OFFSET
.import_var RM_BUFFER_OFFSET
.import_var FAST_PORT1
.import_var FAST_PORT2

#else

//#define SA_CONSUME_THREAD   8

#define L2_TAG				2

#ifndef IPV4_TAG
#define IPV4_TAG			2
#endif

#define INAT_TAG			3
#define ONAT_TAG			4
//#define EGRESS_TAG			1
#define IP5TUPLE_TAG	    6
#define MPLSMARKER_TAG		7
#define MPLSSWITCH_TAG		8
#define DSCP_TAG			9
#define TBMETER_TAG			10
#define WRED_TAG			11
//#define RING_META_BASE		0x0
//#define RING_DATA_BASE		0x0
//#define RING_TO_SA			31
//#define RING_FROM_SA		30
//#define SCRATCH_QUEUE_BASE	32
//#define IX_SRAM_STACK_SENTINAL 		1048575
#define RM_SHARE_OFFSET				0x0
//#define RM_BUFFER_OFFSET			0x0
//#define FAST_PORT1			16
//#define FAST_PORT2			17

#endif  // USING_WORKBENCH

#endif  // MICROCODE

#endif  // _DISPATCHLOOPIMPORTVARS_H_
