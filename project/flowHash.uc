// flowHash.uc
// Greg Prier
// 8 Feb 2003

// Functions for managing the flow hash

#ifndef FLOWHASH_UC
#define FLOWHASH_UC


#include "DwardControlBlock.h"
#include "DwardImportVars.h"

// for signal handling
#include "signalHelpers.uc"

/////////////////////////////////////////////////////////////////
//                                                             //
//                        Hash Function                        //
//                                                             //
/////////////////////////////////////////////////////////////////

#macro flowHashInit ()

.local $hashValue0

// load the hash multiplier.  this is the seed
// FIX ME: this should be moved outside so that we don't
//  have to load it each time.  Should do this once in 
//  the init stuff
immed [$hashValue0, 0xaaaa]
csr[write, $hashValue0, hash_multiplier_48_lo], sig_done
waitForFBI()

.endlocal //$hashvalue0

#endm


// hash function
//  the hashing algorithm requires two hash values from
//  one input.  This function calculates these in one
//  hash operation.
// outResult1: 32 bit general reg with the first hash value
// outResult2: 32 bit general reg with the second hash value
// inAddress: 32 bit general reg with the address to hash
#macro Hash(outHashValue1, inAddressToHash)

// define these as local to this function
//  the dollar signs mean that these are SRAM transfer
//  registers, not general purpose registers
.local $hashValue0 $hashValue1
// make sure the assembler keeps these in order
.xfer_order $hashValue0 $hashValue1

// Load the values that we want to hash.
// We are going to be hashing on reg0, so only 16 bits of
//  $hashValue0 will be used.  We want to put our value into
//  $hashValue1 
// $hashValue0 was used in the example.  It was not chosen
//  for any particular reason
alu[$hashValue1, --, B, inAddressToHash]
immed32[$hashValue0, 0x33331111]

// hash them, swapping out while we do it
hash1_48[$hashValue0], sig_done
waitForFBI ()

// now, bring this value back into a general reg
alu[outHashValue1, --, B, $hashValue1]

.endlocal

#endm // end Hash

/////////////////////////////////////////////////////////////////
//                                                             //
//                    Memory allocation                        //
//                                                             //
/////////////////////////////////////////////////////////////////

// if we use this again we need to add data structure locking!!!
//  maybe !!!!!!
// allocate a chunk of memory for an entry in the flow table
//  outMemoryLocation: where we allocated this memory
//                     this is an offset from the start of the 
//                     data structure
#macro sdramAlloc(outMemoryLocation, outError)

	.local scratchInfoMemoryArea
	.local $freeListHead $numOfEntriesUsed
	.xfer_order $freeListHead $numOfEntriesUsed

	// first, we need to read the list head out of the
	//  scratch memory area
	
	// load the memory address into a register
	immed32[scratchInfoMemoryArea, _SCRATCH_STORAGE_AREA_LOCATION]

	// read 8 bytes from memory.  These correspond to the first
	//  two 32 bit ints in the data structure, which give us the
	//  table data.  We might as well read the second one because
	//  we should be changeing it.
	scratch[read, $freeListHead, scratchInfoMemoryArea, 0, 2], sig_done
	waitForScratch()

	// if there is no more room
	.if ($freeListHead == FLOW_ENTRIES_LIST_END)
		// bail out
		alu [outError, --, B, ERROR_FULL]
	.else
		// there is room so allocate the memory

		// copy the allocated memory location into the 
		// outgoing register
		alu [outMemoryLocation, --, B, $freeListHead]
				
		// freeListHead has the offset to the first free block
		//  we need to save this and move freeListHead to the next free
		//  block, which is stored in the first long-word (32 bits)
		//  of this block
		
		// a temp to get around memory bank restrictions

		// sdram reads are eight bytes, so we must give 2 subsequent 
		//  registers even though we will only use the first one
		.local $$nextValue1 $$nextValue2 baseLocation
		.xfer_order $$nextValue1 $$nextValue2
		immed32 [baseLocation, _FLOW_TABLE_ENTRIES_LOCATION]

		// the offset from baseLocation in 8 byte chunks where
		//  the entry is too be found.  Compute this by multiplying
		//  the index (which is $freeListHead) by 16 (2^7/2^3).
		.local memOffset		
		alu_shf [memOffset, --, B, $freeListHead, <<4]
		sdram[read, $$nextValue1, baseLocation, memOffset, 1], sig_done
		waitForSdram()
		// FIX ME: do we want to do a swap here???????
		.endlocal //memOffset

		// update the freeListHead
		alu	[$freeListHead, --, B, $$nextValue1]
		.endlocal //$nextValue
			
		// increment the number of entries currently used
		.local temp
		alu [temp, $numOfEntriesUsed, +, 1]
		alu [$numOfEntriesUsed, --, B, temp]
		.endlocal //temp

		// write the data structure info out to memory
	 	scratch[write, $freeListHead, scratchInfoMemoryArea, 0, 2], sig_done
		waitForScratch()

		// no errors 		
		alu[outError, --, B, ERROR_OK]

	.endif		

	.endlocal //scratchInfoMemoryArea
	.endlocal //i$freeListHead $numOfEntriesUsed

