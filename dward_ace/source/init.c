/** INTEL CORPORATION PROPRIETARY INFORMATION
**      This software is supplied under the terms of a license agreement or
**      nondisclosure agreement with Intel Corporation and may not be copied
**      or disclosed except in accordance with the terms of that agreement.
**              Copyright (C) 2000 Intel Corporation. All rights Reserved.
*/
 
/*********************************************************************/

#include <stdlib.h>
#include <string.h>

/*********************************************************************/

#include "DwardMicroAce.h"
/*********************************************************************/

ix_error
ix_init(int argc, char **argv, ix_ace **acep)
{
  
  myAce *thisAce;

  char temp[17];

  ix_time then[1];

  /* Allocate an ace structure */

  ECK(AllocateAce(argc, argv, &thisAce));

  /* Parse the options */

  ECK(ParseOptions(argc, argv, thisAce));

  /* Initialize the ace */

  ECK(ix_ace_init(thisAce->base, thisAce->name));
  ECK(ix_event_init(thisAce->tick->base));

  /* Set a timestamp value to represent an elapsed time of a specified
     number of seconds and nanoseconds */
  // ECK(ix_time_set(thisAce->tick->period, 0 , 666666666));

  // ECK(ix_time_set(thisAce->tick->period, 2, 0));
  ECK(ix_time_set(thisAce->tick->period, 
		  PRINT_INTERVAL_SECONDS, PRINT_INTERVAL_NANOSECONDS));
 
  
  /* Initialize the microace portion */

  ECK(MicroAceInit(thisAce));
  /* Register a callback function for an event */
  /* The specified callback function is called when the event is
     triggered */
  thisAce->tick->acep = thisAce;
  ECK(ix_event_call(thisAce->tick->base, my_tick));

  /* Acquire an exact current timestamp value from the hardware
     clock */
  ECK(ix_time_real(then));

  /* Adds a specified number of seconds to a time */
  /* The time structures need not be distinct. You can add seconds to
     a time and store the results in the same structure */
 
  ECK(ix_time_add_secs(then, then, 10));
  
  /* Schedule an event to be triggered at a specified time */
  ECK(ix_event_schedule(thisAce->base->cap, thisAce->tick->base, then)); 


  /* Set the ace pointer */
    *acep = thisAce->base;

  return 0;

}

ix_error ix_fini(int argc, char **argv, ix_ace *acep)
{

  myAce *thisAce;
  thisAce = (myAce *)acep;
 
  /* MicroACE makes a call to unregister from the resource Manager */
  ECK(RmUnRegister(thisAce->tag));

 
  /* Close communications with the resource mgr */
  ECK(RmTerm() );
  /* CHECK IF THIS IS CORRECT */
  ECK(ix_ace_fini(thisAce->base));
  return 0;
}
 
/*********************************************************************/

ix_error AllocateAce(int argc, char** argv, myAce** thisAce)
{

  size_t                  size;

  /* Allocate the ace structure */

  size = sizeof *thisAce;

  if ((*thisAce = (myAce *) calloc(1, sizeof (myAce))) == NULL)
    return IX_ERROR_NEW(IX_ERROR_LEVEL_LOCAL, IX_ERROR_OOM, 0, "Unable to allocate ace structure");

  strcpy((*thisAce)->name,argv[1]);
  return 0;

}

/*********************************************************************/

ix_error ParseOptions(int argc, char **argv, myAce* thisAce)
{

  int  i;

  if (argc < 3)
    {
      fprintf(stderr,"too few arguments - need meMask\n");
      return IX_ERROR_NEW(IX_ERROR_LEVEL_LOCAL,IX_ERROR_OOM, 0, 
			  "Too few arguments on command line");
    }

  /* This is the bit mask of microengines that the ace runs on. This
     is used when symbols need to be patched for this microace
  */

  thisAce->meMask = atoi(argv[2]);
    /* Set up some arbitrary default values */

  thisAce->verbose = 0;
  //  thisAce->sendOverTarget = 1;
  thisAce->loopPacket = 1;
  thisAce->outputPort = 2;
  strcpy(thisAce->blockName, "COUNT");

  /* Start from argv[2] */

  for (i = 3; i < argc; i++)
    {

      if (!strcmp("-v",argv[i]))
        thisAce->verbose = 1;

      if (!strcmp("-?",argv[i]))
        return PrintOptions();

      if (!strcmp("-port",argv[i]))
	{
          if (++i >= argc)
            return PrintOptions();
          thisAce->outputPort = atoi(argv[i]);
          continue;
        }

      if (!strcmp("-loop",argv[i]))
        thisAce->loopPacket = 1;

      if (!strcmp("-blockname",argv[i]))
        {
          if (++i >= argc)
            return PrintOptions();
          strcpy(thisAce->blockName, argv[i]);
          continue;
        }

      if (!strcmp("-target",argv[i]))
        thisAce->sendOverTarget = 1;
	    }

  return 0;

}

