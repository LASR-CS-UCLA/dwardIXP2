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


//#define NO_DWARD
#undef NO_DWARD

//////////////////////////////////////////////////////////////////////////////
// Constants
#define COUNT_MAX_NUM_INTERFACES                         16
#define COUNT_UCODESTATS_SIZE_SHIFT	0

/***************************************************************************/
/*                                                                         */
/*                        Rate Limiting Constants                          */
/*                                                                         */
/***************************************************************************/

// How often the rate the limit values are reset.  This is defined in clock
//  cycles, with 166 MHZ being the standard
// this is only a 32 bit field, so 24 seconds is the largest that we can
//  currently store
// 1 second = 166 M cycles
// 20 second = 3320 M 
//#define RATE_LIMIT_RESOLUTION 3320000000
// FIX ME:  If we change this I think that we also need to change
//  the rate limit code.  It currently calculates all limits assuming
//  a 1 second interval.  We would need to scale this if we change
//  this constant.
#define RATE_LIMIT_RESOLUTION 233000000

// use this for now until we start doing flow classification
//  the flow should start out with this not mattering but with
//  our current testing method it will
// FIX ME
#define DEBUG_STARTING_RATE_LIMIT 8000000

// in the suspicious phase the rate limit is slowly increased.  This
//  constant defines how much it increases each second.  units are Bps
#define RATELIMIT_INCREASE_RATE 2000

// We keep a behaving flow in the suspicious phase for a given period
//  of time before for observation.  specify that time below.  the
//  units are in units of 287.5 ms. (yeah, I know, deal with it :) )
// 69 = 20 sec
#define SUSPICIOUS_OBSERVATION_INT 69

// We move from suspicious and fast increasing back into normal
//  when the rate limit has increased to a certain point.  This point
//  is defined below in Bps
#define BACK_TO_NORMAL_THRESHOLD 1000000 

// If we allow the rate limit to drop to zero then we will never
//  get into the recovery phase.  We define a lowest possible
//  rate limit to at least let some packets through.  Units
//  are Bps
#define LOWEST_POSSIBLE_RATE_LIMIT 2000

// When a connection entry is hopelessly out of date 
// (6, 2190196224) = 120 s
#define CONN_INACTIVITY_RESET_TIME_HI 6
#define CONN_INACTIVITY_RESET_TIME_LO 2190196224

// For UDP flow classification
//  The maximum number of udp connections allowed for a given
//  flow.
#define MAX_NUM_UDP_CONNS 100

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
// NOTE:
// if you change this, you must make sure that the patched variables are
//  the same....
#define FLOW_TABLE_NUMBER_OF_BUCKETS 1024


// The size of each bucket in bytes
//  We will hardcode this for now.  Later, we might create the actual
//  structure so that the strongARM can access it and then we can
//  take the sizeof this structure
#define FLOW_TABLE_SIZE_OF_BUCKET 8

// the length of each SDRAM ptr in bits.  Use this to pull the
//  correct bits out of the field
//#define FLOW_TABLE_PTR_LENGTH 14
#define FLOW_TABLE_PTR_LENGTH 10

// a mask specifying the correct bits for the flow table ptr.  This should
//  correspond to the FLOW_TABLE_PTR_LENGTH above
//#define FLOW_TABLE_PTR_MASK 0x3fff
#define FLOW_TABLE_PTR_MASK 0x3ff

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

// Since we keep stats relative the core, these values are all
//  relative to the core

#ifndef MICROCODE

