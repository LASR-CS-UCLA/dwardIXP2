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
 ECK(ix_time_set(thisAce->tick->period, 0 , 666666666));


  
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
 
  ECK(ix_time_add_secs(then, then, 30));
  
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

   allocAndPatch (thisAce, RM_SCRATCH, (char **)&scratchStorageArea,
		  sizeof (scratchStorageArea_t),
		  _SCRATCH_STORAGE_AREA_LOCATION_STR);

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

  /**************************************************************
   *
   *  Get memory
   *
   **************************************************************/
  
  /*
   * Get the memory from the resource manager
   */ 
  ECK(RmMalloc(memoryType, (unsigned char **)placeToPutIt, size));
  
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
		      (unsigned char *)placeToPutIt,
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
	printf("\t Patching symbol:ME %d , name = %s, value= 0x%x\n", 
	       linkerVar.meNumber, linkerVar.name, linkerVar.value);
	ECK(RmUengPatchSymbols(linkerVar.meNumber, &linkerVar, 1));
   }

  return 0;


}

void 
initFlowTableEntries (void)
{
  int curr, offset;

  for (curr = 0; curr < (FLOW_ENTRIES_NUMBER_OF_ENTRIES - 1); curr++)
    {
      // set the next pointer to the next entry in the table
      flowTableEntries[curr].recieved_from = (unsigned) curr + 1;
    }

  // we need to set the null value
  flowTableEntries[curr].recieved_from = FLOW_ENTRIES_LIST_END;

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

ix_error
my_tick(ix_event *bev)
{
  ix_error err;
  my_event *ev;
  myAce *acep;
  ix_time curr[1];
  ix_time then[1];
  int less, i, sum=0;
  ev = (my_event *)bev;
  acep = ev->acep;
  
 /* Printing counts of packets for each port and then the sum */
  for (i=0; i< COUNT_MAX_NUM_INTERFACES; i++)
  {
        printf("Count for port %d = %d\n",i, stats[i].count);
 
        sum+=stats[i].count;
  }
  printf("Total count of packets=%d\n",sum);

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
