// deletion.uc
// Greg Prier
// 6 Feb 2003

// macros for deleting stuff from the data structures

#include "signalHelpers.uc"

// clean the connection entry hash table.  Remove enough 
//  stuff to get it below the level specified in the 
//  defines.
// limit: INBOUND - current number of entries in the table
//        OUTBOUND - number of entries in the table after
//                   cleaning it
#macro cleanConnEntries (numOfUsedEntries, $currentTime_lo, $currentTime_hi)
	
	;; for each entry, check if it is too old
	.local $currentTime_lo $currentTime_hi

	; Read current time
	csr[read, $currentTime_lo, cycle_cnt], sig_done
	waitForFBI ()

	.local currentEntry
	immed32 (currentEntry, 0)

	// load the starting location of the table
	//  as the bucket address
	.local bucketAddress
	immed32 (bucketAddress, _CONN_TABLE_LOCATION)
			
	.local upperLimit
	immed32 (upperLimit, CONN_TABLE_SIZE)
	.while (currentEntry < 	upperLimit)
		
		.local $$connState $$peerIP $$localIP $$ports $$sent $$recv $$timeStamp_hi $$timeStamp_lo
		.xfer_order $$connState $$peerIP $$localIP $$ports $$sent $$recv $$timeStamp_hi $$timeStamp_lo
		
		sdram[read, $$connState, bucketAddress, 0, 4], sig_done
		waitForSdram()

		.local state
		immed32 (state, CONN_ENTRY_MASK)
		alu[state, state, and, $$connState]
		
		.if (state == CONN_ENTRY_UKNOWN)
			;; delete if older than DELETE_TRANS_CONNS_TIME
			
			
			
					




			;; convert the index into an address
	alu_shf[relativeBucketAddress, --, B, freeBucketIndex, <<2]
	.endw

	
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
		
	
// number of entries in the connection hash table.
//  this is chosen such that we use 25*10^6 B of memory
#define CONN_TABLE_SIZE 781250



	#define DELETE_TRANS_CONNS_TIME_HI 19
#define DELETE_TRANS_CONNS_TIME_LO 2275621376




	#define DELETE_GOOD_CONNS_TIME_HI 19
#define DELETE_GOOD_CONNS_TIME_LO 2275621376




#endm

#macro cleanFlowEntries (limit)

#endm