/*********************************************************************/

ix_error PrintOptions(void)
{

  fprintf(stderr,"Commandline Options for this ace are -- \n");
  fprintf(stderr,"-v:\t\t\t Verbose\n");
  fprintf(stderr,"-?:\t\t\t Print these options\n");
  fprintf(stderr,"-port <port number>:\t\t\t output port for outgoing pkts\n");
  fprintf(stderr,"-blockname <block name>:\t\t\t microblock name for this ace\n");
  fprintf(stderr,"-loop:\t\t\t Loop packets back to ingress\n");
  fprintf(stderr,"-target:\t\t\t Send packets to target\n");

  return IX_ERROR_RANGE;

}

/*********************************************************************/

ix_error MicroAceInit(myAce *thisAce)
{

  
  /* In the final running system, _COUNT_STATS_BLOCK will have a value
     obtained from my ACE by allocating scratch memory from the
     Resource Manager */
  /* In Counting ACE SA part, need to do couple of things */
  LOG("In MicroAceInit()");

  /* Initialize the resource manager */

  ECK(RmInit());

  /* Now register an exception packet handler with the resource manager */

  /* In this first-cut, we actually do not need to handle exception
     packets */
  /* But this call RmRegister is still needed because microACE's
     initialization Function ix_init calls this function to register
     itself with Resource Manager */
  ECK(RmRegister(&thisAce->tag, thisAce->blockName, thisAce->base, \
                 ExceptionHandler, thisAce, thisAce->meMask));

  LOG("tag allocated is %d, microblock name is %s, meMask is %x\n", \
      thisAce->tag, thisAce->blockName, thisAce->meMask);

  /*

IMPORTANT NOTE:

     Here is where is you would patch all your imported variables
     It must be done in the init() of the ace because when the init
     completes the microace application will assume that all symbols
     have been patched and will download the microcode

  */


  /*****************************************************************
   *    Sanity Checks
   *****************************************************************/
  
  if (sizeof (flowTableEntries_t) != FLOW_ENTRY_SIZE)
    {
      fprintf (stderr, "Iieeee!  flow entry defs are not the same"
	       " size!\n");
    }

  /*****************************************************************
   *    patch count symbols
   *****************************************************************/

  /*
   * we have to cast arg 3 because it is a structure, not the general
   * char ** that we need.
   */
  allocAndPatch (thisAce, RM_SCRATCH, (char**)&stats, 
		 COUNT_MAX_NUM_INTERFACES * sizeof(stats_t),
		 COUNT_STATS_BLOCK_STR);

   /**************************************************************
    *
    *  Set up non count stuff
    *
    **************************************************************/

   allocAndPatch (thisAce, RM_SCRATCH, (char **)&scratchStorageArea,
		  sizeof (scratchStorageArea_t),
		  _SCRATCH_STORAGE_AREA_LOCATION_STR);

   allocAndPatch(thisAce, RM_SRAM, (char**)&flowTableMemoryArea,
		 FLOW_TABLE_NUMBER_OF_BUCKETS * FLOW_TABLE_SIZE_OF_BUCKET,
		 FLOW_TABLE_STARTING_LOCATION_STR);

   allocAndPatch(thisAce, RM_SDRAM, (char **)&flowTableEntries,
		 FLOW_ENTRY_SIZE * FLOW_ENTRIES_NUMBER_OF_ENTRIES,
		 _FLOW_TABLE_ENTRIES_LOCATION_STR);
   /* 
    * Set up the flow table to its initial configuration
    * As far as I can tell there should be no problem with doing this
    * after the variable has been patched.  The microengines should not
    * have been loaded at this point.
    */
   initFlowTableEntries ();

   initFlowTable ();

   allocAndPatch(thisAce, RM_SDRAM, (char **)&connectionEntries,
		 CONN_ENTRY_SIZE * CONN_TABLE_SIZE,
		 _CONN_TABLE_LOCATION_STR);

   initConnTable ();

   /*
    * initialize the lock to unlocked.
    */
   scratchStorageArea->currIPLock1 = 0;
   scratchStorageArea->currIPLock2 = 0;
   scratchStorageArea->lock = 0;
   scratchStorageArea->numEntriesLock = 0;

   /*
    * for data collection
    */
   scratchStorageArea->goodPassed = 0;
   scratchStorageArea->goodDropped = 0;
   scratchStorageArea->badPassed = 0;
   scratchStorageArea->badDropped = 0;

   scratchStorageArea->tracked_deleted = 0;
   scratchStorageArea->connection_misses = 0;
   scratchStorageArea->fullDeletionRuns = 0;
   scratchStorageArea->totalNumberDeletions = 0;
   
   
   return 0;
}



