// deletion.uc
// Greg Prier
// 6 Feb 2003

// macros for deleting stuff from the data structures

#include "signalHelpers.uc"

#include "DwardControlBlock.h"
#include "DwardImportVars.h"

#include "flowHash.uc"

// clean the connection entry hash table.  Remove enough 
//  stuff to get it below the level specified in the 
//  defines.
// limit: INBOUND - current number of entries in the table
//        OUTBOUND - number of entries in the table after
//                   cleaning it
#macro cleanConnEntries (numOfUsedEntries, $currentTime_lo, $currentTime_hi)
	
	;; we need to use three passes to remove as much as possible
	;;  remove different things on each pass
	.local pass
	alu[pass, --, B, 0]

	.while (pass < 3) && (numOfUsedEntries > entriesThresh)

	.local currentEntry
	immed32 (currentEntry, 0)

	// load the starting location of the table
	//  as the bucket address
	.local bucketAddress
	immed32 (bucketAddress, _CONN_TABLE_LOCATION)

	.local entriesThresh
	immed32 (entriesThresh, CONN_TABLE_STOP_CLEANING_THRESH)
					
	.local upperLimit
	immed32 (upperLimit, CONN_TABLE_SIZE)

	.while (currentEntry < 	upperLimit) && (numOfUsedEntries > entriesThresh)

		;; register allocation trick.  We need the first two throughout this
		;;  macro and need the other only through the time check below.  We 
		;;  use two locals but make sure they are all contiguous.  We then
		;;  endlocal the second set, keeping the first set contiguous for use
		;;  later on.				
		.local $$connState $$peerIP
		.local $$localIP $$ports $$sent $$recv $$timeStamp_hi $$timeStamp_lo
		.xfer_order $$connState $$peerIP $$localIP $$ports $$sent $$recv $$timeStamp_hi $$timeStamp_lo
		
		sdram[read, $$connState, bucketAddress, 0, 4], sig_done
		waitForSdram()

		.local entryTime_hi entryTime_lo

		.local state
		immed32 (state, CONN_ENTRY_MASK)
		alu[state, state, and, $$connState]
	
		.if (pass == 0)
			;; delete if too old	
			.if (state == CONN_ENTRY_UNKNOWN)
				;; delete if older than DELETE_TRANS_CONNS_TIME
				immed32 (entryTime_lo, DELETE_TRANS_CONNS_TIME_LO)
				immed32 (entryTime_hi, DELETE_TRANS_CONNS_TIME_HI)
			.elif (state == CONN_ENTRY_BAD)
				;; delete if older than DELETE_GOOD_CONNS_TIME
				immed32 (entryTime_lo, DELETE_GOOD_CONNS_TIME_LO)
				immed32 (entryTime_hi, DELETE_GOOD_CONNS_TIME_HI)
			.else
				;; might not used
				;; must be good, so don't do anything to it
				br[connLeaveIt#]
			.endif
		.elif (pass == 1)
			;; delete all bad connections
			.if (state == CONN_ENTRY_BAD)
				br[connRemoveIt#]
			.else
				br[connLeaveIt#]
			.endif
		.elif (pass == 2)
			;; delete all unknown connections
			.if (state == CONN_ENTRY_UNKNOWN)
				br[connRemoveIt#]
			.else
				br[connLeaveIt#]
			.endif		
		.endif

		;; add in the time that we read, so that we can 
		;;  compare the result against the current time
		alu[entryTime_lo, entryTime_lo, +, $$timeStamp_lo]
		alu[entryTime_hi, entryTime_hi, +carry, $$timeStamp_hi]

		.if ($currentTime_hi > entryTime_hi)
			;; The entry isn't old enough
			br[connLeaveIt#]
		.elif ($currentTime_hi < entryTime_hi)
			;; Entry is old so remove it
			br[connRemoveIt#]
		.else
			;; equal, so check lo bits
			;; this is unneeded in the current implementation
			;;  because DELETE_TRANS_CONNS_TIME is > 17 s
			;;  and therefore the difference will show in the
			;;  high bits.  We put it in anyhow for completeness
			.if ($currentTime_lo > entryTime_lo)
				;; The entry isn't old enough
				br[connLeaveIt#]
			.elif ($currentTime_lo < entryTime_lo)
				;; Entry is old so remove it
				br[connRemoveIt#]
			.else
				;; they are equal, which should never happen,
				;;  but if it does leave it
				br[connLeaveIt#]
			.endif
		.endif // time check

		.endlocal // state
		.endlocal // entryTime_hi ...

		.endlocal // $$localIP ports.....

connRemoveIt#:
		;; record that we are deleting this entry
		alu[numOfUsedEntries, numOfUsedEntries, -, 1]

		;; lookup the flow entry for this connection.  We need
		;;  to reduce the per protocol connection stats
		.local flowTableEntriesAddress

		.local offsetToProtocolInfo

		.local addressToLock

		.local outError lookupAddress flowTableEntryIndex

		alu[lookupAddress, --, B, $$peerIP]

		tableLookupNoAdd (flowTableEntryIndex, outError, lookupAddress)

		.if (outError != ERROR_OK)
			;; we shouldn't get an error because the entry
			;;  should already exist.  Flows are added
			;;  before connections and we are working in 
			;;  the reverse here.  If we do get an error
			;;  spin forever so that it will get noticed
			.while (1)
			.endw
		.endif

		;; now, we have the index of the entry in the flow 
		;;  entries data structure.  We need to read
		;;  these values into registers

		immed32[flowTableEntriesAddress, _FLOW_TABLE_ENTRIES_LOCATION]
		alu_shf[flowTableEntriesAddress, flowTableEntriesAddress, +, flowTableEntryIndex, <<4]

		.endlocal // outError ...
		
		;; figure out the offset to the correct protocol
		;;  fields
		.local IPtype
		immed32 (IPtype, CONN_TYPE_MASK)
		alu[IPtype, IPtype, and, $$connState]

		.if (IPtype == CONN_TYPE_TCP)
			immed32[offsetToProtocolInfo, 3]
		.elif (IPtype == CONN_TYPE_UDP)
			immed32[offsetToProtocolInfo, 5]
		.elif (IPtype == CONN_TYPE_ICMP)
			immed32[offsetToProtocolInfo, 7]
		.else // CONN_TYPE_OTHER
			immed32[offsetToProtocolInfo, 9]
		.endif
		
		.endlocal // IPtype


		;; lock the data structure
		;;  we don't have to do it before because these 
		;;  are all reads.  We are now getting ready to
		;;  change stuff
		
//		.local addressToLock
		alu[addressToLock, --, B, $$peerIP]

		lockIP (addressToLock)

//		.endlocal //addressToLock

		;; now in a critical section

		.local $$conns $$junk
		.xfer_order $$conns $$junk

		sdram[read, $$conns, flowTableEntriesAddress, offsetToProtocolInfo, 1], sig_done
		waitForSdram()

		;; decrement is by 1 because have one less connection
		alu[$$conns, $$conns, -, 1]

		;; write it back out
		sdram[write, $$conns, flowTableEntriesAddress, offsetToProtocolInfo, 1], sig_done
		waitForSdram()
	
		immed32 ($$connState, CONN_ENTRY_DELETED)
		;; reset to zero for completeness.  Doesn't matter
		immed32 ($$peerIP, 0)

		;; write out only the state info
		sdram[write, $$connState, bucketAddress, 0, 1], sig_done
		waitForSdram()		

		;; unlock this ip
		unlockIP (addressToLock);
				
		;; end of critical section	

		.endlocal // conns ...

		.endlocal //addressToLock

		.endlocal // offsetToProtocolInfo

		.endlocal // flowTableEntrieAddress

connLeaveIt#:
		;; advance to the next entry
		
		;; each connection entry is 32 bytes, doing 8 bytes 
		;;  reads, so advance by 4
		alu[bucketAddress, bucketAddress, +, 4]

		;; for loop counter
		alu[currentEntry, currentEntry, +, 1]

		.endlocal // $$connState ...

	.endw

		
	.endlocal // upperLimit

	.endlocal // entriesThresh
	
	.endlocal // bucketAddress
	
	.endlocal // currentEntry

	// move to the next pass
	alu[pass, pass, +, 1]
	
	.endw // pass < 3

	.endlocal // pass		
#endm


//////////////////////////////////////////////////////

#macro cleanFlowEntries (numOfEntries, $currentTime_lo, $currentTime_hi)

	.local age_hi age_lo
	immed32 (age_hi, FLOW_INACTIVE_INTERVAL_HI)
	immed32 (age_lo, FLOW_INACTIVE_INTERVAL_LO)

	.local deletingThresh
	immed32 (deletingThresh, FLOW_TABLE_STOP_CLEANING_THRESH)

	.while (numOfEntries < deletingThresh)

	.local currentEntry
	immed32 (currentEntry, 0)

	// load the starting location of the table
	//  as the bucket address
	.local bucketAddress
	immed32 (bucketAddress, _FLOW_TABLE_ENTRIES_LOCATION)

	.local entriesThresh
	immed32 (entriesThresh, FLOW_TABLE_STOP_CLEANING_THRESH)

	.local upperLimit
	immed32 (upperLimit, FLOW_ENTRIES_NUMBER_OF_ENTRIES)

	.while (currentEntry < 	upperLimit) && (numOfUsedEntries > entriesThresh)

		.local workingAddress

		;; register allocation trick.  We need the first two throughout this
		;;  macro and need the other only through the time check below.  We 
		;;  use two locals but make sure they are all contiguous.  We then
		;;  endlocal the second set, keeping the first set contiguous for use
		;;  later on.				
		.local $$timeToBeat_lo $$timeToBeat_hi 
		.local $$rl $$fc $$d28 $$d29 $$d30 $$flowAddress
		.xfer_order $$timeToBeat_lo $$timeToBeat_hi $$rl $$fc $$d28 $$d29 $$d30 $$flowAddress
		
		sdram[read, $$timeToBeat_lo, bucketAddress, 12, 4], sig_done
		waitForSdram()

		;; if flowAddress is zero this is empty so skip it
		.if ($$flowAddress == 0)
			br[flowLeaveIt#]
		.endif

		alu[workingAddress, --, B, $$flowAddress]

		.endlocal // $$rl ...

		.local entryTime_hi entryTime_lo

		;; add in the age and check to see if this has
		;;  expired.
		alu[entryTime_lo, age_lo, +, $$timeToBeat_lo]
		alu[entryTime_hi, age_hi, +carry, $$timeToBeat_hi]

		.if ($currentTime_hi > entryTime_hi)
			;; The entry isn't old enough
			br[flowLeaveIt#]
		.elif ($currentTime_hi < entryTime_hi)
			;; Entry is old so remove it
			br[flowRemoveIt#]
		.else
			;; equal, so check lo bits
			;; this is unneeded in the current implementation
			;;  because DELETE_TRANS_CONNS_TIME is > 17 s
			;;  and therefore the difference will show in the
			;;  high bits.  We put it in anyhow for completeness
			.if ($currentTime_lo > entryTime_lo)
				;; The entry isn't old enough
				br[flowLeaveIt#]
			.elif ($currentTime_lo < entryTime_lo)
				;; Entry is old so remove it
				br[flowRemoveIt#]
			.else
				;; they are equal, which should never happen,
				;;  but if it does leave it
				br[flowLeaveIt#]
			.endif
		.endif // time check

		.endlocal // entryTime_hi ...

		.endlocal // $$timeToBeat ...

flowRemoveIt#:

		;; it is possible that we caught the entry when
		;;  when it was being added.  This is bad b/c
		;;  it could be in an inconsitent state.  Instead
		;;  of rereading all of the data, if this happens
		;;  we let it go this time

		.local mutexState

		checkAndLockIP (mutexState, workingAddress)

		.if (mutexState == MUTEX_WAS_LOCKED)
			br[flowLeaveIt#]
		.endif

		.endlocal // mutexState

		;; begin critical section
		
		;; remove the value from the sram area

		;; we are currently using a one to one mapping.
		;;  translate the current index into an sram address
  		.local sramAddress
		immed32 (sramAddress, _FLOW_TABLE_STARTING_LOCATION)

		;; each entry is eight bytes long, so multiply by 2
		alu[sramAddress, sramAddress, +, currentEntry, <<1]

		.local $bAddr $bState
		immed32 ($bAddr, 0)
		immed32 ($bState, BUCKET_STATE_DELETED)

		sram[write, $bAddr, sramAddress, 0, 2], sig_done
		waitForSram()

		.endlocal // $bAddr
		.endlocal // sramAddress


		;; remove from sdram....

		;; unlock...


		we are done????????




		.local errorVal
		tableLookupRemoveSRAM(errorVal, workingAddress)

		.if (errorVal == ERROR_NOT_FOUND)
			;; we have problems :)
			unlockIP (workingAddress)
			br[flowLeaveIt#]
		.endif

		.endlocal // errorVal

		;; remove the value from the sdram area




		;; lookup the flow entry for this connection.  We need
		;;  to reduce the per protocol connection stats
		.local flowTableEntriesAddress

		.local offsetToProtocolInfo

		.local addressToLock

		.local outError lookupAddress flowTableEntryIndex

		alu[lookupAddress, --, B, $$peerIP]

		tableLookupNoAdd (flowTableEntryIndex, outError, lookupAddress)

		.if (outError != ERROR_OK)
			;; we shouldn't get an error because the entry
			;;  should already exist.  Flows are added
			;;  before connections and we are working in 
			;;  the reverse here.  If we do get an error
			;;  spin forever so that it will get noticed
			.while (1)
			.endw
		.endif

		;; now, we have the index of the entry in the flow 
		;;  entries data structure.  We need to read
		;;  these values into registers

		immed32[flowTableEntriesAddress, _FLOW_TABLE_ENTRIES_LOCATION]
		alu_shf[flowTableEntriesAddress, flowTableEntriesAddress, +, flowTableEntryIndex, <<4]

		.endlocal // outError ...
		
		;; figure out the offset to the correct protocol
		;;  fields
		.local IPtype
		immed32 (IPtype, CONN_TYPE_MASK)
		alu[IPtype, IPtype, and, $$connState]

		.if (IPtype == CONN_TYPE_TCP)
			immed32[offsetToProtocolInfo, 3]
		.elif (IPtype == CONN_TYPE_UDP)
			immed32[offsetToProtocolInfo, 5]
		.elif (IPtype == CONN_TYPE_ICMP)
			immed32[offsetToProtocolInfo, 7]
		.else // CONN_TYPE_OTHER
			immed32[offsetToProtocolInfo, 9]
		.endif
		
		.endlocal // IPtype


		;; lock the data structure
		;;  we don't have to do it before because these 
		;;  are all reads.  We are now getting ready to
		;;  change stuff
		
//		.local addressToLock
		alu[addressToLock, --, B, $$peerIP]

		lockIP (addressToLock)

//		.endlocal //addressToLock

		;; now in a critical section

		.local $$conns $$junk
		.xfer_order $$conns $$junk

		sdram[read, $$conns, flowTableEntriesAddress, offsetToProtocolInfo, 1], sig_done
		waitForSdram()

		;; decrement is by 1 because have one less connection
		alu[$$conns, $$conns, -, 1]

		;; write it back out
		sdram[write, $$conns, flowTableEntriesAddress, offsetToProtocolInfo, 1], sig_done
		waitForSdram()
	
		immed32 ($$connState, CONN_ENTRY_DELETED)
		;; reset to zero for completeness.  Doesn't matter
		immed32 ($$peerIP, 0)

		;; write out only the state info
		sdram[write, $$connState, bucketAddress, 0, 1], sig_done
		waitForSdram()		

		;; unlock this ip
		unlockIP (addressToLock);
				
		;; end of critical section	

		;; record that we are deleting this entry
		alu[numOfUsedEntries, numOfUsedEntries, -, 1]


		.endlocal // conns ...

		.endlocal //addressToLock

		.endlocal // offsetToProtocolInfo

		.endlocal // flowTableEntrieAddress

connLeaveIt#:
		;; advance to the next entry
		
		;; each connection entry is 32 bytes, doing 8 bytes 
		;;  reads, so advance by 4
		alu[bucketAddress, bucketAddress, +, 4]

		;; for loop counter
		alu[currentEntry, currentEntry, +, 1]

		.endlocal // $$connState ...

	.endw

	// move to the next pass
	alu[pass, pass, +, 1]
	
	.endw // pass < 3
		
	.endlocal // upperLimit

	.endlocal // entriesThresh
	
	.endlocal // pass

	.endlocal // bucketAddress
	
	.endlocal // currentEntry




	/ How long a flow remains inactive before we delete it
#define FLOW_INACTIVE_INTERVAL_HI 19
#define FLOW_INACTIVE_INTERVAL_LO 2275621376





#endm
