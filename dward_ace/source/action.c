
/*
**			INTEL CORPORATION PROPRIETARY INFORMATION
**	This software is supplied under the terms of a license agreement or
**	nondisclosure agreement with Intel Corporation and may not be copied
**	or disclosed except in accordance with the terms of that agreement.
**		Copyright (C) 2000 Intel Corporation. All rights Reserved.
*/

#include "DwardMicroAce.h"

/*********************************************************************

 This function is called when you receive packets at the Strong ARM
 level from other aces or microace

*/

int ix_action_default(ix_ace *acep, ix_buffer buf)
{
    
  ix_error              error;
  myAce                 *thisAce = (myAce*) acep;

  thisAce->numberOfPackets++;

  LOG("received packet in ix_action_default\n");

  /* Try to send it over the default target */

  if ((error = ix_target_take(&acep->def_targ, buf)) == 0)
    return RULE_DONE;

  fprintf(stderr,
	  "%s: default action failed\n"
	  "\tunable to send buffer %08X to default target\n"
	  "\tix_target_take reported a failure:\n"
	  , acep->cap->name
	  , buf
	  );

  ix_error_dump(stderr, error);

  /* If that fails, just delete it */

  if ((error = ix_buffer_del(buf)) == 0)
    return RULE_DONE;

  fprintf(stderr,
	  "%s: default action failed\n"
	  "\tunable to delete buffer %08X\n"
	  "\tix_buffer_del reported a failure:\n"
	  , acep->cap->name
	  , buf
	);
    
  ix_error_dump(stderr, error);
  return RULE_DONE;

}


/*********************************************************************

 This function is called when you receive exception packets from the
 microengine
 
 THIS FUNCTION NEEDS TO RETURN an ix_error and not RULE_DONE. 

*/

int ExceptionHandler(void *ctxp, ix_ring ring, ix_buffer buf)
{


  /*For now: Exception Handler is doing nothing.*/
  /*We will fill it up in second chapter */
      
  return 0;
  
}
      
/*********************************************************************/