ix_error
allocAndPatch (myAce * thisAce,
	       RmMemoryType memoryType,
	       char ** placeToPutIt,
	       int size,
	       char * variableName)
{

  uint32_t offset;
  int meNum,i, meCount=0;
  RmImportedSymbol linkerVar;
  int mask;			/* which processors this microace
				   is on
				 */

  fprintf (stderr, "Debug: name to patch is %s.\n", variableName);

  //  fprintf (stderr, "Debug***: memoryType is %d.\n", memoryType);

  /**************************************************************
   *
   *  Get memory
   *
   **************************************************************/
  
  /*
   * Get the memory from the resource manager
   */ 
  ECK(RmMalloc(memoryType, (unsigned char **)placeToPutIt, size));

  printf ("\t\t memory handle is %u.\n", *placeToPutIt);

  /**************************************************************
   *
   *  Patch the variables
   *
   **************************************************************/
  
  /* Get the physical offset in words for the memory allocated */
  /* 
   * The function returns the offset in physical memory for the start
   * of a buffer allocated by RmMalloc(). The offset returned is
   * dependent on the type of memory.	This function is useful
   * because microcode only knows physical offsets So, if a data
   * structure needs to be allocated and the pointer for it stored in
   * the control block, then it needs to be a physical offset.
   *
   * offset is where this data ends up.
   */
  ECK(RmGetPhysOffset(memoryType, 
		      (unsigned char *)*placeToPutIt,
		      &offset));
   
   /* Provide an array of imported variables to be patched on the
      microcode. MicroACEs use this call to specify which imported
      variables should be patched with what values. The call also
      specifies the uengine number because the value may be different
      for different microengines */

   /*
    * Patch the variable into the resource manager
    */
       
   /* Count how many MEs we are loaded on */
  
  /*
   * Changed by greg.  Originally they changed the global structure
   * thisAce->mask.  Thus, this function worked the first time it
   * was called but not each time after.  I don't know why they did
   * this.  Laziness and mistake come to mind. I hope that they don't
   * rely on this mask being zero in the future.  Seems like they 
   * shouldn't, though.  For now we will do the changes locally instead
   * of globally and hope that this works.
   */
  mask = thisAce->meMask;

   for(meNum =0;mask;(mask) >>=1){
	if(mask & 1){
	  ++meCount;
	}
   }
   for (meNum=0; meNum <meCount; meNum++){
	linkerVar.meNumber=meNum;
	strcpy(linkerVar.name,	variableName);
	linkerVar.value=offset;
	printf("\t Patching symbol:ME %d , name = %s, value= 0x%x type = %u\n", 
	       linkerVar.meNumber, linkerVar.name, linkerVar.value, 
	       memoryType);
	ECK(RmUengPatchSymbols(linkerVar.meNumber, &linkerVar, 1));
   }

  return 0;


}

void 
initFlowTableEntries ()
{
  int curr;

  for (curr = 0; curr < (FLOW_ENTRIES_NUMBER_OF_ENTRIES - 1); curr++)
    {
      // set the next pointer to the next entry in the table
      flowTableEntries[curr].received_from = (unsigned) curr + (unsigned) 1;
      flowTableEntries[curr].flowAddress = 0;
    }

  // we need to set the null value
  flowTableEntries[curr].received_from = FLOW_ENTRIES_LIST_END;

  scratchStorageArea->flowEntriesFreeListHead = 0;
  scratchStorageArea->flowEntriesNumberOfEntriesUsed = 0;
  scratchStorageArea->flowCleanEntries = 0;
}

