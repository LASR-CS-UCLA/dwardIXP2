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
#include "IPv4Functions.uc"

#include "connHash.uc"

//////////////////////////////////////////////////////////////////////////////
// IMPORTED VARIABLES (static control block)
//////////////////////////////////////////////////////////////////////////////
#include "DwardImportVars.h"

#macro Counter_Init()
	// use this so that the var importer has something to do for
	//  the symbol.  just for testing
#endm


/////////////////////////////////////////////////////////////////
//
//                        Constants
//
/////////////////////////////////////////////////////////////////

// set dl_next_block to this value to tell the calling function
//  what to do with this packet after it has been run through
//  dward
#define PASS_PACKET 1
#define DROP_PACKET 2

// byte offsets in the ip header of important stuff
#define IP_SOURCE_ADDRESS_OFFSET 12
#define IP_DEST_ADDRESS_OFFSET 16
#define IP_LENGTH 2
#define IP_HEADER_VERSION_LENGTH 0
#define IP_TYPE_OFFSET 9

// values for the type field in ethernet packets
#define ETH_TYPE_IP 0x0800

// values for the type (protocol) field in ip packets
#define IP_TYPE_TCP 6
#define IP_TYPE_UDP 17
#define IP_TYPE_ICMP 1


/////////////////////////////////////////////////////////////////
//                                                             //
//                        Signal Control                       //
//                                                             //
/////////////////////////////////////////////////////////////////


