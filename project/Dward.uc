/////////////////////////////////////////////////////////////////////////////
//          INTEL CORPORATION PROPRIETARY INFORMATION   
//  This software is supplied under the terms of a license agreement or 
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 2000 Intel Corporation. All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// Count - The initialization and transform block for the 
//				    Count microblock
//
// Description:
//    This file contains the Count_Init and Counting
//	  macros that collectively implement the Counting
//    microblock
//
// Contents:
//    Count_Init		- One-time initialization for the
//								  Counter.  Must be called once,
//								  and only once, before any calls
//								  to Counting are made.
//    Counting			- The actual counting operation.
//								  
//

#ifndef _COUNT_
#define _COUNT_
#include "stdmac.uc"
#include "field.uc"
#include "xbuf.uc"
#include "endian.uc"
#include "ip.uc"

#include "Buf_h.uc"
#include "DwardControlBlock.h"
#include "DwardImportVars.h"
#include "Dward-internal_h.uc"
#include "Debug_h.uc"

//////////////////////////////////////////////////////////////////////////////
// IMPORTED VARIABLES (static control block)
//////////////////////////////////////////////////////////////////////////////
#include "DwardImportVars.h"

#macro Counter_Init()
	// use this so that the var importer has something to do for
	//  the symbol.  just for testing
#endm

/////////////////////////////////////////////////////////////////
//                                                             //
//                        Hash Function                        //
//                                                             //
/////////////////////////////////////////////////////////////////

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

// load the hash multiplier.  this is the seed
// FIX ME: this should be moved outside so that we don't
//  have to load it each time.  Should do this once in 
//  the init stuff
immed [$hashValue0, 0xaaaa]
csr[write, $hashValue0, hash_multiplier_48_lo], ctx_swap

// Load the values that we want to hash.
// We are going to be hashing on reg0, so only 16 bits of
//  $hashValue0 will be used.  We want to put our value into
//  $hashValue1 
// $hashValue0 was used in the example.  It was not chosen
//  for any particular reason
alu[$hashValue1, --, B, inAddressToHash]
immed32[$hashValue0, 0x33331111]

// hash them, swapping out while we do it
hash1_48[$hashValue0], ctx_swap

// now, bring this value back into a general reg
alu[outHashValue1, --, B, $hashValue1]

.endlocal

#endm // end Hash

/////////////////////////////////////////////////////////////////
//                                                             //
//                    Memory allocation                        //
//                                                             //
/////////////////////////////////////////////////////////////////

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
	scratch[read, $freeListHead, scratchInfoMemoryArea, 0, 2], ctx_swap

	// if there is no more room
	.if ($freeListHead == FLOW_ENTRIES_LIST_END)
		// bail out
		alu [outError, --, B, ERROR_FULL]
	.else
		// there is room so allocate the memory

		// copy the allocated memory location into the 
		// outgoing register
		alu [$outMemoryLocation, --, B, $freeListHead]
				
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
		sdram[read, $$nextValue1, baseLocation, $freeListHead, 1], ctx_swap
		// FIX ME: do we want to do a swap here???????

		// update the freeListHead
		alu	[$freeListHead, --, B, $$nextValue1]
		.endlocal //$nextValue
			
		// increment the number of entries currently used
		.local temp
		alu [temp, $numOfEntriesUsed, +, 1]
		alu [$numOfEntriesUsed, --, B, temp]
		.endlocal //temp

		// write the data structure info out to memory
	 	scratch[write, $freeListHead, sratchInfoMemoryArea, 0, 2], ctx_swap

		// no errors 		
		alu[outError, --, B, ERROR_OK]

	.endif		

	.endlocal //scratchInfoMemoryArea
	.endlocal //i$freeListHead $numOfEntriesUsed

#endm  //sdramAlloc



/////////////////////////////////////////////////////////////////
//                                                             //
//                        Table Lookup                         //
//                                                             //
/////////////////////////////////////////////////////////////////