void
initFlowTable (void)
{
  int curr;

  for (curr = 0; curr < FLOW_TABLE_NUMBER_OF_BUCKETS; curr++)
    {
      // set both fields to zero
      flowTableMemoryArea[curr].address = 0;
      flowTableMemoryArea[curr].info = 0;
    }
  
}

void
initConnTable (void)
{
  int curr;

  for (curr = 0; curr < CONN_TABLE_SIZE; curr++)
    {
      // set state to deleted, 
      //   we could set to empty, but we want the
      //   table to reach steady state for testing
      //   purposes
      connectionEntries[curr].state = CONN_ENTRY_DELETED;
    }

  scratchStorageArea->connNumberOfEntriesUsed = 0;
  scratchStorageArea->connCleanEntries = 0;

}

char *
intIPtoDotIP (uint32_t intIP, char * dotIP)
{  
  char * ipCast;
  uint32_t vals[4];
  uint32_t netIntIP;
  
  //  netIntIP = htonl (intIP);     /* the intIP is in the host byte order.  We 
  /*                               are going to pull the parts out in 
                                   big-endian order so we need to convert it
                                   to network byte order (which is always big
                                   endian).
                                 */
  // ipCast = (char * ) &netIntIP;
  
  vals[0] = 0xff & (intIP >> 24);
  vals[1] = 0xff & (intIP >> 16);
  vals[2] = 0xff & (intIP >> 8);
  vals[3] = 0xff & (intIP >> 0);

  /*
   * use snprintf so that we don't overwrite the memory area.  16 should be
   * all the room that is needed for an IPv4 dot delimited address including 
   * the null term.  If the conversion routines above goof this will keep us
   * from seg faulting
   */
  snprintf (dotIP, 16, "%u.%u.%u.%u", vals[0], vals[1], vals[2], vals[3]);

  return (dotIP);

}


