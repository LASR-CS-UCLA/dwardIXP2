// connHash.uc
// Greg Prier
// Jan 2003

// has functions for handling accesses to the conn hash
//  table

#ifndef CONN_HASH_UC
#define CONN_HASH_UC

#include "DwardControlBlock.h"
#include "DwardImportVars.h"

/////////////////////////////////////////////////////////////////
//                                                             //
//                 Connection Hash Function                    //
//                                                             //
/////////////////////////////////////////////////////////////////

// Since macros are all put inline during preprocessing, there is no
//  really good reason to use the same hash function for the 
//  connections as for the flows.  Since they take a different 
//  numbers of bits we will need a separate one anyhow, so this is
//  it.

// hash function
//  calculate the hash of 96 bits.  Return two hash values.
// outResult1:  first hash value
// outResult2:  second hash value
// inVal1:		first input value
// inVal2:		second input value
// inVal3: 		third input value
#macro Hash96Bits(outResult1, outResult2, inVal1, inVal2, inVal3)

// need four trans regs to load and get the result
.local $hashVal0 $hashVal1 $hashVal2 $hashVal3
.xfer_order $hashVal0 $hashVal1 $hashVal2 $hashVal3

// load the hash multiplier.  this is the seed
// FIX ME: this should be moved outside so that we don't
//  have to load it each time.  Should do this once in 
//  the init stuff
// we use 48 bit hashing for the flow stuff and 64 bit here,
//  so doing this twice won't cause problems.  Probably best
//  to move it outside though, so we only do it once.
immed [$hashVal0, 0xaaaa]
csr[write, $hashVal0, hash_multiplier_64_lo], sig_done
waitForFBI()
csr[write, $hashVal0, hash_multiplier_64_hi], sig_done
waitForFBI()

// Load the values that we want to hash.
//  $hashVal0 gets the first 32 bits
//  $hashVal1 gets the next 32 bits
//  $hashVal2 gets the last 32 bits
//  I used to load $hashVal3 with 0.  I 
//  then once ran into a odd time inwhich
//  I got a outResult1 of 0.  Now I use
//  inVal1
alu[$hashVal0, --, B, inVal1]
alu[$hashVal1, --, B, inVal2]
alu[$hashVal2, --, B, inVal3]
alu[$hashVal3, --, B, inVal1]

// hash them
hash2_64[$hashVal0], sig_done
waitForFBI ()

// now, grab the low order bits for
//  the result.
alu[outResult1, --, B, $hashVal1]
alu[outResult2, --, B, $hashVal3]

.endlocal // $hashVal0 ....

#endm // end Hash


/////////////////////////////////////////////////////////////////
//                                                             //
//                Connection Table Lookup                      //
//                                                             //
/////////////////////////////////////////////////////////////////


// how many collisions are allowed before we bail and return
//  an error
#define MAX_CONN_HASH_THRESHOLD 10

// Look up a peer address, local address, and port combination.
//  return the quadword address in sdram where this entry is
//  is found.  This ISN'T the index into the array; it is a value
//  that can be passed directly to a read or write call.
// If the address isn't there then an error value is returned.
//  memAddress: the address of the entry in memory
//  outError: ERROR_OK if everything went fine and 
//            ERROR_NOT_FOUND if we didn't find the entry
//  peerIP:   core ip address
//  localIP:  INPUT:
//            subnet ip address
//            OUTPUT:
//            1 if we added this entry, 0 if we found it
//			  on error, return 0
//  ports:    INPUT:
//            the ports as follows (localPort | (peerPort << 16))
//            in other words, localPort is the low 16 bits,
//            peerPort is the high 16 bits.  big endian arch, 
//            so localPort should be least significant
//            because if comes afterward in the data structure
//            OUPTPUT:
//            The value of the state field
//  ipType:   used only for adding entries  One of the 
//            CONN_TYPE_* defines
#macro connLookup(memAddress, outError, peerIP, localIP, ports, ipType)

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
.local currTableIndex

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

Hash96Bits (hash1Value, hash2Value, peerIP, localIP, ports)

;; reduce the hash to fit the table size

;; first, mask the value to the needed number of bits
.local mask
immed32(mask, CONN_TABLE_SIZE_MASK)
alu[hash1Value, mask, and, hash1Value]
alu[hash2Value, mask, and, hash2Value]
.endlocal // mask

;; during testing I ran into a really odd problem.  At one
;;  point this ended up being zero.  I don't know if this
;;  was a random fluke or the result of sending 0 0 into
;;  the hashing algorithm.  Either way, this will fix it

.if (hash2Value == 0)
	alu[hash2Value, --, B, 1]
.endif

;; at this point hash1Value and hash2Values have valid
;;  indexes into the table

// load the first hash value as the first place to look
alu[currTableIndex, --, B, hash1Value]


// keep track of the number of collisions that we have 
//  encountered.  If this number increases about a certain
//  threshold then bail.
.local numberOfTrials
immed32 (numberOfTrials, MAX_CONN_HASH_THRESHOLD)