#endm  //sdramAlloc

// zero the stats part of a flow entry.  This doesn't touch
//  anything starting with and continuing below the connections
//  stuff
// address is the quad word address at which to write the values
//
// don't zero the connection areas
#macro zeroStats (address)

	// allocate 8 bytes of registers to load zeros in memory.  I would 
	//  like to use larger chunks but we don't have the registers at this
	//  point to do it.
	//  FIX ME gotto be a better way to do this
	.local $$zero0 $$zero1 $$zero2 $$zero3
	.xfer_order $$zero0 $$zero1 $$zero2 $$zero3

	immed32[$$zero0, 0]
	immed32[$$zero1, 0]
	immed32[$$zero2, 0]
	immed32[$$zero3, 0]
	// FIX ME: there has to be a cleaner way to do this

	// 128 bytes = 16 quad-words
	//  we write 2 quad-words at a time
	//  that translates into 8 calls
	sdram[write, $$zero0, address, 0, 2], ordered
	sdram[write, $$zero0, address, 2, 1], ordered
	sdram[write, $$zero0, address, 4, 1], ordered
	sdram[write, $$zero0, address, 6, 1], ordered
	sdram[write, $$zero0, address, 8, 1], sig_done

	// since ordered, wait for the last to complete
	waitForSdram ()

	.endlocal //$$zero....

#endm //zeroStats




/////////////////////////////////////////////////////////////////
//                                                             //
//                        Table Lookup                         //
//                                                             //
/////////////////////////////////////////////////////////////////

// FIX ME: change ptrToFlowTableEntry to a better name

// Look up an address in the table.  If it isn't there then make
//  an entry for it.
//  ptrToFlowTableEntry: the index of the entry in the data
//         structure
//  Error: ERROR_OK if everything went fine and 
//         ERROR_NOT_FOUND if we didn't find the entry
//  addressToFind is the address that we are looking for
#macro tableLookup(ptrToFlowTableEntry, outError, addressToFind)

// assume this will succeed until proven otherwise
alu[outError, --, B, ERROR_OK]

// we need to calculate the relative address from
//  the start of the table.  Each bucket is 8 bytes
//  so this is a simple shift.  We then
//  use the information from the strongARM (the
//  patched variables) to get the data.
.local relativeBucketAddress

// the "current" index in the flow table.  Since we are
//  using double hashing this value has to remain valid
//  throughout the loop below.  We will add the second
//  hash value to it to calculate the next hash if this
//  collides.
.local flowTableIndex

// The values in the current hash table bucket.  Make sure
//  these registers are sequential so that the read works
.local $hashTableAddress $hashTableInfo
.xfer_order $hashTableAddress $hashTableInfo

// Allowing deletion in the hash table forces us to 
//  provide a way to skip over these deleted entries.
//  The register will record which one of these we
//  can fill in if, at the end of the hash chain, we
//  don't find the entry.  It starts out sets to 
//  0xffffffff, meaning that we haven't passed an 
//  empty bucket yet.  It is an index into the array.
.local freeBucketIndex
immed32(freeBucketIndex, 0xffffffff)

// hash1Value is the first hashed value of the address
// hash2Value is the second hashed value of the address
//   and is different from the hash1Value
.local hash1Value hash2Value

// hash the address
.local hash mask
Hash [hash, addressToFind]

// mask defines how many bits are used
immed32[mask, FLOW_TABLE_PTR_MASK]