typedef struct _flow_table_entries
{
  /* Number of packets received from this address */
  uint32_t received_from;            
  /* Number of packets sent to this address */
  uint32_t sent_to;                  

  /* Number of bytes received from this address */
  uint32_t received_bytes;           
  /* Number of bytes sent to this address */
  uint32_t sent_bytes;               

  /* byte info is currently not used!!!!!!!!!!! */

  /* Per protocol statistcs */
  uint32_t TCP_received_from;	/* offset 2 */
  uint32_t TCP_sent_to;
  uint32_t TCP_conns;
  uint32_t doubleWord7;

  uint32_t UDP_received_from;	/* offset 4 */
  uint32_t UDP_sent_to;
  uint32_t UDP_conns;
  uint32_t doubleWord11;

  uint32_t ICMP_received_from;	/* offset 6 */
  uint32_t ICMP_sent_to;
  uint32_t ICMP_conns;
  uint32_t doubleWord15;

  uint32_t OTHER_received_from;	/* offset 8 */
  uint32_t OTHER_sent_to;
  uint32_t OTHER_conns; 
  uint32_t doubleWord19;

  uint32_t doubleWord20;	/* offset 10 */
  uint32_t doubleWord21;
  uint32_t doubleWord22;
  uint32_t doubleWord23;

  /*
   * these will be for rate limiting
   */
  uint32_t timeToBeat_lo;	/* offset 12 */
  uint32_t timeToBeat_hi;
  uint32_t rateLimit;
  uint32_t flowClassification;   // hi two bits for status,
                                 //  rest for timer

  uint32_t doubleWord28;	/* offset 14 */
  uint32_t doubleWord29;
  uint32_t doubleWord30;
  uint32_t flowAddress;		/* if 0, then empty */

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

// the flowClassification field of the entry is divided into two 
//  parts.  The first two bits consist of the current state of the
//  flow.  The other bits represent a timer for how long this flow
//  has been good.  This timer is only used for certain states.
// The defines below represent the states of the flow
#define FLOW_NORMAL          0x00000000
#define FLOW_ATTACK          0x40000000
#define FLOW_SUSPICIOUS_SLOW 0x80000000
#define FLOW_SUSPICIOUS_FAST 0xc0000000

/***************************************************************************/
/*                                                                         */
/*                          Connection Hash Table                          */
/*                                                                         */
/***************************************************************************/

// size of an entry in the connection hash table in bytes
#define CONN_ENTRY_SIZE 32

// number of entries in the connection hash table.  Must be a power of
//  two
// if change these by not using the preprocessor option, change the 
// cleaning constants as well.
// NOTE: if you change these, you normally don't have to change the
//  patched variables.  these are at the end of the memory area.  If you 
//  get really weird values (or a new version of the memory allocation
//  stuff) you might have to change these.

#define CONN_TABLE_512K
//#define CONN_TABLE_256K
//#define CONN_TABLE_128K
//#define CONN_TABLE_64K
//#define CONN_TABLE_32K
//#define CONN_TABLE_16K
//#define CONN_TABLE_8K
//#define CONN_TABLE_DISABLED

#ifdef CONN_TABLE_512K
#define CONN_TABLE_SIZE 524288
#define CONN_TABLE_SIZE_MASK 0x7ffff
#endif

#ifdef CONN_TABLE_256K
#define CONN_TABLE_SIZE 262144
#define CONN_TABLE_SIZE_MASK 0x3ffff
#endif

#ifdef CONN_TABLE_128K
#define CONN_TABLE_SIZE 131072
#define CONN_TABLE_SIZE_MASK 0x1ffff
#endif

#ifdef CONN_TABLE_64K
#define CONN_TABLE_SIZE 65536
#define CONN_TABLE_SIZE_MASK 0xffff
#endif

#ifdef CONN_TABLE_32K
#define CONN_TABLE_SIZE 32768
#define CONN_TABLE_SIZE_MASK 0x7fff
#endif

#ifdef CONN_TABLE_16K
#define CONN_TABLE_SIZE 16384
#define CONN_TABLE_SIZE_MASK 0x3fff
#endif

#ifdef CONN_TABLE_8K
#define CONN_TABLE_SIZE 8192
#define CONN_TABLE_SIZE_MASK 0x1fff
#endif

// be safe, because this is needed for some 
//  of the code.  We use ifdefs to comment out
//  the code that we don't need.
#ifdef CONN_TABLE_DISABLED
#define CONN_TABLE_SIZE 8192
#define CONN_TABLE_SIZE_MASK 0x1fff
#endif

#ifndef CONN_TABLE_SIZE
#error "ERROR: Conn table size not specified"
#endif

// how many collisions are allowed before we bail and return
//  an error
#define MAX_CONN_HASH_THRESHOLD 50

#ifndef MICROCODE

// Each entry is laid out at follows.  If peerIP is zero, this entry is
//  empty.  If not, it is filled as follows:
typedef struct _connectionEntry_t
{
  /* used buckets - current state of the flow (good, bad, transient)
     empty buckets - whether the entry is empty or deleted - 4 bytes */
  uint32_t state;		/* offset 0 */

  /* uniquely identifies the flow - 12 bytes */
  uint32_t peerIP;		
  uint32_t localIP;		/* offset 1 */
  uint16_t peerPort;		
  uint16_t localPort;

  /* number of packets sent and received - 8 bytes */
  uint32_t packetsSent;		/* offset 2 */
  uint32_t packetsRecv;
  
  /* time when last updated - 8 bytes */
  uint32_t timeStamp_hi;	/* offset 3 */
  uint32_t timeStamp_lo;

} connectionEntry_t __attribute__((packed));

// a pointer to the connections in memory
connectionEntry_t * connectionEntries;

#endif

// the state part of the state field in the conn entries 
//  can have the following values
#define CONN_ENTRY_MASK 0xf
#define CONN_ENTRY_EMPTY 0x0
#define CONN_ENTRY_DELETED 0x1
#define CONN_ENTRY_GOOD 0x2
#define CONN_ENTRY_BAD 0x3
#define CONN_ENTRY_UNKNOWN 0x4

// the ip type part of the state field in the conn entries
//  can have the following values
#define CONN_TYPE_MASK 0xf0000
#define CONN_TYPE_TCP 0x10000
#define CONN_TYPE_UDP 0x20000
#define CONN_TYPE_ICMP 0x30000
#define CONN_TYPE_OTHER 0x40000

/***************************************************************************/
/*                                                                         */
/*                         Data Structure Cleaning                         */
/*                                                                         */
/***************************************************************************/

// how often we check to see if the data structures need to be cleaned.  
//  Give this in cycles.  This is the absolute time from the start of
//  one cleaning cycle to the next.  It is independent of the length of
//  time that the cleaning takes.  Don't make it more than 17 secs.
// 4 s = 932000000 cycles
//#define DATA_STRUCTURE_CLEAN_PERIOD 932000000
#define DATA_STRUCTURE_CLEAN_PERIOD 233000000

// How many entries we collect before we start cleaning the
//  table.  Guess 90% for now
#define FLOW_TABLE_CLEANING_THRESH 920

// At what level to stop cleaning.
//  Currently 70% of max
#define FLOW_TABLE_STOP_CLEANING_THRESH 700

// How long a flow remains inactive before we delete it
//  These will be off of the actual numbers by the
//  RATE_LIMIT_RESOLUTION_PERIOD above.  Since this is
//  very small it shouldn't be too much of a problem
// (19, 2275621376) = 360 s
#define FLOW_INACTIVE_INTERVAL_HI 19
#define FLOW_INACTIVE_INTERVAL_LO 2275621376

// How much we reduce the flow inactive interval on each
//  sweep through the table
// (1, 165032704) = 20 s
#define FLOW_INACTIVE_INTERVAL_DELTA_HI 1
#define FLOW_INACTIVE_INTERVAL_DELTA_LO 165032704

#ifdef CONN_TABLE_512K
// How many entries we collect before we start cleaning the
//  table.  Guess 85% for now
#define CONN_TABLE_CLEANING_THRESH 445644

// At what level to stop cleaning.
//  Currently 50% of max
#define CONN_TABLE_STOP_CLEANING_THRESH 262144
#endif

#ifdef CONN_TABLE_256K
#define CONN_TABLE_CLEANING_THRESH 222822
#define CONN_TABLE_STOP_CLEANING_THRESH 131072
#endif

#ifdef CONN_TABLE_128K
#define CONN_TABLE_CLEANING_THRESH 111411
#define CONN_TABLE_STOP_CLEANING_THRESH 65536
#endif

#ifdef CONN_TABLE_64K
#define CONN_TABLE_CLEANING_THRESH 55705
#define CONN_TABLE_STOP_CLEANING_THRESH 32768
#endif

#ifdef CONN_TABLE_32K
#define CONN_TABLE_CLEANING_THRESH 27852
#define CONN_TABLE_STOP_CLEANING_THRESH 16384
#endif

#ifdef CONN_TABLE_16K
#define CONN_TABLE_CLEANING_THRESH 13926
#define CONN_TABLE_STOP_CLEANING_THRESH 8192
#endif

#ifdef CONN_TABLE_8K
#define CONN_TABLE_CLEANING_THRESH 6963
#define CONN_TABLE_STOP_CLEANING_THRESH 4096
#endif

// be safe, here...don't know what setting these
//  to zero will do
#ifdef CONN_TABLE_DISABLED
#define CONN_TABLE_CLEANING_THRESH 6963
#define CONN_TABLE_STOP_CLEANING_THRESH 4096
#endif

#ifndef CONN_TABLE_CLEANING_THRESH
#error "ERROR: Conn table cleaning sizes not specified"
#endif

// Transient connections are deleted after this long
// (6, 2190196224) = 120 s
//#define DELETE_TRANS_CONNS_TIME_HI 6
//#define DELETE_TRANS_CONNS_TIME_LO 2190196224
#define DELETE_TRANS_CONNS_TIME_HI 0
//#define DELETE_TRANS_CONNS_TIME_LO 1165000000
#define DELETE_TRANS_CONNS_TIME_LO 1165000000

// Good connections are deleted after this long
// (6, 2190196224) = 120 s
// (19, 2275621376) = 360 s
#define DELETE_GOOD_CONNS_TIME_HI 19
#define DELETE_GOOD_CONNS_TIME_LO 2275621376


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
  uint32_t flowEntriesFreeListHead; /* offset 0 */
  uint32_t flowEntriesNumberOfEntriesUsed;

  // 0 if we don't need to clean the entries, 1 if we do
  uint32_t flowCleanEntries;

  uint32_t connNumberOfEntriesUsed; /* offset 3 */

  // 0 if we don't need to clean the entries, 1 if we do
  uint32_t connCleanEntries;

  // 0 if not working on anything, set to the ip
  //  address that we are working on
  // must use bts ops to change this, except on the initial
  //  set (when no microcode is running)
  uint32_t currIPLock1;		/* offset 5 */
  uint32_t currIPLock2;

  uint32_t lock;		/* offset 7 */

  uint32_t numEntriesLock;	/* offset 8 */
  //  uint32_t debugErrors;

  uint32_t goodPassed;		/* offset 9 */
  uint32_t goodDropped;
  uint32_t badPassed;		/* offset 11 */
  uint32_t badDropped;		/* offset 12 */

  uint32_t tracked_deleted;
  uint32_t connection_misses;	/* offset 14 */

  uint32_t fullDeletionRuns;

  uint32_t totalNumberDeletions;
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


/***************************************************************************/
/*                                                                         */
/*                          Connection Tracking Info                       */
/*                                                                         */
/***************************************************************************/

// for stats collection we need to track info for a given src dst address
//  pair.  That pair is defined below.  The tracked_deleted reports the
//  number of times that this pair was deleted from the table.
// Give a big endian ip in numerical form
// src is local, dst is core (or peer)

//#define CONN_TRACKING_SRC 0x0a010004
//#define CONN_TRACKING_DST 0x0a010001

#define CONN_TRACKING_SRC 0x83b3bb6a
#define CONN_TRACKING_DST 0x83b3bb6e


/***************************************************************************/
/*                                                                         */
/*                          Output Debugging Choices                       */
/*                                                                         */
/***************************************************************************/


#ifndef CONN_TABLE_DISABLED

// if want to see info about the connections define this
//#define PRINT_CONNECTIONS
#undef PRINT_CONNECTIONS

#else
#undef PRINT_CONNECTIONS
#endif

// how often we print out stats
#define PRINT_INTERVAL_SECONDS 2
#define PRINT_INTERVAL_NANOSECONDS 0


//////////////////////////////////////////////////////////////////////////////

#ifndef MICROCODE

typedef struct _stats {
    uint32_t        count;
} stats_t;

stats_t *stats;


#endif

#endif // _COUNT_CONTROLBLOCK_H_
