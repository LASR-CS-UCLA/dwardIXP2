//////////////////////////////////////////////////////////////////////////////
//          INTEL CORPORATION PROPRIETARY INFORMATION   
//  This software is supplied under the terms of a license agreement or 
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 2000 Intel Corporation. All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// CountControlBlock.h
//
// Description:
//      This file contains the Counter control block data
//      structures

#ifndef _DWARD_CONTROLBLOCK_H_
#define _DWARD_CONTROLBLOCK_H_

#ifndef MICROCODE
#include <stdint.h>
#endif

//////////////////////////////////////////////////////////////////////////////
// Constants
#define COUNT_MAX_NUM_INTERFACES                         8
#define COUNT_UCODESTATS_SIZE_SHIFT	0

//////////////////////////////////////////////////////////////////////////////

#ifndef MICROCODE

typedef struct _stats {
    uint32_t        count;
} stats_t;

stats_t *stats;

#endif

#endif // _DWARD_CONTROLBLOCK_H_
