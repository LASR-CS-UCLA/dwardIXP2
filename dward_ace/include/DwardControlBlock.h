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

///////////  flow hash table stuff

// We need to keep track of both the hash table that points to the flow
//  table entries.  
//  We will let the strong arm allocate this for the microengines

// Each bucket in this table will look as follows
//
//            31                                  0
//             +--+--------------+----------------+
//             |              address             |
//             +--+--------------+----------------+
//             |st|                 |    SDRAM ptr|
//             +--+-------------------------------+
//
//   address: the address that this buckets corresponds to
//   st: a two bit field representing the status of this bucket.
//   SDRAM ptr: a 14 bit field representing the offset in 
//    the SDRAM array where the information for this entry is
//    found.  Even though this isn't a pointer per se it is a
//    good way to think of it.  I is actually a relative offset.

// The size of the table in buckets.  This is not in bytes.  For reference, 
//  each bucket is 8 bytes.  
#define FLOW_TABLE_NUMBER_OF_BUCKETS 1024

// The size of each bucket in bytes
//  We will hardcode this for now.  Later, we might create the actual
//  structure so that the strongARM can access it and then we can
//  take the sizeof this structure
#define FLOW_TABLE_SIZE_OF_BUCKET 8

// the length of each SDRAM ptr in bits.  Use this to pull the
//  correct bits out of the field
#define FLOW_TABLE_PTR_LENGTH 14

// a mask specifying the correct bits for the flow table ptr.  This should
//  correspond to the FLOW_TABLE_PTR_LENGTH above
#define FLOW_TABLE_PTR_MASK 0x3fff

// The status bits occupy the 2 high order bits of the second 
// longword.  This mask pulls them out
#define BUCKET_STATUS_BITS 0xc0000000

// The bucket can either be
#define BUCKET_STATUS_VALID   0x80000000
#define BUCKET_STATUS_EMPTY	  0x00000000
#define BUCKET_STATUS_DELETED 0xc0000000

// Functions might return errors.  The are
#define ERROR_OK 0
#define ERROR_NOT_FOUND 1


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