// from this hash we need to load our two hash values
alu[hash1Value, hash, AND, mask]
// remember that the B operand is shifted before the op
alu_shf[hash2Value, mask, AND, hash, >>FLOW_TABLE_PTR_LENGTH]

;; make sure that we move somewhere for each iteration
.if (hash2Value == 0)
	alu[hash2Value, --, B, 1]
.endif

// for debugging only
//immed32[hash1Value, 0]
//immed32[hash2Value, 1]
.endlocal //hash

// load the first hash value as the first place to look
alu[flowTableIndex, --, B, hash1Value]



// keep track of the number of collisions that we have 
//  encountered.  If this number increases about a certain
//  threshold then bail.
.local numberOfTrials
immed32 [numberOfTrials, MAX_HASH_THRESHOLD]

searchLoop#:

	// get the data associated with the current bucket
	
	// The flowTableIndex refers to 8 byte entries in the 
	//  flow table.  Memory access and, therefore, addressing,
	//  is on 4 byte boundaries.  We need to multiply by 2 and
	//  add to the overall offset to find the spot in memory
	//  for this bucket
	alu_shf[relativeBucketAddress, --, B, flowTableIndex, <<1]

	// read the bucket (8 bytes) into the registers
	.local startingLocation
	immed32 [startingLocation, _FLOW_TABLE_STARTING_LOCATION]
	sram[read, $hashTableAddress, startingLocation, relativeBucketAddress, 2], sig_done
	waitForSram()
	// FIX ME: should we only read on first?????
	.endlocal //startingLocation

	// check status of entry
	.local bucketStatusBits
	immed32 [bucketStatusBits, BUCKET_STATUS_BITS]
	alu[status, $hashTableInfo, AND, bucketStatusBits]
	.endlocal

	.if (status != BUCKET_STATUS_VALID)
		// we didn't find the entry so we can add it

		// if we don't already have a free bucket picked out
		//  use the current one
		.if (freeBucketIndex == 0xffffffff)
			alu[freeBucketIndex, --, B, flowTableIndex]
		.endif

		br[addEntry#]
	.endif

	.if (status == BUCKET_STATUS_DELETED)
		;; grab the free index closest to the beginning
		.if (freeBucketIndex == 0xffffffff)
			;; save this bucket as free
			alu[freeBucketIndex, --, B, flowTableIndex]
		.endif
	.else
		;; figure out if this is the entry to we are looking for

		.if ($hashTableAddress == addressToFind)
		// we found a valid entry and it is the one that we 
		//  are looking for
		br[foundValidEntry#]
		.endif
	.endif

	// compare to 1 because we do the decrement after the check,
	//  not before
	.if (numberOfTrials == 1)
		;; check freeBucketIndex to see if we found a 
		;;  free entry to put it into.  if so, use
		;;  it
		.if (freeBucketIndex != 0xffffffff)
			br[addEntry#]
		.endif

		// collided too many times so bail out
		alu[outError, --, B, ERROR_NOT_FOUND]

		br[endmacroTableLookup#]
	.endif

	// if we get here we have collided on the wrong entry.
	//  We have to go to the next entry in the hash chain

	// decrease the trial counter
	.local temp
	alu[temp, numberOfTrials, -, 1]
	alu[numberOfTrials, --, B, temp]
	.endlocal //temp

	// calculate the next bucket by adding flowTableIndex and hash2 and 
	//  then taking the bits that we need
	.local addedHash mask
	alu[addedHash, flowTableIndex, +, hash2Value]
	immed32[mask, FLOW_TABLE_PTR_MASK]
	alu[flowTableIndex, addedHash, AND, mask]
	.endlocal //addedhash mask
	
	// start the search at the next bucket
	br[searchLoop#]


// FIX ME: add debugging code to record if we have hit the max
// number of trials.  put this in scratch.

.endlocal //numberOfTrials

.endlocal //hash1Value hash2Value

// add an entry into the table
addEntry#:
	;; use the freeBucketIndex.  We might have skipped a 
	;;  deleted bucket during our search.  We should fill
	;;  this now.
	alu_shf[relativeBucketAddress, --, B, freeBucketIndex, <<1]
			
	// set address
	alu[$hashTableAddress, --, B, addressToFind]

	// instead of using sdramalloc, use this for now
	alu[ptrToFlowTableEntry, --, B, freeBucketIndex]

	.endlocal // freeBucketIndex
			
#ifdef UNDEF
	// get memory in SDRAM for this entry
	.local errorVal

	// for now, just do a one to one mapping so that we
	//  don't have to lock data structures
	sdramAlloc (ptrToFlowTableEntry, errorVal)
	.if (errorVal != ERROR_OK)
		br [endmacroTableLookup#]
	.endif
	.endlocal //errorVal
#endif

	// set up the the memory that we just allocated

	// calculate the offset to the start of the entry 
	//  that we want
	.local chunkAddress1
	immed32[chunkAddress1, _FLOW_TABLE_ENTRIES_LOCATION]
	alu_shf[chunkAddress1, chunkAddress1, +, ptrToFlowTableEntry, <<4]

	// zero the stats part of the block
	zeroStats (chunkAddress1)

	// allocate 8 bytes of registers to load zeros in memory.  I would 
	//  like to use larger chunks but we don't have the registers at this
	//  point to do it.
	//  FIX ME gotto be a better way to do this
	.local $$zero0 $$zero1 $$zero2 $$zero3
	.xfer_order $$zero0 $$zero1 $$zero2 $$zero3

	alu[$$zero0, --, B, 0]
	alu[$$zero1, --, B, 0]
	
	;; initialize the connection counts for each protocol
	;;  to zero
	sdram[write, $$zero0, chunkAddress1, 3, 1], ordered		
	sdram[write, $$zero0, chunkAddress1, 5, 1], ordered
	sdram[write, $$zero0, chunkAddress1, 7, 1], ordered
	sdram[write, $$zero0, chunkAddress1, 9, 1], sig_done
	waitForSdram ()

	// initialize the rate limiting stuff
	// get the current time
	.local $currentTime_lo, $currentTime_hi
	.xfer_order $currentTime_lo, $currentTime_hi

	; Read current time
	csr[read, $currentTime_lo, cycle_cnt], sig_done
	waitForFBI ()

	;; load the next time in the future to check this 
	;;  this entry
	.local period
	immed32(period, RATE_LIMIT_RESOLUTION)
	alu[$$zero0, $currentTime_lo, +, period]
	alu[$$zero1, $currentTime_hi, +carry, 0]

;;	alu[$$zero0, --, B, $currentTime_lo]
;;	alu[$$zero1, --, B, $currentTime_hi]

	.endlocal // period

	.endlocal //$currentTime_lo ....

	// rate limiting doesn't start out until the flow 
	// becomes not normal, so start it at zero for now
	// set the classification to normal for starting out
	immed32 ($$zero2, 0)
	immed32 ($$zero3, FLOW_NORMAL)
	
 	sdram[write, $$zero0, chunkAddress1, 12, 2], ordered

	// FIX ME
	// Dirty hack for debugging, so that we can figure out
	//  for which values the memory area corresponds to

	// use diff regs because the regs can't change while the
	// mem is begin written
	.local $$tzero0 $$tzero1 $$tzero2 $$tzero3
	.xfer_order $$tzero0 $$tzero1 $$tzero2 $$tzero3
		
	immed32[$$tzero0, 0]
	immed32[$$tzero1, 0]
	immed32[$$tzero2, 0]
	alu[$$tzero3, --, B, addressToFind]

	sdram[write, $$tzero0, chunkAddress1, 14, 2], sig_done

	.endlocal //tzero ...

	// wait for the last one to finish.  Since they are 
	//  ordered when the last one finishes we know that the
	//  rest have completed
	waitForSdram ()
	
	.endlocal //zero ...
	.endlocal // chunkAddress1


	// load this location into the hash bucket
	.local temp
	immed32 [temp, BUCKET_STATUS_VALID]
	alu[$hashTableInfo, temp, OR, ptrToFlowTableEntry]
	.endlocal //temp

	.local baseLocation
	immed32 [baseLocation, _FLOW_TABLE_STARTING_LOCATION]
	sram[write, $hashTableAddress, relativeBucketAddress, baseLocation, 2], sig_done
	waitForSram ()
	.endlocal //baseLocation

	// at this point the pointer has been loaded
	//  into the bucket.

	;; update the count of the number of used entries
	.local baseLocation
	immed32 (baseLocation, _SCRATCH_STORAGE_AREA_LOCATION)

	;; lock before changing
	downNumOfEntries ()

	scratch[incr, --, baseLocation, 1, 1]
	.endlocal //startingLocation
		
	;; unlock afterwards
	upNumOfEntries ()

	br[endmacroTableLookup#]
	
foundValidEntry#:

	.local mask
	immed32 [mask, FLOW_TABLE_PTR_MASK]
	alu[ptrToFlowTableEntry, $hashTableInfo, AND, mask]
	.endlocal //mask

	// at this point the pointer has been loaded into memory

.endlocal // $hashTableAddress $hashTableInfo
.endlocal // flowTableIndex
.endlocal // relativeBucketAddress

endmacroTableLookup#:

#endm //tableLookup  



// FIX ME: change ptrToFlowTableEntry to a better name

// Look up an address in the table.  If it isn't there then 
//  return an error.
//  ptrToFlowTableEntry: the index of the entry in the data
//         structure
//  Error: ERROR_OK if everything went fine and 
//         ERROR_NOT_FOUND if we didn't find the entry
//  addressToFind is the address that we are looking for
#macro tableLookupNoAdd(ptrToFlowTableEntry, outError, addressToFind)

// assume this will succeed until proven otherwise
alu[outError, --, B, ERROR_OK]

// we need to calculate the relative address from
//  the start of the table.  Each bucket is 8 bytes
//  so this is a simple shift.  We then
//  use the information from the strongARM (the
//  patched variables) to get the data.
.local relativeBucketAddress

// the "current" index in the flow table.  Since we are
//  using double hashing this value has to remain valid
//  throughout the loop below.  We will add the second
//  hash value to it to calculate the next hash if this
//  collides.
.local flowTableIndex

// The values in the current hash table bucket.  Make sure
//  these registers are sequential so that the read works
.local $hashTableAddress $hashTableInfo
.xfer_order $hashTableAddress $hashTableInfo

// Allowing deletion in the hash table forces us to 
//  provide a way to skip over these deleted entries.
//  The register will record which one of these we
//  can fill in if, at the end of the hash chain, we
//  don't find the entry.  It starts out sets to 
//  0xffffffff, meaning that we haven't passed an 
//  empty bucket yet.  It is an index into the array.
.local freeBucketIndex
immed32(freeBucketIndex, 0xffffffff)

// hash1Value is the first hashed value of the address
// hash2Value is the second hashed value of the address
//   and is different from the hash1Value
.local hash1Value hash2Value

// hash the address
.local hash mask
Hash [hash, addressToFind]

// mask defines how many bits are used
immed32[mask, FLOW_TABLE_PTR_MASK]

// from this hash we need to load our two hash values
alu[hash1Value, hash, AND, mask]
// remember that the B operand is shifted before the op
alu_shf[hash2Value, mask, AND, hash, >>FLOW_TABLE_PTR_LENGTH]

// for debugging only
//immed32[hash1Value, 0]
//immed32[hash2Value, 1]
.endlocal //hash

// load the first hash value as the first place to look
alu[flowTableIndex, --, B, hash1Value]



// keep track of the number of collisions that we have 
//  encountered.  If this number increases about a certain
//  threshold then bail.
.local numberOfTrials
immed32 [numberOfTrials, MAX_HASH_THRESHOLD]

searchLoop#:

	// get the data associated with the current bucket
	
	// The flowTableIndex refers to 8 byte entries in the 
	//  flow table.  Memory access and, therefore, addressing,
	//  is on 4 byte boundaries.  We need to multiply by 2 and
	//  add to the overall offset to find the spot in memory
	//  for this bucket
	alu_shf[relativeBucketAddress, --, B, flowTableIndex, <<1]

	// read the bucket (8 bytes) into the registers
	.local startingLocation
	immed32 [startingLocation, _FLOW_TABLE_STARTING_LOCATION]
	sram[read, $hashTableAddress, startingLocation, relativeBucketAddress, 2], sig_done
	waitForSram()
	// FIX ME: should we only read on first?????
	.endlocal //startingLocation

	.local status

	// check status of entry
	.local bucketStatusBits
	immed32 [bucketStatusBits, BUCKET_STATUS_BITS]
	alu[status, $hashTableInfo, AND, bucketStatusBits]
	.endlocal

	.if (status != BUCKET_STATUS_VALID)
		// we didn't find the entry so we can add it

		// if we don't already have a free bucket picked out
		//  use the current one
		.if (freeBucketIndex == 0xffffffff)
			alu[freeBucketIndex, --, B, flowTableIndex]
		.endif

		alu[outError, --, B, ERROR_NOT_FOUND]	

		br[endmacroTableLookup#]
	.endif

	.if (status == BUCKET_STATUS_DELETED)
		;; save this bucket as free
		alu[freeBucketIndex, --, B, flowTableIndex]
	.else
		;; figure out if this is the entry to we are looking for

		.if ($hashTableAddress == addressToFind)
		// we found a valid entry and it is the one that we 
		//  are looking for
		br[foundValidEntry#]
		.endif
	.endif

	.endlocal // status

	// compare to 1 because we do the decrement after the check,
	//  not before
	.if (numberOfTrials == 1)
		// collided too many times so bail out
		alu[outError, --, B, ERROR_NOT_FOUND]
		br[endmacroTableLookup#]
	.endif

	// if we get here we have collided on the wrong entry.
	//  We have to go to the next entry in the hash chain

	// decrease the trial counter
	.local temp
	alu[temp, numberOfTrials, -, 1]
	alu[numberOfTrials, --, B, temp]
	.endlocal //temp

	// calculate the next bucket by adding flowTableIndex and hash2 and 
	//  then taking the bits that we need
	.local addedHash mask
	alu[addedHash, flowTableIndex, +, hash2Value]
	immed32[mask, FLOW_TABLE_PTR_MASK]
	alu[flowTableIndex, addedHash, AND, mask]
	.endlocal //addedhash mask
	
	// start the search at the next bucket
	br[searchLoop#]


// FIX ME: add debugging code to record if we have hit the max
// number of trials.  put this in scratch.

.endlocal //numberOfTrials

.endlocal //hash1Value hash2Value

.endlocal // freeBucketIndex

foundValidEntry#:

	.local mask
	immed32 [mask, FLOW_TABLE_PTR_MASK]
	alu[ptrToFlowTableEntry, $hashTableInfo, AND, mask]
	.endlocal //mask

	// at this point the pointer has been loaded into memory

.endlocal // $hashTableAddress $hashTableInfo
.endlocal // flowTableIndex
.endlocal // relativeBucketAddress

endmacroTableLookup#:

#endm //tableLookupNoAdd  





#ifdef UNDEF

// FIX ME: change ptrToFlowTableEntry to a better name

// Look up an address in the table.  If it isn't there then 
//  return an error.  If it is there remove the sram reference,
//  thereby deleting it.  Don't touch the sdram memory.
//  ptrToFlowTableEntry: the index of the entry in the data
//         structure
//  Error: ERROR_OK if everything went fine and 
//         ERROR_NOT_FOUND if we didn't find the entry
//  addressToFind is the address that we are looking for
#macro tableLookupRemoveSRAM(outError, addressToFind)

// assume this will succeed until proven otherwise
alu[outError, --, B, ERROR_OK]

// we need to calculate the relative address from
//  the start of the table.  Each bucket is 8 bytes
//  so this is a simple shift.  We then
//  use the information from the strongARM (the
//  patched variables) to get the data.
.local relativeBucketAddress

// the "current" index in the flow table.  Since we are
//  using double hashing this value has to remain valid
//  throughout the loop below.  We will add the second
//  hash value to it to calculate the next hash if this
//  collides.
.local flowTableIndex

// The values in the current hash table bucket.  Make sure
//  these registers are sequential so that the read works
.local $hashTableAddress $hashTableInfo
.xfer_order $hashTableAddress $hashTableInfo

// Allowing deletion in the hash table forces us to 
//  provide a way to skip over these deleted entries.
//  The register will record which one of these we
//  can fill in if, at the end of the hash chain, we
//  don't find the entry.  It starts out sets to 
//  0xffffffff, meaning that we haven't passed an 
//  empty bucket yet.  It is an index into the array.
.local freeBucketIndex
immed32(freeBucketIndex, 0xffffffff)

// hash1Value is the first hashed value of the address
// hash2Value is the second hashed value of the address
//   and is different from the hash1Value
.local hash1Value hash2Value

// hash the address
.local hash mask
Hash [hash, addressToFind]

// mask defines how many bits are used
immed32[mask, FLOW_TABLE_PTR_MASK]

// from this hash we need to load our two hash values
alu[hash1Value, hash, AND, mask]
// remember that the B operand is shifted before the op
alu_shf[hash2Value, mask, AND, hash, >>FLOW_TABLE_PTR_LENGTH]

// for debugging only
//immed32[hash1Value, 0]
//immed32[hash2Value, 1]
.endlocal //hash

// load the first hash value as the first place to look
alu[flowTableIndex, --, B, hash1Value]



// keep track of the number of collisions that we have 
//  encountered.  If this number increases about a certain
//  threshold then bail.
.local numberOfTrials
immed32 [numberOfTrials, MAX_HASH_THRESHOLD]

searchLoop#:

	// get the data associated with the current bucket
	
	// The flowTableIndex refers to 8 byte entries in the 
	//  flow table.  Memory access and, therefore, addressing,
	//  is on 4 byte boundaries.  We need to multiply by 2 and
	//  add to the overall offset to find the spot in memory
	//  for this bucket
	alu_shf[relativeBucketAddress, --, B, flowTableIndex, <<1]

	// read the bucket (8 bytes) into the registers
	.local startingLocation
	immed32 [startingLocation, _FLOW_TABLE_STARTING_LOCATION]
	sram[read, $hashTableAddress, startingLocation, relativeBucketAddress, 2], sig_done
	waitForSram()
	// FIX ME: should we only read on first?????
	.endlocal //startingLocation

	.local status

	// check status of entry
	.local bucketStatusBits
	immed32 [bucketStatusBits, BUCKET_STATUS_BITS]
	alu[status, $hashTableInfo, AND, bucketStatusBits]
	.endlocal

	.if (status != BUCKET_STATUS_VALID)

		alu[outError, --, B, ERROR_NOT_FOUND]	

		br[endmacroTableLookup#]
	.endif

	.if (status == BUCKET_STATUS_DELETED)
		;; save this bucket as free
		alu[freeBucketIndex, --, B, flowTableIndex]
	.else
		;; figure out if this is the entry to we are looking for

		.if ($hashTableAddress == addressToFind)
		// we found a valid entry and it is the one that we 
		//  are looking for
		br[foundValidEntry#]
		.endif
	.endif

	.endlocal // status

	// compare to 1 because we do the decrement after the check,
	//  not before
	.if (numberOfTrials == 1)
		// collided too many times so bail out
		alu[outError, --, B, ERROR_NOT_FOUND]
		br[endmacroTableLookup#]
	.endif

	// if we get here we have collided on the wrong entry.
	//  We have to go to the next entry in the hash chain

	// decrease the trial counter
	.local temp
	alu[temp, numberOfTrials, -, 1]
	alu[numberOfTrials, --, B, temp]
	.endlocal //temp

	// calculate the next bucket by adding flowTableIndex and hash2 and 
	//  then taking the bits that we need
	.local addedHash mask
	alu[addedHash, flowTableIndex, +, hash2Value]
	immed32[mask, FLOW_TABLE_PTR_MASK]
	alu[flowTableIndex, addedHash, AND, mask]
	.endlocal //addedhash mask
	
	// start the search at the next bucket
	br[searchLoop#]


// FIX ME: add debugging code to record if we have hit the max
// number of trials.  put this in scratch.

.endlocal //numberOfTrials

.endlocal //hash1Value hash2Value

.endlocal // freeBucketIndex

foundValidEntry#:

	// remove the sram entry
	immed32 ($hashTableInfo, BUCKET_STATUS_DELETED)
	immed32 ($hashTableAddress, 0)

	// write the data back out, thereby deleting the entry
	.local startingLocation
	immed32 [startingLocation, _FLOW_TABLE_STARTING_LOCATION]
	sram[write, $hashTableAddress, startingLocation, relativeBucketAddress, 2], sig_done
	waitForSram()
	.endlocal //startingLocation

	// at this point the pointer has been loaded into memory

.endlocal // $hashTableAddress $hashTableInfo
.endlocal // flowTableIndex
.endlocal // relativeBucketAddress

endmacroTableLookup#:

#endm //tableLookupNoAdd  

#endif


#endif //FLOWHASH_UC