// wait for a signal from an sdram reference.  This allows
//  the uengine to spin until the memory access has completed
//  The nops are needed because the signal is sent 2 cycles 
//  before the registers are valid.  See the br_!signal for
//  more info
// give the optional token sig_done to the memory reference
//  that you are waiting for
#macro waitForSdram ()
	wait#:
	br_!signal[sdram, wait#], guess_branch
	nop
	nop
#endm

// wait for a signal from an sram reference.  This allows
//  the uengine to spin until the memory access has completed
//  The nops are needed because the signal is sent 2 cycles 
//  before the registers are valid.  See the br_!signal for
//  more info
// give the optional token sig_done to the memory reference
//  that you are waiting for
#macro waitForSram ()
	wait#:
	br_!signal[sram, wait#], guess_branch
	nop
	nop
#endm

// wait for a signal from an scratch reference.  This allows
//  the uengine to spin until the memory access has completed
//  The nops are needed because the signal is sent 2 cycles 
//  before the registers are valid.  See the br_!signal for
//  more info
// give the optional token sig_done to the memory reference
//  that you are waiting for
#macro waitForScratch ()
	wait#:
	br_!signal[fbi, wait#], guess_branch
	nop
	nop
#endm

// wait for a signal from an fbi reference.  This allows
//  the uengine to spin until the memory access has completed
//  The nops are needed because the signal is sent 2 cycles 
//  before the registers are valid.  See the br_!signal for
//  more info
// give the optional token sig_done to the memory reference
//  that you are waiting for
// use this for setting csrs and hash calls
#macro waitForFBI ()
	wait#:
	br_!signal[fbi, wait#], guess_branch
	nop
	nop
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
csr[write, $hashValue0, hash_multiplier_48_lo], sig_done
waitForFBI()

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

	// FIX ME?????????????????????????????????????????
	//!!!!!!!!!!!!!!!!
	// we won't be adding into the deleted entries, so they
	//  are lost.  deleting also might not work.....!!!!!!!

	;; use the freeBucketIndex.  We might have skipped a 
	;;  deleted bucket during our search.  We should fill
	;;  this now.
	alu_shf[relativeBucketAddress, --, B, freeBucketIndex, <<1]
			
	.endlocal // freeBucketIndex

	// set address
	alu[$hashTableAddress, --, B, addressToFind]
	
	// get memory in SDRAM for this entry
	.local errorVal
	sdramAlloc (ptrToFlowTableEntry, errorVal)
	.if (errorVal != ERROR_OK)
		br [endmacroTableLookup#]
	.endif
	.endlocal //errorVal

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





///////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////


//////////////////////////////////////////////////////////
//
//                         API Notes
//
//////////////////////////////////////////////////////////

// xbuf_extract (out_val, reg_to_read, start, offset, length)
// start, offset, and length are all in bytes


// We need to keep track of a bunch of random info concerning
//  packets.  This is done in the register packetInfo.  We use
//  the bit fields below for the info.  This register is set
//  to zero in the very beginning.  Then, each field is set
//  once.  If a field must be reset then it has to be done
//  without messing everything else up.  Since we assume
//  that the fields we are setting are zero, we take shortcuts.
//  If you end up reseting stuff please be careful.

// direction of the packet
#define PACKET_DIRECTION_MASK 0x1
#define PACKET_INBOUND 0	// from the core
#define PACKET_OUTBOUND 1	// from the subnet

// whether we added a connection or not
#define PACKET_CONN_ADDED_MASK 0x2
#define PACKET_YES_ADDED_CONN 0x0	//yes
#define PACKET_NO_ADDED_CONN 0x2	//no

// whether to drop or pass it
#define PACKET_DROP_MASK 0xc
#define PACKET_UNKNOWN 0x0
#define PACKET_PASS  0x4
#define PACKET_DROP 0x8

#macro dwardIt()
.local packetInfo

	;; start out with this zeroed
	alu[packetInfo, --, B, 0]

	// packetInfo is where this packet came from.  Either
	//  inbound from core or outbound from local subnet
	.local incomingPort
	.local dir

	DL_GetInputPort[incomingPort]
    .if (incomingPort == 0)
		;; never drop an inbound packet
		immed32 (dir, PACKET_PASS)
		alu[packetInfo, --, B, dir]
    	immed32[dir, PACKET_INBOUND]
    .elif (incomingPort == 1)
        immed32[dir, PACKET_OUTBOUND]	
	.else
		// not working with other ports currently
		//  so drop these packets if they come into
		//  the ixp
		br[drop#]
    .endif

	alu[packetInfo, packetInfo, or, dir]

	.endlocal // dir					
	.endlocal // incomingPort

    ; Get a pointer to the packet data.  We don't handle the offset 
    ; correctly so the packet MUST be word aligned within the buffer.
	// the beginning of the buffer isn't the beginning of the
	//  data, so we must also get the offset and then add this
	//  into the buffer pointer.
    .local data_offset
        Buf_GetData(data_ptr, dl_buffer_handle)
        DL_GetBufferOffset(data_offset)
        alu[data_ptr, data_ptr, +, data_offset, >>3]
        Debug_Assert(data_offset & 0x7 == 0)
    .endlocal

	.local totalLength

	// calculate the offset to the start of the entry 
	//  that we want
	.local chunkAddress

	//  the offset (in 8 byte chunks) from the start of 
	//   the structure to the flow specific info	
	.local offsetToProtocolInfo

	// address to the connection data entry
	//  this is an absolute address in memory
	.local connEntryAddress

	.local coreIPAddress localIPAddress

	// the ip packet type field
	.local IPtype

	// a pointer (memory address) to the sdram memory area
	//  for this flow
	.local IndexToFlowInfo

    ; Read the last 6 bytes of the ethernet header
    ; and the first 26 bytes of the IP header.  This is because SDRAM reads
    ; are of an 8 byte granularity.
    xbuf_alloc($$ip_header, 8)
    sdram[read, $$ip_header[0], data_ptr, 1, 4], sig_done
	waitForSdram ()
 
        //sig_done
    // BEGIN A CRITICAL SECTION ON SDRAM SIGNALS

//    ; Read in our control block values
//    _IPv4UnicastFwd_SetupControlBlockVals(interface_mask, dbcast_table, stats_addr)
//    _IPv4UnicastFwd_IncrementPacketCounter(stats_addr, IPV4_UCODESTATS_INCOMING_DGRAMS)

//    ctx_arb[sdram] ; wait for the read of the IP header
    // END A CRITICAL SECTION ON SDRAM SIGNALS

	// the ethernet header has the payload in the last 
	//  two eth header bytes.  Get this type and figure
	//  out if this packet is ip.  If it isn't ip then
	//  pass it on.
    .local type expected_type
	// type is the output value
	// 4 and 0 are added to get the location inside the packet
	// we want to read 2 bytes for the field
        xbuf_extract(type, $$ip_header, 4, 0, 2)

        immed[expected_type, ETH_TYPE_IP]
        alu[--, type, -, expected_type]
        br=0[ip_packet#], guess_branch

	// at this point it isn't IP, so pass it
	br[pass#]

	// FIX ME: we never validated the eth header.
	//  odd!  We don't even know if the eth checksum is 
	//  was fine
    .endlocal //type expected_type

ip_packet#:
    ; Validate the packet
//    _IPv4UnicastFwd_IPHeaderValidate(dl_next_block, dl_buffer_handle, $$ip_header)
  //  br!=0[end#]

    .local sip
	// 6 is the start of the ip header, and IP_SOURCE_ADDRESS_OFFSET
	//  gives the offset in the header.  One can supply
	//  these two args to xbuf_extract to keep the code
	//  clearer
    //    xbuf_extract(sip, $$ip_header, 6, IP_SOURCE_ADDRESS_OFFSET)

	// FIX ME: do ingress and egress filtering, along with
	//  checking for standard validity
//        _IPv4UnicastFwd_IPAddressValidate(dl_next_block, dl_buffer_handle, sip, stats_addr)
//        br!=0[end#]

//        _IPv4UnicastFwd_IPAddressPrefixValidate(dl_next_block, dl_buffer_handle, sip, dbcast_table, interface_mask, stats_addr)
//        br=0[end#]
    .endlocal

	// at this point, as far as we can determine, this
	//  packet is a valid packet for the given interface

	////////////////////////////////////////////////////
	// 
	//            Get needed info from packet
	//
	////////////////////////////////////////////////////

	// we care about core vs local, not source vs. destination
	//  so we use these values as temps and load the correct 
	//  ones below
	.local sourceIP destIP

	xbuf_extract(sourceIP, $$ip_header, 6, IP_SOURCE_ADDRESS_OFFSET, 4)
	xbuf_extract(destIP, $$ip_header, 6, IP_DEST_ADDRESS_OFFSET, 4)
//	xbuf_extract(sourcePort, $$ip_header, 6, IP_SOURCE_PORT_OFFSET, 2)
//	xbuf_extract(destPort, $$ip_header, 6, IP_DEST_PORT_OFFSET, 2)

	// the total length of the packet is the header
	//  length plus the payload length.  These are stored
	//  as two different values in the ip header, so we 
	//  must add the two values
	xbuf_extract(totalLength, $$ip_header, 6, IP_LENGTH, 2)

//	.local headerLength	
//    THIS IS NOT CORRECT!  PULING THE WRONG BITS FROM THE HEADER!
//	xbuf_extract(headerLength, $$ip_header, 6, IP_HEADER_LENGTH, 1)
	// ip header length is not in bytes, but octets.  Multiply by
	//  4 (left shift 2) to get bytes
// 	alu_shf[totalLength, totalLength, +, headerLength, <<2]
//	.endlocal //headerLength

	.local info
	immed32 (info, PACKET_DIRECTION_MASK)
	alu[info, packetInfo, and, info]

	// get the correct flow address to do the table lookup
    .if (info == PACKET_INBOUND)
		alu[coreIPAddress, --, B, sourceIP]
		alu[localIPAddress, --, B, destIP]
	.else
		alu[coreIPAddress, --, B, destIP]
		alu[localIPAddress, --, B, sourceIP]
	.endif

	.endlocal // info

	.endlocal //sourceIP destIP

	xbuf_extract(IPtype, $$ip_header, 6, IP_TYPE_OFFSET, 1)

	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;
	;;                   Get the Ports 
	;;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	.if (IPtype == IP_TYPE_TCP)
		br[getPortsTCPUDP#]				
	.elif (IPtype == IP_TYPE_UDP)
		br[getPortsTCPUDP#]
	.else
		br[getPortsOTHER#]
	.endif


	;; run this code to get udp or tcp ports numbers
	;;  Luckily, these are stored at the beginning of
	;;  the transport layer header, so we can pull
	;;  them with the same code

	;; assume that the packet is complete enough to 
	;;  get the ports.  We might have to read more 
	;;  memory if the first read didn't grab enough 
	;;  of the packet.  This will occur if there are
	;;  ip options.
getPortsTCPUDP#:

	.local headerLength
	
	;; get one byte at the start of the ip header
	xbuf_extract (headerLength, $$ip_header, 6, IP_HEADER_VERSION_LENGTH, 1)	

	;; most sig. four nibbles (16 bits) are version, least
	;;  sig 2 bytes are the header
	;;  length (in words), so grab the lower 16 bits
	.local mask
	immed32 (mask, 0xf)
	alu[headerLength, headerLength, and, mask]

	.endlocal //mask

	;; to get bytes, multiply by 4
	alu_shf[headerLength, --, B, headerLength, <<2]

	;; check to see if the port values are in memory
	;;  We have 26 bytes from the start of the ip header
	;;  in memory.  We need to find if the start of the 
	;;  ip payload is in memory or not.  We want the 
	;;  first 4 bytes of this payload, so we check to
	;;  see if we have more than 22 bytes of header.
	;;  If not, we have the values in registers.  If not,
	;;  we need to read them from memory.

	;; originally, I wanted to use xbuf_extracts for all
	;;  of this.  This is a assemble time construct,
	;;  though, which means that one can't send registers
	;;  as the byte offset arguments.  So, I am stuck 
	;;  special casing stuff.  Not too happy about it... :(

	.local twoPorts
			
	.if (headerLength == 20)
		;; read the two ports into a register.
		xbuf_extract (twoPorts, $$ip_header, 6, 20, 4)
	.elif (headerLength == 22)
		;; read the two ports into a register
		xbuf_extract (twoPorts, $$ip_header, 6, 22, 4)
	.else
		;; have to go out to memory

		;; assume that data_ptr is the start of the packet
		;;  and that it is quad-word aligned

		;; The byte offset where the port info is located
		;;  in the data we are about to read
		.local remainder

		;; find the start of the ip payload in bytes
		;;  relative to the beginning of the eth packet
		.local ipPayloadByteOffset
		alu[ipPayloadByteOffset, headerLength, +, 14]
	
		;; load the remainder with the part of the offset
		;;  the we need to remove to make it quad-word
		;;  aligned.  Mask it to get the last 3 bits
		alu[remainder, ipPayloadByteOffset, and, 0x3]

		;; divide the byte offset by 8 to get a quad-word
		;;  sdram address
		alu_shf[ipPayloadByteOffset, --, B, ipPayloadByteOffset, >>3]

		;; read 8 bytes from memory.  Because the ip header
		;;  is a multiple of 4, the ports must be offset
		;;  on byte 2 or byte 6, so we don't have to worry
		;;  that a remainder of 7 would force us to be one
		;;  byte short.
		sdram[read, $$ip_header[0], data_ptr, ipPayloadByteOffset, 1], sig_done
		waitForSdram ()

		.if (remainder == 2)
			;; extract, starting at remainder, 4 bytes
			xbuf_extract (twoPorts, $$ip_header, 0, 2, 4)
		.elif (remainder == 6)
			xbuf_extract (twoPorts, $$ip_header, 0, 6, 4)
		.else
			.while (1)
			.endw
		.endif

		.endlocal //ipPayloadByteOffset

		.endlocal // remainder
	.endif 

	;; get the port order right
	.local info
	immed32 (info, PACKET_DIRECTION_MASK)
	alu[info, packetInfo, and, info]

	;; local port is in the lower 16 bits of port.  Since
	;;  destination is in the lower 2 bytes of twoPorts,
	;;  we don't need to flip the ports if the packet is
	;;  inbound.
    .if (info == PACKET_OUTBOUND)
		;; put lower 16 into high 16 of ports
		alu_shf[ports, --, B, twoPorts, <<16]

		;; put the upper 16 into the lower 16 of ports
		alu_shf[ports, ports, or, twoPorts, >>16]
	.endif
	
	.endlocal //info

	.endlocal // twoPorts

	.endlocal //headerLength	

	br[endGetPorts#]


	;; all other protocol types currently handled by
	;;  the code (ie. icmp) don't use ports.  Set the
	;;  ports to zero.
getPortsOTHER#:
	alu[ports, --, B, 0]

endGetPorts#:

	xbuf_free ($$ip_header)

	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;
	;;                      Flow Table Lookup
	;;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	// whether we had an error on the lookup
	.local errorCode

	// Lookup this flow address
	tableLookup(IndexToFlowInfo, errorCode, coreIPAddress)

	.if (errorCode != ERROR_OK)
		// if we have an error on the lookup we want to
		//  pass the packet.  We give the packet the 
		//  benefit of the doubt in this case.
		br[pass#]
	.endif

	.endlocal //errorCode

	// now, we have the index of the entry in the flow 
	//  entries data structure.  We need to read
	//  these values into registers

	immed32[chunkAddress, _FLOW_TABLE_ENTRIES_LOCATION]
	alu_shf[chunkAddress, chunkAddress, +, IndexToFlowInfo, <<4]

	.endlocal // IndexToFlowInfo

	// we need to translate the ip type into the values
	//  stored in the connection fields, so we can do
	//  this right here.  At this point, we are going to
	//  permanently mess up IPtype.  DON'T RELY ON IPTYPE
	//  AFTER THIS POINT!!!!!!!!

	.if (IPtype == IP_TYPE_TCP)
		immed32[offsetToProtocolInfo, 2]
		immed32 (IPtype, CONN_TYPE_TCP)		
	.elif (IPtype == IP_TYPE_UDP)
		immed32[offsetToProtocolInfo, 4]
		immed32 (IPtype, CONN_TYPE_UDP)
	.elif (IPtype == IP_TYPE_ICMP)
		immed32[offsetToProtocolInfo, 6]
		immed32 (IPtype, CONN_TYPE_ICMP)
	.else
		immed32[offsetToProtocolInfo, 8]
		immed32 (IPtype, CONN_TYPE_OTHER)
	.endif

	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;
	;;                  Connection Table Lookup
	;;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	.local errorCode

	;; this is tricky!  Because of a lack of registers we are
	;;  overloading like heck.  ports has the value of the state
	;;  field from the packet.  localIPAddress has whether we 
	;;  added or found this entry
	connLookup(connEntryAddress, errorCode, coreIPAddress, localIPAddress, ports, IPtype)

	.if (errorCode != ERROR_OK)
		// if we have an error on the lookup we want to
		//  skip the connnection processing stuff
		// This probably means that the connection
		//  table is full.  In this case we assume it
		//  is bad or transient and go on
		// FIX ME: branch somewhere!
		
		br[noConnectionFound#]
	.endif

	.endlocal //errorCode

	.local added
	
	.if (localIPAddress == 1)
		;; the entry was added.  Record this so that the flow
		;;  stuff can track it later
		immed32 (added, PACKET_YES_ADDED_CONN)
	.else
		;; entry wasn't added
		immed32 (added, PACKET_NO_ADDED_CONN)
	.endif

	alu[packetInfo, packetInfo, or, added]
	
	.endlocal // added

	;; check the the protocol type of this conn is the same as
	;;  the protocol type in this packet.  jump to no connection
	;;  information if it isn't

	.local connState
	;; get the bits that represent the protocol type
	immed32 (connState, CONN_TYPE_MASK)
	alu[connState, connState, and, ports]

	.if (connState != IPtype)
		;; not the connection we are looking for, so jump
		;;  to the no connection handling code
		br[noConnectionFound#]		
	.endif

	.endlocal // connState

	.endlocal // IPtype

	.endlocal // coreIPAddress localIPAddress


	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;
	;;             Connection Check
	;;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	// get the current time 
	.local $currentTime_lo, $currentTime_hi
	.xfer_order $currentTime_lo, $currentTime_hi

	.local $$packetsSent $$packetsRecv $$savedTimeHi $$savedTimeLo
	.xfer_order $$packetsSent $$packetsRecv $$savedTimeHi $$savedTimeLo

	sdram[read, $$packetsSent, connEntryAddress, 2, 2], sig_done
	waitForSdram()

	// the time at which the timers will have expired
	.local expiredHi expiredLo

	; Read current time
	csr[read, $currentTime_lo, cycle_cnt], sig_done
	waitForFBI ()

	;; if the entry is too old then completely reset it
	;;  the statistics are no longer valid

	;; amount to add to the entry to see if it is too
	;;  old
	.local addensHi addensLo

	immed32 (addensHi, CONN_INACTIVITY_RESET_TIME_HI)
	immed32 (addensLo, CONN_INACTIVITY_RESET_TIME_LO)
	
	alu[expiredLo, $$savedTimeLo, +, addensLo]
	alu[expiredHi, $$savedTimeHi, +carry, addensHi]
	.endlocal //addensHi addensLo

	;; Compare times
	.if ($currentTime_hi > expiredHi)
		br[completeConnReset#]
	.elif ($currentTime_hi < expiredHi)
		nop
	.else
		;; compare lo word
		.if ($currentTime_lo > expiredLo)
			br [completeConnReset#]
		.endif
	.endif

	;; at this point we know that the connection info
	;;  isn't hopelessly out of date.  We now need to
	;;  find if it is time to recalculate the flow 
	;;  state
	.local addensLo

	immed32 (addensLo, RATE_LIMIT_RESOLUTION)
	
	alu[expiredLo, $$savedTimeLo, +, addensLo]
	alu[expiredHi, $$savedTimeHi, +carry, 0]
	.endlocal // addensLo

	;; Compare times
	.if ($currentTime_hi > expiredHi)
		br[connStatsReset#]
	.elif ($currentTime_hi < expiredHi)
		nop
	.else
		;; compare lo word
		.if ($currentTime_lo > expiredLo)
			br [connStatsReset#]
		.endif
	.endif

	;; at this point, we don't have to reset the
	;;  the connection.  We can look at the state
	;;  and decide if we pass the packet (it is
	;;  good), or we don't know
	
	;; look at the state (ports reg) and figure out if 
	;;  we can reset it.  put the info into packetInfo
	.local cstate
	immed32 (cstate, CONN_ENTRY_MASK)
	alu[cstate, cstate, and, ports]

	.if (cstate == CONN_ENTRY_GOOD)
		;; pass this packet, baby!
		.local pass
		immed32 (pass, PACKET_PASS)
		alu[packetInfo, packetInfo, or, pass]
		.endlocal //pass
	.endif
	;; else, we don't know at this point so leave it 
	;;  be

	.endlocal // cstate

	.endlocal // $$expiredHi ....

	;; we need to update the connection statistics.
	;;  these consist of the two fields for packets
	;;  sent and recieved.  Nothing else
	
	.local dir
	immed32 (dir, PACKET_DIRECTION_MASK)
	alu[dir, packetInfo, and, dir]

	.if (dir == PACKET_INBOUND)
		;; packet is inbound
		alu[$$packetsSent, --, B, $$packetsSent]
		alu[$$packetsRecv, $$packetsRecv, +, 1]
	.else
		;; packet is outbound
		alu[$$packetsSent, $$packetsSent, +, 1]
		alu[$$packetsRecv, --, B, $$packetsRecv]
	.endif

	.endlocal // dir
	
	sdram[write, $$packetsSent, connEntryAddress, 2, 1], sig_done
	waitForSdram()

	;; jump around the code below
	br[noConnectionFound#]

	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;
	;;  Decide if a Connection is Good, Bad, or Ugly
	;;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	;; only run this if we need to reset the stats and
	;;  figure out what the new connection state is

	;; FIX ME. the first time, we might have to wait 
	;;  longer before running this.  I am a little 
	;;  confused how all of the connection stuff works

connStatsReset#:
	
	;; whether it is good, bad, or unknown
	.local protocolState	

	;; initialize this to the current protocolState 
	;;  field
	alu[protocolState, --, B, ports]

	;; if the conn is transient then we need a 
	;;  certain number of packets per time period
	;;  to get it out of the transient phase
	.local entryType
	immed32 (entryType, CONN_ENTRY_MASK)
	alu[entryType, ports, and, entryType]

	.if (entryType == CONN_ENTRY_UNKNOWN) && ($$packetsSent < 3) && ($$packetsRecv < 1)
		;; not enough packets to classify, so 
		;;  reset everything but don't classify it

		br[doneHandlingConnProtocol#]
	.endif
	
	.endlocal // entryType

	;; first, get the protocol type

	;; ports should still be good at this point 
	;;  (I hope :) ) 
	.local protocol
	immed32 (protocol, CONN_TYPE_MASK)
	alu[protocol, protocol, and, ports]

	.if (protocol == CONN_TYPE_TCP)
		br[handleTCPconn#]
	.endif

	.if (protocol == CONN_TYPE_ICMP)
		br[handleICMPconn#]
	.endif

	.endlocal // protocol

	;; currently, do nothing for udp
	br[doneHandlingConnProtocol#]

handleTCPconn#:
	.local rightSide

	;; multiply rec packets by 3
	alu[rightSide, --, B, $$packetsRecv]
	alu_shf[rightSide, rightSide, +, $$packetsRecv, <<1]

	.if ($$packetsSent > rightSide)
		immed32 (protocolState, CONN_ENTRY_BAD)
	.else
		immed32 (protocolState, CONN_ENTRY_GOOD)

		.local pass
		immed32 (pass, PACKET_PASS)
		alu[packetInfo, packetInfo, or, pass]
		.endlocal //pass

		;; need to do some checking to 
	.endif

	;; overload, again
	immed32 (rightSide, CONN_TYPE_TCP)
	alu[protocolState, protocolState, or, rightSide] 

	.endlocal // rightSide

	br[doneHandlingConnProtocol#]

handleICMPconn#:
	.local rightSide

	;; multiply rec packets by 3
	alu[rightSide, --, B, $$packetsRecv]
	alu_shf[rightSide, rightSide, +, $$packetsRecv, >>3]

	.if ($$packetsSent > rightSide)
		immed32 (protocolState, CONN_ENTRY_BAD)
	.else
		immed32 (protocolState, CONN_ENTRY_GOOD)

		;; pass all good packets automatically
		.local pass
		immed32 (pass, PACKET_PASS)
		alu[packetInfo, packetInfo, or, pass]
		.endlocal //pass
	 
	.endif

	;; overload, again
	immed32 (rightSide, CONN_TYPE_ICMP)
	alu[protocolState, protocolState, or, rightSide] 

	.endlocal // rightSide

	br[doneHandlingConnProtocol#]


	;; only run this code if we need to completely
	;;  reset the connection.  This means the state
	;;  goes back to unknown and the stats are reset
completeConnReset#:

	;; initialize this to the current protocolState 
	;;  field
	alu[protocolState, --, B, ports]

	;; ports has the previous state value.  Reset the
	;;  type field without reseting the protocol field

	.local type mask
	immed32 (mask, CONN_TYPE_MASK)
	alu[type, protocolState, and, mask]
	
	;; set the entry bits to UNKNOWN
	immed32 (protocolState, CONN_ENTRY_UNKNOWN)
	
	;; set the protocol type back
	alu[protocolState, protocolState, or, type]
	
	.endlocal //type mask

doneHandlingConnProtocol#:

	;; now, we need to write all of this back out

	;; write out state info

	.if (ports != protocolState)
		;; the state has changed so we need to write 
		;;   this out.  We need to read the data first
		;;   so that we don't overwrite the peerIP field

		.local $$stateField $$peerIP
		.xfer_order $$stateField $$peerIP

		sdram[read, $$stateField, connEntryAddress, 0, 1], sig_done
		waitForSdram()

		alu[$$stateField, --, B, protocolState]
		alu[$$peerIP, --, B, $$peerIP]

		sdram[write, $$stateField, connEntryAddress, 0, 1], sig_done
		waitForSdram ()

		.endlocal // $$stateField $$peerIP
	.endif

	;; write out packet stats and timestamp	

	.local dir
	immed32 (dir, PACKET_DIRECTION_MASK)
	alu[dir, packetInfo, and, dir]

	.if (dir == PACKET_INBOUND)
		;; packet is inbound
		alu[$$packetsSent, --, B, 0]
		alu[$$packetsRecv, --, B, 1]
	.else
		;; packet is outbound
		alu[$$packetsSent, --, B, 1]
		alu[$$packetsRecv, --, B, 0]
	.endif

	.endlocal // dir

	alu[$$savedTimeHi, --, B, $currentTime_hi]
	alu[$$savedTimeLo, --, B, $currentTime_lo]

	sdram[write, $$packetsSent, connEntryAddress, 2, 2], sig_done
	waitForSdram()

	.endlocal // $$packetsSent ....

	.endlocal // protocolState
		
	.endlocal // $currentTime_lo ....

	

noConnectionFound#:

	;; at this point, we have finished checking the connection.
	;;  packetInfo has been updated to reflect whether we 
	;;  pass this packet.  The connection stats have been updated.
	;;  We now more onto working with the flows.

	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;
	;;      End of the connection checking code
	;;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;
	;;              Flow Checking
	;;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	// rate limit for this flow
	.local rateLimit flowClassification

	//  might need this to figure out when to change states
	;; this is the current time, concatenated together,
	;;  and shifted 26 bits.  resolution is something on the
	;;  order of 1/4 of a second (287.5 ms to 1 decimal place)
	.local shiftedTime

	// 1 if we need to reset the stats, 0 is we don't
	.local resetStats

	;; assume don't need to reset until proven otherwise	
	alu[resetStats, --, B, 0]

	/////////////////////////////////////////////////////
	// 
	//                  Check Timestamp
	//
	/////////////////////////////////////////////////////


	// we need to read the rate limiting information from
	//  the entry
	.local $$timeToBeat_lo $$timeToBeat_hi $$transRateLimit $$flowClass
	.xfer_order $$timeToBeat_lo $$timeToBeat_hi $$transRateLimit $$flowClass

	sdram[read, $$timeToBeat_lo, chunkAddress, 12, 2], sig_done
	waitForSdram ()

	alu[rateLimit, --, B, $$transRateLimit]
	alu[flowClassification, --, B, $$flowClass]

	// get the current time 
	.local $currentTime_lo $currentTime_hi
	.xfer_order $currentTime_lo $currentTime_hi

	; Read current time
	csr[read, $currentTime_lo, cycle_cnt], sig_done
	waitForFBI ()

	.local time_lo time_hi
	alu[time_hi, --, B, $$timeToBeat_hi]
	alu[time_lo, --, B, $$timeToBeat_lo]

	; Compare hi word
	.if (time_hi > $currentTime_hi)
		br[noreset#]
	.elif (time_hi < $currentTime_hi)
		br[reset#]
	.endif

	; Compare lo word
	.if (time_lo > $currentTime_lo)
		br[noreset#]
	.endif

	;; need to calculate this to aid flow classification
	;;  later on.  We only use 30 bits, so set that up
	;;  as well
	dbl_shf[shiftedTime, time_hi, time_lo, >>26]
	.local mask
	immed32 (mask, 0x3fffffff)
	alu[shiftedTime, shiftedTime, and, mask]
	.endlocal //mask

	.endlocal //time_lo...

	; Reset timer
reset#:
	alu[resetStats, --, B, 1]

	; Calculate new 64-bit time value
	.local period

	immed32(period, RATE_LIMIT_RESOLUTION)
	alu[$$timeToBeat_lo, $currentTime_lo, +, period]
	alu[$$timeToBeat_hi, $currentTime_hi, +carry, 0]
	.endlocal //period

	// don't write the rate limit back out
	sdram[write, $$timeToBeat_lo, chunkAddress, 12, 1], sig_done
	waitForSdram ()

	.endlocal //$$currentTime_lo

	.endlocal //$$timeToBeat_lo

	////////////////////////////////////////////////////////
	//
	//            Decide on New Rate Limit
	//
	/////////////////////////////////////////////////////////

	// At this point we decide on the new rate limit.
	//  We do this only when we have reset the stats.
	//  We can't do it earlier because we need the data
	//  from memory, which is first available here

#define BEHAVING_NORMAL 1
#define BEHAVING_ATTACK 0

	.local genSentBytes

	.local droppedBytes

	;; current behavior of this flow
	.local currentBehavior

	;; assume normal until proven otherwise	
	immed32(currentBehavior, BEHAVING_NORMAL)

	;; first, need to figure out how it has behaved
	;; we then use this info to decide what to do with
	;;  the rate limit
	
	;; FIX ME: can optimize memory accesses through here!
		

	;; General stats
	.local $$tgenRecPackets $$tgenSentPackets $$tgenRecBytes $$tgenSentBytes
	.xfer_order $$tgenRecPackets $$tgenSentPackets $$tgenRecBytes $$tgenSentBytes

	sdram[read, $$tgenRecPackets, chunkAddress, 0, 2], sig_done
	waitForSdram ()

;;	alu[genRecPackets, --, B, $$tgenRecPackets]
;;	alu[genSentPackets, --, B, $$tgenSentPackets]
;;	alu[genRecBytes, --, B, $$tgenRecBytes]
	alu[genSentBytes, --, B, $$tgenSentBytes]

	.endlocal //$$tgenRecPackets ....

	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;        check tcp
	;;  calculate the ratio of sent / rec and figure
	;; out if > 3

	;; TCP trans regs
	.local $$tcpRecPackets $$tcpSentPackets
	.xfer_order $$tcpRecPackets $$tcpSentPackets	
	
	sdram[read, $$tcpRecPackets, chunkAddress, 2, 1], sig_done
	waitForSdram ()
	
	.local rightSide

	;; multiply rec packets by 3
	alu[rightSide, --, B, $$tcpRecPackets]
	alu_shf[rightSide, rightSide, +, $$tcpRecPackets, <<1]

	.if ($$tcpSentPackets > rightSide)
		alu[currentBehavior, --, B, BEHAVING_ATTACK]
	.endif

	.endlocal // rightSide

	.endlocal // $$tcpRecPackets $$tcpSentPackets


	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;     check udp
	;;  See if we have too many connections and if
	;;   the current connections are sending a good
	;;   amount of packets

	;; UPD trans regs
	.local $$udpRecPackets $$udpSentPackets $$udpConns $$udpUnused
	.xfer_order $$udpRecPackets $$udpSentPackets $$udpConns $$udpUnused
	
	sdram[read, $$udpRecPackets, chunkAddress, 4, 2], sig_done
	waitForSdram ()
	
	.local t
	alu[t, --, B, $$udpConns]

	.if ($$udpConns > MAX_NUM_UDP_CONNS) && ($$udpSentPackets < t)
		immed32 (currentBehavior, BEHAVING_ATTACK)
	.endif

	.endlocal // t

	.endlocal // $$tcpRecPackets $$tcpSentPackets


	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;        check icmp
	;;  calculate the ratio of sent / rec and figure
	;; out if > 1.125

	.local $$icmpRecPackets $$icmpSentPackets
	.xfer_order $$icmpRecPackets $$icmpSentPackets	
	
	sdram[read, $$icmpRecPackets, chunkAddress, 6, 1], sig_done
	waitForSdram ()
	
	.local rightSide

	;; multiply rec packets by 1.125
	alu[rightSide, --, B, $$icmpRecPackets]
	alu_shf[rightSide, rightSide, +, $$icmpRecPackets, >>3]

	.if ($$icmpSentPackets > rightSide)
		alu[currentBehavior, --, B, BEHAVING_ATTACK]
	.endif

	.endlocal // rightSide

	.endlocal // $$icmpRecPackets $$icmpSentPackets


	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;  Figure out flow classification


	alu[droppedBytes, genSentBytes, -, rateLimit]

	.if (droppedBytes < 0)
		alu[droppedBytes, --, B, 0]
	.endif

	.local actualClass classMask
	immed32(classMask, 0xc0000000)

	alu[actualClass, classMask, AND, flowClassification]

	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;
	;;   Flow State Transistion Machine
	;;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	.if (actualClass == FLOW_NORMAL)
		.if (currentBehavior == BEHAVING_ATTACK)
			;; change the classification to attack
			immed32(flowClassification, FLOW_ATTACK)

			br[newAttack#]
		.endif
			;; else, do nothing because still normal
			br[endOfStateHandling#]
	.elif (actualClass == FLOW_ATTACK)
		.if (currentBehavior == BEHAVING_ATTACK)
			br[oldAttack#]
		.else  // currentBehavior == BEHAVING_NORMAL
			;; change the classification to suspicious
			immed32(flowClassification, FLOW_SUSPICIOUS_SLOW)

			;; start the timer
			alu[flowClassification, flowClassification, or, shiftedTime]

			br[suspiciousSlow#]
		.endif 
	.elif (actualClass == FLOW_SUSPICIOUS_SLOW)
		.if (currentBehavior == BEHAVING_ATTACK)
			;; change classification
			immed32 (flowClassification, FLOW_ATTACK)
			
			br[oldAttack#]
		.else	// flow is normal
			;; have to figure out if it has been in the
			;;  corner long enough
		
			;; get the timer value from the classification
			;;  field
			.local timeToBeat mask
			immed32 (mask, 0x3fffffff)
			alu[timeToBeat, --, B, 0]
			alu[timeToBeat, flowClassification, and, mask]
			
			.local interval
			immed32 (interval, SUSPICIOUS_OBSERVATION_INT)
			alu[timeToBeat, timeToBeat, +, interval]
			.endlocal //interval

			.if (shiftedTime > timeToBeat)
				;; yee-haw!  We are now to suspicious fast
				immed32(flowClassification, FLOW_SUSPICIOUS_FAST)

				br[suspiciousFast#]
			.endif	
				
			.endlocal // timeToBeat mask
								
			br[suspiciousSlow#]
		.endif
	.elif (actualClass == FLOW_SUSPICIOUS_FAST)
		.if (currentBehavior == BEHAVING_ATTACK)
			;; change classification
			immed32 (flowClassification, FLOW_ATTACK)
			
			br[oldAttack#]			
		.else // currentBehavior == BEHAVING_NORMAL
			;; compare rate limit to back to normal threshold
			
			.local thresh
			immed32 (thresh, BACK_TO_NORMAL_THRESHOLD)

			.if (rateLimit > thresh)
				;; we are back to normal
				immed32 (flowClassification, FLOW_NORMAL)
				br[endOfStateHandling#]
			.endif
			.endlocal // thresh

			br[suspiciousFast#]			
		.endif
	.else // error
		.while (1)
			nop
			nop
		.endw
	.endif

	.endlocal // actualClass classMask


.endlocal //currentBehavior

newAttack#:
	;; grab 1/2 of the previous sent rate
	alu_shf[rateLimit, --, B, genSentBytes, >>1]
	
	br[endOfStateHandling#]
	
oldAttack#:
	;; cut the flow down some more

	;; first, find the minimum of the current rate limit
	;;  and the actual rate
	.if (rateLimit > genSentBytes)
		alu[rateLimit, --, B, genSentBytes]
	.endif

	;; divide this by 2
	alu_shf[rateLimit, --, B, rateLimit, >>1]

	;; run this value through the AoverAplusB converter
	AoverAplusB (rateLimit, rateLimit, genSentBytes, droppedBytes)

	;; now, rateLimit has the new rate limit
	br[endOfStateHandling#]

suspiciousSlow#:
	;; slowly bump up the allowed rate limit
	.local addens
	immed32 (addens, RATELIMIT_INCREASE_RATE)
	AoverAplusB (addens, addens, genSentBytes, droppedBytes)

	alu[rateLimit, rateLimit, +, addens]
	.endlocal //addens

	br[endOfStateHandling#]

suspiciousFast#:
	;; quickly bump up the allowed rate limit

	.local addens
	;; finc is 1 in this case
	alu[addens, --, B, rateLimit]

	AoverAplusB (addens, addens, genSentBytes, droppedBytes)

	alu[rateLimit, rateLimit, +, addens]

 	.endlocal //addens

	br[endOfStateHandling#]
				
endOfStateHandling#:

	;; we never want the rate limit to drop below a certain
	;;  point.  If the rate limit hits zero then no 
	;;  recovery will be possible.  So, after deciding on the
	;;  rate limit, make sure it is above this certain point
	.local thresh
	immed32 (thresh, LOWEST_POSSIBLE_RATE_LIMIT)
	.if (rateLimit < thresh)
		alu[rateLimit, --, B, thresh]
	.endif
	.endlocal // thresh

	.endlocal //droppedBytes


	.endlocal //genSentBytes 


	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;;
	;;   End of Flow State Transistion Machine
	;;
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	;;  Write new state and rate limit out to memory

	.local $$tRateLimit $$tClass
	.xfer_order $$tRateLimit $$tClass

	alu[$$tRateLimit, --, B, rateLimit]
	alu[$$tClass, --, B, flowClassification]

	sdram[write, $$tRateLimit, chunkAddress, 13, 1], sig_done
	waitForSdram ()

	.endlocal //$tRateLimit $$tClass

noreset#:


	;; figure out flow classification
	.local actualClass classMask
	immed32(classMask, 0xc0000000)

	alu[actualClass, classMask, AND, flowClassification]

	;; check to see if we have already decided to drop this
	;;  packet
	.local info
	immed32 (info, PACKET_DROP_MASK)
	alu[info, info, and, packetInfo]

	;; never drop for normal flows; only set the pass if we
	;;  haven't set to drop
	.if (actualClass == FLOW_NORMAL) && (info == PACKET_UNKNOWN)
		immed32 (info, PACKET_PASS)
		alu[packetInfo, packetInfo, or, info]
	.endif

	.endlocal // info
	
	.endlocal //actualClass ...

	// put this up here because ran out of transfer regs 
	// below
	.if (resetStats == 1)
		zeroStats (chunkAddress)
	.endif

	// registers to store the high level flow information in
	.local $$received_from $$sent_to $$received_bytes $$sent_bytes
	.xfer_order $$received_from $$sent_to $$received_bytes $$sent_bytes
	
	.local $$p_received_from $$p_sent_to $$p_conns $$p_unused
	.xfer_order $$p_received_from $$p_sent_to $$p_conns $$p_unused

	;; only have to read certain values, depending on whether
	;;  we reset or not.  A reset will overwrite all of the stats,
	;;  but not the connection stuff	
	.if (resetStats == 0)
		// read the high level flow information in the
		//  first four 32 bits records for a total of 16 bytes
		sdram[read, $$received_from, chunkAddress, 0, 2], sig_done
		waitForSdram ()

		// FIX ME : We can optimize these memory accesses, even in our niave 
		//  implementation!!!!!!!!!!!

		// read the protocol specific info.  the read is started at 
		//  the correct offset for this protocol.  The code at this
		//  this point can treat all protocols the same
	 	sdram[read, $$p_received_from, chunkAddress, offsetToProtocolInfo, 2], sig_done
		waitForSdram ()

		// FIX ME: if we don't need both the going to coming info
		//  for rate limiting then only read the parts of the packets
		//  that we need.  Now we read more data then we need.
	.else
		// read the connection info only.
		.local connOffset
		alu[connOffset, offsetToProtocolInfo, +, 1]

		sdram[read, $$p_conns, chunkAddress, connOffset, 1], sig_done
		waitForSdram ()
		.endlocal //connOffset
	.endif


	/////////////////////////////////////////////////////////
	//
	//           Update stats
	//
	/////////////////////////////////////////////////////////

	;; if we added a new connection then update the appropiate
	;;  protocol connection field
	.local added
	immed32 (added, PACKET_CONN_ADDED_MASK)
	alu[added, added, and, packetInfo]

	.if (added == PACKET_YES_ADDED_CONN)
		alu[$$p_conns, $$p_conns, +, 1]
	.else
		;; move the connection info from the input trans reg
		;;  to the output trans reg
		alu[$$p_conns, --, B, $$p_conns]
	.endif
	.endlocal //added


	.local direction
	immed32 (direction, PACKET_DIRECTION_MASK)
	alu[direction, packetInfo, and, direction]

	// Depending on the packets direction we need to update
	//  different sets of stats
    .if (direction == PACKET_INBOUND)

		.endlocal // direction

		;; never drop for inbound packet.  This is taken
		;; care of in the first lines of this macro

		.if (resetStats == 1)
			alu[$$received_from, --, B, 1]
			alu[$$received_bytes, --, B, totalLength]
			alu[$$p_received_from, --, B, 1]

			alu[$$sent_to, --, B, 0]
			alu[$$sent_bytes, --, B, 0]
			alu[$$p_sent_to, --, B, 0]
		.else
			alu[$$received_from, $$received_from, +, 1]
			alu[$$received_bytes, $$received_bytes, +, totalLength]
			alu[$$p_received_from, $$p_received_from, +, 1]

			alu[$$sent_to, $$sent_to, or, 0]
			alu[$$sent_bytes, $$sent_bytes, or, 0]
			alu[$$p_sent_to, $$p_sent_to, or, 0]
		.endif

	.else
		.local temp_sent_bytes

		.if (resetStats == 1)
			alu[$$received_from, --, B, 0]
			alu[$$received_bytes, --, B, 0]
			alu[$$p_received_from, --, B, 0]

			alu[$$sent_to, --, B, 1]
			alu[$$sent_bytes, --, B, totalLength]
			alu[$$p_sent_to, --, B, 1]

			alu[temp_sent_bytes, --, B, totalLength]
		.else
			alu[$$received_from, $$received_from, or, 0]
			alu[$$received_bytes, $$received_bytes, or, 0]
			alu[$$p_received_from, $$p_received_from, or, 0]

			alu[$$sent_to, $$sent_to, +, 1]
			alu[$$sent_bytes, $$sent_bytes, +, totalLength]
			alu[$$p_sent_to, $$p_sent_to, +, 1]

			alu[temp_sent_bytes, $$sent_bytes, +, totalLength]
		.endif

		; we can't just branch to the correct label because we 
		;  need to write the data out to memory first
		;; if packet is over rate limit and we haven't decided 
		;;  before what do
		.local past
		immed32 (past, PACKET_DROP_MASK)
		alu[past, packetInfo, and, past]

		.if (temp_sent_bytes > rateLimit) && (past == PACKET_UNKNOWN)
			; drop the packet
			immed32 (past, PACKET_DROP)
		.else
			; pass the packet
			immed32 (past, PACKET_PASS)
		.endif

		alu[packetInfo, packetInfo, or, past]
		
		.endlocal // past

		.endlocal ;; temp_sent_bytes
	.endif

	// write this data out to memory
	sdram[write, $$received_from, chunkAddress, 0, 2], sig_done
	waitForSdram ()
 	sdram[write, $$p_received_from, chunkAddress, offsetToProtocolInfo, 2], sig_done
	waitForSdram ()

	.endlocal //$$p_received_from $$p_received_bytes ...

	.endlocal // $$received_from $$received_bytes ...

	.local act
	immed32 (act, PACKET_DROP_MASK)
	alu[act, packetInfo, and, act]

	.if (act == PACKET_PASS)
		br[pass#]
	.else
		br[drop#]
	.endif

	.endlocal // act

	.endlocal // resetStats

	.endlocal // shiftedTime

	.endlocal // rateLimit flowClassification

	.endlocal // connEntryAddress

	.endlocal // offsetToProtocolInfo

	.endlocal // chunkAddress

	.endlocal // totalLength

	.endlocal // packetInfo

pass#:
	; We passed
    immed32[dl_next_block, PASS_PACKET]
    br[end#]

drop#:
    immed32[dl_next_block, DROP_PACKET]
    br[end#]

end#:


#endm










#macro Counter()
.local input_port exception_code stats_addr
	DL_GetInputPort[input_port]
	immed[dl_next_block, 1]
//	DL_SetQueueNum[input_port]
	immed32[stats_addr, _COUNT_STATS_BLOCK]
	Count_IncrementPacketCounter[stats_addr]

.endlocal

	dwardIt()
#endm

#endif

















