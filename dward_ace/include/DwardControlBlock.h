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

#ifndef _COUNT_CONTROLBLOCK_H_
#define _COUNT_CONTROLBLOCK_H_

#ifndef MICROCODE
#include <stdint.h>
#endif

//////////////////////////////////////////////////////////////////////////////
// Constants
#define COUNT_MAX_NUM_INTERFACES                         16
#define COUNT_UCODESTATS_SIZE_SHIFT	0

// Greg's additions
// We need to keep track of the flow table.  We will let the
//  strong arm allocate this for the microengines

// The size of the table in buckets.  This is not in bytes.  For reference, 
//  each bucket is 8 bytes.  
#define FLOW_TABLE_NUMBER_OF_BUCKETS 1024

// The size of each bucket in bytes
//  We will hardcode this for now.  Later, we might create the actual
//  structure so that the strongARM can access it and then we can
//  take the sizeof this structure
#define FLOW_TABLE_SIZE_OF_BUCKET 8


//////////////////////////////////////////////////////////////////////////////

#ifndef MICROCODE

typedef struct _stats {
    uint32_t        count;
} stats_t;

stats_t *stats;

// The memory area for the flow table.  At some point we want to 
//  shift this to a struct def
char * flowTableMemoryArea;

#endif

#endif // _COUNT_CONTROLBLOCK_H_
