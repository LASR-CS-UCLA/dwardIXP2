//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// FastIngressControlBlock.h
//
// Description:
//    This file contains the FastIngress control block.  This is
//    represented as a C struct for the core code and offsets for
//    the microcode.  Don't change one without the other!
//
//    Since this file will be included by microcode, don't add in anything
//    other than comments and #defines outside of a #ifndef MICROCODE
//    #endif block
//

#ifndef _FASTINGRESSCONTROLBLOCK_H_
#define _FASTINGRESSCONTROLBLOCK_H_

#ifndef MICROCODE
#include <stdint.h>
#include "mem_types.h"
#endif
#include "Common.h"
#include "IngressControlBlockCommon.h"

//////////////////////////////////////////////////////////////////////////////
// Constants
#define FASTINGRESS_CNTLBLK_FLAGS_DEFAULT      INGRESS_CNTLBLK_FLAGS_DEFAULT
#define FASTINGRESS_INVALID_EMPTY_STATE        INGRESS_INVALID_EMPTY_STATE
#define FASTINGRESS_INVALID_RFIFO              INGRESS_INVALID_RFIFO 
#define FASTINGRESS_INVALID_THREADID           INVALID_THREADID 
#define FASTINGRESS_INVALID_PORTID             (FASTINGRESS_MAX_NUM_PORTS + 1)

// Some sizing constants
#define FASTINGRESS_MIN_PORT                   INGRESS_MIN_PORT
#define FASTINGRESS_MAX_PORT                   31 
#define FASTINGRESS_MIN_PAD                    INGRESS_MIN_PAD
#define FASTINGRESS_MAX_PAD                    INGRESS_MAX_PAD
#define FASTINGRESS_MAX_NUM_PORTS              1
#define FASTINGRESS_MIN_SEQ_NUM                1
#define FASTINGRESS_MAX_SEQ_NUM                2

#define FASTINGRESS_MAX_NUM_THREADS            8
#ifndef MICROCODE
// The actual control block
typedef struct _fast_ingress_control_block {
    uint32_t                    reserved;
    uint32_t                    flags;
    ingress_rcv_state_t         state_store[FASTINGRESS_MAX_NUM_THREADS];
    uint32_t                    sop_eop_state_store[16];
} fast_ingress_control_block_t;
#else
#define FASTINGRESS_CNTLBLK_RESERVED_WOFFSET                0
#define FASTINGRESS_CNTLBLK_FLAGS_WOFFSET                   1
#define FASTINGRESS_CNTLBLK_STATESTORE_WOFFSET              2
// Ideally we would define the SOPEOP state in terms of its offset from the
// start of the control block, but we are out of registers in the microcode
// and thus defining it relative to the state_store fixes this problem
#define FASTINGRESS_CNTLBLK_SOPEOP_STATESTORE_WOFFSET       (INGRESS_RCV_STATE_WSIZE * FASTINGRESS_MAX_NUM_THREADS) 
#define FASTINGRESS_CNTLBLK_SOPEOP_STATE_SIZE_WSHIFT        0
#endif

#endif // _FASTINGRESSCONTROLBLOCK_H_
