//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// FastIngressImportVars_h
//
// Description:
//    This file contains a list of the imported linker variables 
//    necessary for the FastIngress source building block.  There
//    are two lists in the file that need to be kept in sync.
//    The first list is for the microcode and contains the actual
//    .import_var statements.  The second list is the strings
//    used by the core/linker to patch these symbols.  Don't change
//    one without the other.

#ifndef _FASTINGRESSIMPORTVARS_H_
#define _FASTINGRESSIMPORTVARS_H_

// First, the core symbols
#ifndef MICROCODE

#define FASTINGRESS_CONTROL_BLOCK_STR         "_FAST_INGRESS_CONTROL_BLOCK"
#define FASTINGRESS_MAC_FILTER_TABLE_STR      "_FAST_INGRESS_MAC_FILTER_TABLE"
#define FASTINGRESS_ME_NUMBER_STR             "ME_NUMBER"
#define FASTINGRESS_PORT_NUM_STR              "_FAST_INGRESS_PORT"
#define FASTINGRESS_FIRST_THREAD_STR          "_FAST_INGRESS_FIRST_THREAD"
#define FASTINGRESS_CTX0_SLOT_NUM_STR         "_FAST_INGRESS_CTX0_SLOT_NUM"
#define FASTINGRESS_CTX1_SLOT_NUM_STR         "_FAST_INGRESS_CTX1_SLOT_NUM"
#define FASTINGRESS_CTX2_SLOT_NUM_STR         "_FAST_INGRESS_CTX2_SLOT_NUM"
#define FASTINGRESS_CTX3_SLOT_NUM_STR         "_FAST_INGRESS_CTX3_SLOT_NUM"
#define FASTINGRESS_NUM_SLOTS_STR             "_FAST_INGRESS_NUM_SLOTS"
#define FASTINGRESS_CTX0_NEXT_THREAD_STR      "_FAST_INGRESS_CTX0_NEXT_THREAD"
#define FASTINGRESS_CTX1_NEXT_THREAD_STR      "_FAST_INGRESS_CTX1_NEXT_THREAD"
#define FASTINGRESS_CTX2_NEXT_THREAD_STR      "_FAST_INGRESS_CTX2_NEXT_THREAD"
#define FASTINGRESS_CTX3_NEXT_THREAD_STR      "_FAST_INGRESS_CTX3_NEXT_THREAD"
#define FASTINGRESS_CTX0_RFIFO_SLOT_STR       "_FAST_INGRESS_CTX0_RFIFO_SLOT"
#define FASTINGRESS_CTX1_RFIFO_SLOT_STR       "_FAST_INGRESS_CTX1_RFIFO_SLOT"
#define FASTINGRESS_CTX2_RFIFO_SLOT_STR       "_FAST_INGRESS_CTX2_RFIFO_SLOT"
#define FASTINGRESS_CTX3_RFIFO_SLOT_STR       "_FAST_INGRESS_CTX3_RFIFO_SLOT"
#define FASTINGRESS_NUM_IMPORTVARS_PER_ME     18

#else

// Now the microcode, these are wrapped in yet another ifdef
// so as to allow the assembler to override them (handy for testing 
// on the simulator)
#ifndef USING_WORKBENCH
.import_var _FAST_INGRESS_CONTROL_BLOCK
.import_var _FAST_INGRESS_MAC_FILTER_TABLE
.import_var ME_NUMBER
.import_var _FAST_INGRESS_PORT
.import_var _FAST_INGRESS_FIRST_THREAD
.import_var _FAST_INGRESS_CTX0_SLOT_NUM
.import_var _FAST_INGRESS_CTX1_SLOT_NUM
.import_var _FAST_INGRESS_CTX2_SLOT_NUM
.import_var _FAST_INGRESS_CTX3_SLOT_NUM
.import_var _FAST_INGRESS_NUM_SLOTS
.import_var _FAST_INGRESS_CTX0_NEXT_THREAD
.import_var _FAST_INGRESS_CTX1_NEXT_THREAD
.import_var _FAST_INGRESS_CTX2_NEXT_THREAD
.import_var _FAST_INGRESS_CTX3_NEXT_THREAD
.import_var _FAST_INGRESS_CTX0_RFIFO_SLOT
.import_var _FAST_INGRESS_CTX1_RFIFO_SLOT
.import_var _FAST_INGRESS_CTX2_RFIFO_SLOT
.import_var _FAST_INGRESS_CTX3_RFIFO_SLOT
#endif

#endif

#endif //_FASTINGRESSIMPORTVARS_H_
