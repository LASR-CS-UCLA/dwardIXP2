//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// SlowIngressImportVars_h
//
// Description:
//    This file contains a list of the imported linker variables 
//    necessary for the SlowIngress source building block.  There
//    are two lists in the file that need to be kept in sync.
//    The first list is for the microcode and contains the actual
//    .import_var statements.  The second list is the strings
//    used by the core/linker to patch these symbols.  Don't change
//    one without the other.

#ifndef _SLOWINGRESSIMPORTVARS_H_
#define _SLOWINGRESSIMPORTVARS_H_

// First, the core symbols
#ifndef MICROCODE

#define SLOWINGRESS_CONTROL_BLOCK_STR           "_SLOW_INGRESS_CONTROL_BLOCK"
#define SLOWINGRESS_MAC_FILTER_TABLE_STR        "_SLOW_INGRESS_MAC_FILTER_TABLE"
#define SLOWINGRESS_ME_NUMBER_STR               "ME_NUMBER"
#define SLOWINGRESS_CTX0_RFIFO_SLOT_STR         "_SLOW_INGRESS_CTX0_RFIFO_SLOT"
#define SLOWINGRESS_CTX1_RFIFO_SLOT_STR         "_SLOW_INGRESS_CTX1_RFIFO_SLOT"
#define SLOWINGRESS_CTX2_RFIFO_SLOT_STR         "_SLOW_INGRESS_CTX2_RFIFO_SLOT"
#define SLOWINGRESS_CTX3_RFIFO_SLOT_STR         "_SLOW_INGRESS_CTX3_RFIFO_SLOT"
#define SLOWINGRESS_CTX0_PORT_NUM_STR           "_SLOW_INGRESS_CTX0_PORT_NUM"
#define SLOWINGRESS_CTX1_PORT_NUM_STR           "_SLOW_INGRESS_CTX1_PORT_NUM"
#define SLOWINGRESS_CTX2_PORT_NUM_STR           "_SLOW_INGRESS_CTX2_PORT_NUM"
#define SLOWINGRESS_CTX3_PORT_NUM_STR           "_SLOW_INGRESS_CTX3_PORT_NUM"
#define SLOWINGRESS_NUM_IMPORTVARS_PER_ME       11

#else

// Now the microcode, these are wrapped in yet another ifdef
// so as to allow the assembler to override them (handy for testing 
// on the simulator)
#ifndef USING_WORKBENCH
.import_var _SLOW_INGRESS_CONTROL_BLOCK
.import_var _SLOW_INGRESS_MAC_FILTER_TABLE
.import_var ME_NUMBER
.import_var _SLOW_INGRESS_CTX0_RFIFO_SLOT
.import_var _SLOW_INGRESS_CTX1_RFIFO_SLOT
.import_var _SLOW_INGRESS_CTX2_RFIFO_SLOT
.import_var _SLOW_INGRESS_CTX3_RFIFO_SLOT
.import_var _SLOW_INGRESS_CTX0_PORT_NUM
.import_var _SLOW_INGRESS_CTX1_PORT_NUM
.import_var _SLOW_INGRESS_CTX2_PORT_NUM
.import_var _SLOW_INGRESS_CTX3_PORT_NUM
#endif

#endif

#endif //_SLOWINGRESSIMPORTVARS_H_