searchLoop#:

	// get the data associated with the current bucket
	
	// The currTableIndex refers to 32 byte entries in the 
	//  flow table.  Memory access and, therefore, addressing,
	//  is on 8 byte boundaries.  We need to multiply by 4 and
	//  add to the overall offset to find the spot in memory
	//  for this bucket
	alu_shf[relativeBucketAddress, --, B, currTableIndex, <<2]

	.local $$entryState $$entryPeerIP $$entryLocalIP $$entryPorts
	.xfer_order $$entryState $$entryPeerIP $$entryLocalIP $$entryPorts

	// read the key part of the bucket (16 bytes) into the registers
	.local startingLocation
	immed32 [startingLocation, _CONN_TABLE_LOCATION]
	sdram[read, $$entryState, startingLocation, relativeBucketAddress, 2], sig_done
	waitForSdram()
	.endlocal //startingLocation

	.local cstate 	//state of the connection (not entire field)
	// grab only the bits that we want
	immed32 (cstate, CONN_ENTRY_MASK)
	alu[cstate, cstate, and, $$entryState]

	.if (cstate == CONN_ENTRY_EMPTY)
		// we didn't find the entry so we can add it

		// if we don't already have a free bucket picked out
		//  use the current one
		.if (freeBucketIndex == 0xffffffff)
			alu[freeBucketIndex, --, B, currTableIndex]
		.endif

		br[addEntry#]
	.endif

	.if (cstate == CONN_ENTRY_DELETED)
		;; grab the first free entry in the chain, 
		;;  not the last
		.if (freeBucketIndex == 0xffffffff)
			;; save this bucket as free
			alu[freeBucketIndex, --, B, currTableIndex]
		.endif
	.else
		;; figure out if this is the entry to we are looking for

		.if ($$entryPeerIP == peerIP) && ($$entryLocalIP == localIP) && ($$entryPorts == ports)
			;; we have found it

			;; record this for sending out
			;;  yes, this is overloaded
			alu[ports, --, B, $$entryState]
			
			;; record that we found this entry
			;;  Yes, this is overloaded like heck
			alu[localIP, --, B, 0]
			br[foundValidEntry#]
		.endif

	.endif

	.endlocal //state

	;; haven't found it, so keep looking
	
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
		
		;; a bit of a stretch
		alu[localIP, --, B, 0]

		br[endmacroTableLookup#]
	.endif

	// if we get here we have collided on the wrong entry.
	//  We have to go to the next entry in the hash chain

	// decrease the trial counter
	.local temp
	alu[temp, numberOfTrials, -, 1]
	alu[numberOfTrials, --, B, temp]
	.endlocal //temp

	// calculate the next bucket by adding currTableIndex and hash2 and 
	//  then taking the bits that we need
	alu[currTableIndex, currTableIndex, +, hash2Value]

	;; mask the value to the needed number of bits
	.local mask
	immed32(mask, CONN_TABLE_SIZE_MASK)
	alu[currTableIndex, mask, and, currTableIndex]
	.endlocal // mask
	
	// start the search at the next bucket
	br[searchLoop#]


// FIX ME: add debugging code to record if we have hit the max
// number of trials.  put this in scratch.



.endlocal //$$entryState

.endlocal // numberOfTrials

.endlocal //hash1Value hash2Value


// add an entry into the table
addEntry#:
	;; at this point, freeBucketIndex has the index
	;;  that we are going to use.  Since this could
	;;  be different from the currTableIndex (and 
	;;  everything else), we need to recalculate
	;;  this info

	;; convert the index into an address
	alu_shf[relativeBucketAddress, --, B, freeBucketIndex, <<2]

	.endlocal // freeBucketIndex
	.endlocal // currTableIndex

	.local $$entryState $$entryPeerIP $$entryLocalIP $$entryPorts $$packetsSent $$packetsRecv $$timeStamp_hi $$timeStamp_lo
	.xfer_order $$entryState $$entryPeerIP $$entryLocalIP $$entryPorts $$packetsSent $$packetsRecv $$timeStamp_hi $$timeStamp_lo

	alu[$$entryPeerIP, --, B, peerIP]
	alu[$$entryLocalIP, --, B, localIP]
	alu[$$entryPorts, --, B, ports]

	;; start the connection out as an unknown at this point
	;;  load the correct CONN_TYPE_*
	;; full field is CONN_ENTRY_UNKNOWN | ipType
	.local st
	immed32 (st, CONN_ENTRY_UNKNOWN)
	alu[$$entryState, st, or, ipType]
	
	// save this value for output as well
	alu[ports, st, or, ipType]		
	.endlocal // st

	alu[$$packetsSent, --, B, 0]
	alu[$$packetsRecv, --, B, 0]

	// get the current time
	.local $currentTime_lo, $currentTime_hi
	.xfer_order $currentTime_lo, $currentTime_hi

	; Read current time
	csr[read, $currentTime_lo, cycle_cnt], sig_done
	waitForFBI ()
	alu[$$timeStamp_lo, --, B, $currentTime_lo]
	alu[$$timeStamp_hi, --, B, $currentTime_hi]

	.endlocal //$currentTime_lo ....

	;; write this out to memory
	.local startingLocation
	immed32 [startingLocation, _CONN_TABLE_LOCATION]
	sdram[write, $$entryState, startingLocation, relativeBucketAddress, 4], sig_done
	waitForSdram()
	.endlocal //startingLocation

	.endlocal //$$entryState ....

	;; record that we had to added this entry
	alu[localIP, --, B, 1]

	;; update the count of the number of used entries
	.local startingLocation
	immed32 (startingLocation, _SCRATCH_STORAGE_AREA_LOCATION)

	downNumOfEntries ()

	scratch[incr, --, startingLocation, 3, 1]

	upNumOfEntries ()

	.endlocal //startingLocation
	
foundValidEntry#:

	;; relative bucket address has the address that we 
	;; need, which is added to the start of the flow
	;;  table and returned

	.local startingLocation
	immed32 [startingLocation, _CONN_TABLE_LOCATION]
	alu[memAddress, startingLocation, +, relativeBucketAddress]
	.endlocal //startingLocation

.endlocal // relativeBucketAddress



endmacroTableLookup#:

#endm //connLookup  



#endif // CONN_HASH_UC