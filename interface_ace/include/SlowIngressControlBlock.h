//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// SlowIngressControlBlock.h
//
// Description:
//    This file contains the SlowIngress control block.  This is
//    represented as a C struct for the core code and offsets for
//    the microcode.  Don't change one without the other!
//
//    Since this file will be included by microcode, don't add in anything
//    other than comments and #defines outside of a #ifndef MICROCODE
//    #endif block
//

#ifndef _SLOWINGRESSCONTROLBLOCK_H_
#define _SLOWINGRESSCONTROLBLOCK_H_

#ifndef MICROCODE
#include <stdint.h>
#include "mem_types.h"
#endif
#include "Common.h"
#include "IngressControlBlockCommon.h"

//////////////////////////////////////////////////////////////////////////////
// Constants 
#define SLOWINGRESS_CNTLBLK_FLAGS_DEFAULT        INGRESS_CNTLBLK_FLAGS_DEFAULT 
#define SLOWINGRESS_CNTLBLK_STATE_DEFAULT        INGRESS_VALID_EMPTY_STATE
#define SLOWINGRESS_INVALID_RFIFO                INGRESS_INVALID_RFIFO

// Some sizing constants
#define SLOWINGRESS_MIN_PORT                     INGRESS_MIN_PORT 
                                                 // The max port is limited
                                                 // because we use a 32-bit
                                                 // bitmask to represent
                                                 // the value
#define SLOWINGRESS_MAX_PORT                     32 
#define SLOWINGRESS_MIN_PAD                      INGRESS_MIN_PAD 
#define SLOWINGRESS_MAX_PAD                      INGRESS_MAX_PAD 
#define SLOWINGRESS_MAX_NUM_PORTS                4 

#ifndef MICROCODE
// The actual control block
typedef struct _slow_ingress_control_block {
    uint32_t                    reserved;
    uint32_t                    flags[SLOWINGRESS_MAX_NUM_PORTS];
} slow_ingress_control_block_t;
#else
#define SLOWINGRESS_CNTLBLK_RESERVED_WOFFSET            0
#define SLOWINGRESS_CNTLBLK_FLAGS_WOFFSET               1
#endif

#endif //_SLOWINGRESSCONTROLBLOCK_H_