// Look up an address in the table.  If it isn't there then make
//  an entry for it.
//  ptrToFlowTableEntry: a pointer to the SDRAM memory location 
//  where the data for this address is stored 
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

	
	// multiply the flowTableIndex by 8 (the bucket size)
	//  to get the offset in the table
	alu_shf[relativeBucketAddress, --, B, flowTableIndex, <<3]

	// read the bucket into the registers
	.local startingLocation
	immed32 [startingLocation, _FLOW_TABLE_STARTING_LOCATION]
	sram[read, $hashTableAddress, relativeBucketAddress, startingLocation, 2], ctx_swap
	// FIX ME: should we only read on first?????
	.endlocal //startingLocation

	// check status of entry
	.local bucketStatusBits
	immed32 [bucketStatusBits, BUCKET_STATUS_BITS]
	alu[status, $$hashTableInfo, AND, bucketStatusBits]
	.endlocal

	.if (status != BUCKET_STATUS_VALID)
		// we didn't find the entry so we can add it
		br[addEntry#]
    .elif ($hashTableAddress == addressToFind)
		// we found a valid entry and it is the one that we 
		//  are looking for
		br[foundValidEntry#]
	.endif

	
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

// add an entry into the table
addEntry#:

	// set address
	alu[$hashTableAddress, --, B, addressToFind]
	
	// get memory in SDRAM for this entry
	.local errorVal
	sdramAlloc (ptrToFlowTableEntry, errorVal)
	.if (errorVal != ERROR_OK)
		br [endmacroTableLookup#]
	.endif
	.endlocal //errorVal

	// load this location into the hash bucket
	.local temp
	immed32 [temp, BUCKET_STATUS_VALID]
	alu[$hashTableInfo, temp, OR, ptrToTableEntry]
	.endlocal //temp

	.local baseLocation
	immed32 [baseLocation, _FLOW_TABLE_STARTING_LOCATION]
	sram[write, $hashTableAddress, relativeBucketAddress, baseLocation, 2], ctx_swap
	.endlocal //baseLocation

	// at this point the pointer has been loaded
	//  into the bucket.
	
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









#macro IPv4UnicastFwd()
; #macro IPv4UnicastFwd()
.local data_ptr interface_mask dbcast_table stats_addr
    ; Get a pointer to the packet data.  We don't handle the offset 
    ; correctly so the packet MUST be word aligned within the buffer.
    .local data_offset
        Buf_GetData(data_ptr, dl_buffer_handle)
        DL_GetBufferOffset(data_offset)
        alu[data_ptr, data_ptr, +, data_offset, >>3]
        Debug_Assert(data_offset & 0x7 == 0)
    .endlocal

    ; Read the last 6 bytes of the ethernet header
    ; and the first 26 bytes of the IP header.  This is because SDRAM reads
    ; are of an 8 byte granularity.
    xbuf_alloc($$ip_header, 8)
    sdram[read, $$ip_header[0], data_ptr, 1, 4], sig_done
    // BEGIN A CRITICAL SECTION ON SDRAM SIGNALS

    ; Read in our control block values
    _IPv4UnicastFwd_SetupControlBlockVals(interface_mask, dbcast_table, stats_addr)
    _IPv4UnicastFwd_IncrementPacketCounter(stats_addr, IPV4_UCODESTATS_INCOMING_DGRAMS)

    ctx_arb[sdram] ; wait for the read of the IP header
    // END A CRITICAL SECTION ON SDRAM SIGNALS

    ; Check the type of packet, if ARP, send to the core, if not IP, drop
    .local type expected_type
        xbuf_extract(type, $$ip_header, 4, 0, 2)
        immed[expected_type, ETH_TYPE_IP]
        alu[--, type, -, expected_type]
        br=0[ip_packet#], guess_branch

        ; .if (type == ETH_TYPE_ARP)
        ;     br[exception#]
        immed32(expected_type, ETH_TYPE_ARP)
        alu[--, type, -, expected_type]
        br=0[exception_arp#]

        br[drop#]
        ; .endif
    .endlocal

ip_packet#:
    ; Validate the packet
    _IPv4UnicastFwd_IPHeaderValidate(dl_next_block, dl_buffer_handle, $$ip_header, stats_addr)
    br!=0[end#]

    .local sip
        xbuf_extract(sip, $$ip_header, 6, IP_SOURCE_ADDRESS)

        _IPv4UnicastFwd_IPAddressValidate(dl_next_block, dl_buffer_handle, sip, stats_addr)
        br!=0[end#]

        _IPv4UnicastFwd_IPAddressPrefixValidate(dl_next_block, dl_buffer_handle, sip, dbcast_table, interface_mask, stats_addr)
        br=0[end#]
    .endlocal




pass#:
        ; We passed
        immed32[dl_next_block, IPV4UNICASTFWD_PASS]
        br[end#]

drop#:
    immed32[dl_next_block, IPV4UNICASTFWD_DROP]
    br[end#]

.local exception_code
exception_arp#:
    immed32[exception_code, IPV4UNICASTFWD_EXCEPTION_ARP]
    br[set_exception_code#]

exception#:
    immed32[exception_code, IPV4UNICASTFWD_EXCEPTION_SLOW_PATH]
    br[set_exception_code#]

set_exception_code#:
    immed32[dl_next_block, IX_EXCEPTION]
    DL_SetExceptionCode(exception_code)
.endlocal // exception_code

end#:
    xbuf_free[$$ip_header]

.endlocal
#endm










#macro Counter()
.local input_port exception_code stats_addr
	DL_GetInputPort[input_port]
	immed[dl_next_block, 1]
	DL_SetQueueNum[input_port]
	immed32[stats_addr, _COUNT_STATS_BLOCK]
	Count_IncrementPacketCounter[stats_addr]


	.local debug1 debug2 debug3
	tableLookup (debug1, debug2, debug3)
	.endlocal

.endlocal
#endm

#endif

