ix_error
my_tick(ix_event *bev)
{
  ix_error err;
  my_event *ev;
  myAce *acep;
  ix_time curr[1];
  ix_time then[1];
  int less, i, sum=0;

				/* a bit string to track which flow
				   entries are used and which are
				   currently free.  1 means used,
				   0 means free.
				 */
  int freeList[FLOW_ENTRIES_NUMBER_OF_ENTRIES];

  unsigned int currEntry;	/* entry we are currently working on */

  char ipAddress[16];		/* ip address in string form */
  char ipAddress1[16];

  ev = (my_event *)bev;
  acep = ev->acep;

  /*
   * print out the flow entries data structure
   * we will only print the data that is valid
   * not the free list
   */

  printf ("-----FLOWS-------------------------\n");
  printf ("DON'T TRUST ANY OF THIS!  IT IS MISLEADING!\n");

  /*
   * a flowAddress field of zero means an empty entry
   */
  for (i = 0; i < FLOW_ENTRIES_NUMBER_OF_ENTRIES; i++)
    {
      if (flowTableEntries[i].flowAddress != 0)
	{	  
	  /* it is used */
	  /* find the string form of the ip so that we can print it
	   * out
	   */
	  intIPtoDotIP (flowTableEntries[i].flowAddress, ipAddress);
	  //	  printf ( "%s\n", ipAddress);

          printf ( 
                   "%d %16s Recv pkts   Recv byts   Snt pkts "
                   "    Snt byts   (IPhdr + proto)\n", i, ipAddress);
	  printf ( "%s %12d %12d %12d %12d\n", 
		   "General:  ",
		   flowTableEntries[i].received_from,
		   flowTableEntries[i].received_bytes,
		   flowTableEntries[i].sent_to,
		   flowTableEntries[i].sent_bytes);
          printf ( 
		  "                Recv pkts   Sent pkts       Conns\n");
	  printf ( "%s %12d %12d %12d\n", 
		   "TCP:    ",
		   flowTableEntries[i].TCP_received_from,
		   flowTableEntries[i].TCP_sent_to,
		   flowTableEntries[i].TCP_conns);
	  printf ( "%s %12d %12d %12d\n", 
		   "UDP:    ",
		   flowTableEntries[i].UDP_received_from,
		   flowTableEntries[i].UDP_sent_to,
		   flowTableEntries[i].UDP_conns);
	  printf ( "%s %12d %12d %12d\n", 
		   "ICMP:   ",
		   flowTableEntries[i].ICMP_received_from,
		   flowTableEntries[i].ICMP_sent_to,
		   flowTableEntries[i].ICMP_conns);
	  printf ( "%s %12d %12d %12d\n", 
		   "OTHER:  ",
		   flowTableEntries[i].OTHER_received_from,
		   flowTableEntries[i].OTHER_sent_to,
		   flowTableEntries[i].OTHER_conns);

	  printf ( "time lo: %u time hi: %u  rateLimit: %u  class: 0x%x\n",
		   flowTableEntries[i].timeToBeat_lo,
		   flowTableEntries[i].timeToBeat_hi,
		   flowTableEntries[i].rateLimit,
		   flowTableEntries[i].flowClassification);



	}
    }

  /***********************************************************/
  /*                                                         */
  /*                   Print Connection Stuff                */
  /*                                                         */
  /***********************************************************/

#ifdef PRINT_CONNECTIONS

  printf ("-----CONNECTIONS-------------------------\n");

  for (i = 0; i < CONN_TABLE_SIZE; i++)
    {

      if ((connectionEntries[i].state != CONN_ENTRY_EMPTY) &&
	  (connectionEntries[i].state != CONN_ENTRY_DELETED))
	{
	  intIPtoDotIP (connectionEntries[i].peerIP, ipAddress);
	  intIPtoDotIP (connectionEntries[i].localIP, ipAddress1);

	  /* it is a valid entry */
	  printf ("peerIP: %s  localIP: %s  peerPt: %hu  localPt: %hu"
		  " state: 0x%x\n",
		  ipAddress,
		  ipAddress1,
		  connectionEntries[i].peerPort,
		  connectionEntries[i].localPort,
		  connectionEntries[i].state);
	  printf ("  sent: %u   recv: %u  time_hi: %u,  time_lo: %u     "
		  "entryNum: %u\n",
		  connectionEntries[i].packetsSent,
		  connectionEntries[i].packetsRecv,
		  connectionEntries[i].timeStamp_hi,
		  connectionEntries[i].timeStamp_lo, i);

	} //if
    } //for

#endif

 /* Printing counts of packets for each port and then the sum */
  for (i=0; i< 4; i++)
  {
        printf("Count for port %d = %d\n",i, stats[i].count);
 
        sum+=stats[i].count;
  }
  printf("Total count of packets=%d\n",sum);

  // testing for scratch memory area
  printf ("free list head is %d\n", 
	  scratchStorageArea->flowEntriesFreeListHead);
  printf ("flowEntriesNumberOfEntriesUsed is %d\n",
	  scratchStorageArea->flowEntriesNumberOfEntriesUsed);
  printf ("connNumberOfEntriesUsed is %d\n",
 	  scratchStorageArea->connNumberOfEntriesUsed);
  printf ("currIPLock1 is %u  currIPLock2 is %u\n",
	  scratchStorageArea->currIPLock1,
	  scratchStorageArea->currIPLock2
	  );
  printf ("goodPassed: %u   goodDropped: %u   "
	  "badPassed: %u   badDropped:  %u\n",
	  scratchStorageArea->goodPassed,
	  scratchStorageArea->goodDropped,
	  scratchStorageArea->badPassed,
	  scratchStorageArea->badDropped);
  printf ("tracked deleted: %u   connection lookup collisions: %u\n",
	  scratchStorageArea->tracked_deleted,
	  scratchStorageArea->connection_misses);
  printf ("full deletion rounds: %u   total conn deletions: %u\n", 
	  scratchStorageArea->fullDeletionRuns,
	  scratchStorageArea->totalNumberDeletions);

  fflush (stdout);

  /* normally we want to be precisely periodic */
  ECK(ix_time_add(then, &bev->when, ev->period));
  then->nsec -= then->nsec % ev->period->nsec;

  /* if we are late for getting next batch , avoid */

  ECK(ix_time_curr(curr));
  less = 0;
  ECK(ix_time_compare(then, &less, curr));
  if(less)
    ECK(ix_time_add(then, then, ev->period));
  
  ECK(ix_event_schedule(acep->base->cap, acep->tick->base, then));
  return 0;

} 

/*********************************************************************/
