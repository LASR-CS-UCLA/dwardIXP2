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

/***************************************************************************/
/*                                                                         */
/*                         Flow Hash Table Stuff                           */
/*                                                                         */
/***************************************************************************/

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
//    good way to think of it.  It is actually a relative offset.

// The initial starting state is that the address and the second
//  double word are zero.  If you change BUCKET_STATUS_EMPTY 
//  reevaluate this assumption!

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

// The hash algorithm uses double hashing to find entries.  In this
//  version after a certain number of trials we declare the data
//  not found.  This constant specifies the number of trials
#define MAX_HASH_THRESHOLD 6

#ifndef MICROCODE

typedef struct _flow_table_memory_area
{
  uint32_t address;
  uint32_t info;
} flowTableMemoryArea_t __attribute__((packed));

// The memory area for the flow table. 
flowTableMemoryArea_t * flowTableMemoryArea;

#endif

/***************************************************************************/
/*                                                                         */
/*                         Flow Table Entries                              */
/*                                                                         */
/***************************************************************************/

// the hash table points to an entry for a bucket.  These constants are
//  for these entries

// the size of a bucket.  We probably want to use a struct and then
//  take the sizeof this, but it has better not changes between core
//  and ixp :)
// this is the size in bytes
// this should be a power of 2
#define FLOW_ENTRY_SIZE 128

// how many bits it takes to represent the FLOW_ENTRY_SIZE
#define FLOW_ENTRY_SIZE_NUMBER_OF_BITS 7

// Each entry will either be either in use or free.  Any block on the
//  free list will be free, and any block not on the free list is in 
//  use.  Blocks in use have information as defined in the structure
//  below.  For the free list, the recieved_from field will function
//  as the next pointer.

// This structure must be the size of the the flow entries.  If this
//  changes the #define up above must change as well.

#ifndef MICROCODE

typedef struct _flow_table_entries
{
  uint32_t recieved_from;
  uint32_t doubleWord1;
  uint32_t doubleWord2;
  uint32_t doubleWord3;
  uint32_t doubleWord4;
  uint32_t doubleWord5;
  uint32_t doubleWord6;
  uint32_t doubleWord7;
  uint32_t doubleWord8;
  uint32_t doubleWord9;
  uint32_t doubleWord10;
  uint32_t doubleWord11;
  uint32_t doubleWord12;
  uint32_t doubleWord13;
  uint32_t doubleWord14;
  uint32_t doubleWord15;
  uint32_t doubleWord16;
  uint32_t doubleWord17;
  uint32_t doubleWord18;
  uint32_t doubleWord19;
  uint32_t doubleWord20;
  uint32_t doubleWord21;
  uint32_t doubleWord22;
  uint32_t doubleWord23;
  uint32_t doubleWord24;
  uint32_t doubleWord25;
  uint32_t doubleWord26;
  uint32_t doubleWord27;
  uint32_t doubleWord28;
  uint32_t doubleWord29;
  uint32_t doubleWord30;
  uint32_t doubleWord31;
} flowTableEntries_t __attribute__((packed));

// a pointer to the entries in memory
flowTableEntries_t * flowTableEntries;

#endif


// Ideally, the amount of allocated memory would be the same as that  
//  for the flow hash table listed above.  It might be beneficial to
//  allow different sizes, however.  Hash table performance will drop
//  as the number of free entries decreases, so we might want a larger
//  hash table to reduce collisions even though we won't store this
//  many entries.  So, we will define the amount of memory allocated
//  for the entries separately from the size of the hash table.
#define FLOW_ENTRIES_NUMBER_OF_ENTRIES 1024

// The microcode needs a pointer to the head of the free list.  This
//  pointer is an offset in the array of entries.  To find the memory
//  location, it must be multiplied by the size and then added to the
//  base address.
// The strongARM needs to access this as well to allocate the memory
//  and for other cleanup duties.

// These pointers are defined in the general infomation structure in
//  scratch memory.  This allows use to reduce the number of things 
//  that we have to patch back and forth.

// We need a special end for the flow entries free list.  Standard 
//  Null (0) won't work because these are offsets and 0 is valid.  So,
//  we will use something huge that can never be accessed
#define FLOW_ENTRIES_LIST_END 0xffffffff

/***************************************************************************/
/*                                                                         */
/*                       General Scratch Storage Area                      */
/*                                                                         */
/***************************************************************************/

#ifndef MICROCODE

// for the strongARM.  micro code knows nothing about structs

// we are going to take another approach to this.  Instead of patching
//  every single variable we are going to set up a shared memory area
//  between the strongARM and microengine.  In here we can put all of 
//  our variables.  We then only have to patch this memory location
//  once and we can easily add variables to the structure.  Removing is
//  a little more difficult because we have to change offsets on the 
//  microengines as well.  I would suggest either using easily changed
//  defines for offsets or just not removing unused things.
typedef struct _scratch_memory_patched_vars
{
  uint32_t flowEntriesFreeListHead;
  uint32_t flowEntriesNumberOfEntriesUsed;
} scratchStorageArea_t;

scratchStorageArea_t * scratchStorageArea;

#endif



// use the patched variable _FLOW_TABLE_MEMORY_INFO_LOCATION (see 
//  import vars file for more info) to access this location from
//  the uEngines


// we use the number of entries, etc., listed above


// Functions might return errors.  The are
#define ERROR_OK 0
#define ERROR_NOT_FOUND 1
#define ERROR_FULL 2

//////////////////////////////////////////////////////////////////////////////

#ifndef MICROCODE

typedef struct _stats {
    uint32_t        count;
} stats_t;

stats_t *stats;


#endif

#endif // _COUNT_CONTROLBLOCK_H_
