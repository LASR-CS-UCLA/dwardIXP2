/**************************************************************************/

#ifndef	__DWARD_MICROACE_H__
#define	__DWARD_MICROACE_H__

/**************************************************************************/

/*
**			INTEL CORPORATION PROPRIETARY INFORMATION
**	This software is supplied under the terms of a license agreement or
**	nondisclosure agreement with Intel Corporation and may not be copied
**	or disclosed except in accordance with the terms of that agreement.
**		Copyright (C) 2000 Intel Corporation. All rights Reserved.
*/

#include <ix/asl.h>
#include <ix/microace/rm.h>
#include "DwardControlBlock.h"
#include "DwardImportVars.h"
/**************************************************************************/

#define	ECK(__a)									\
	do {										\
	    ix_error	__e;								\
	    __e = (__a);								\
	    if (__e) {									\
		return ix_error_new(0, 0, __e,						\
				    "failure encountered in source file %s:\n"		\
				    "%d:\t%s"						\
				    , __FILE__						\
				    , __LINE__						\
				    , #__a						\
		    );									\
	    }										\
	} while (0)

#define	SHOV(__a)						\
	do {							\
	    printf("%s, line %d: %s is %ld (%lu, 0x%08lX)\n"	\
		   , __FILE__					\
		   , __LINE__					\
		   , #__a					\
		   , (long)(__a)				\
		   , (unsigned long)(__a)			\
		   , (unsigned long)(__a)			\
		);						\
	} while (0)

#define	SHOS(__v)						\
	do {							\
	  if (NULL != (__v)) {					\
	    printf("%s, line %d: %s is '%s'\n"			\
		   , __FILE__					\
		   , __LINE__					\
		   , #__v					\
		   , (char *)(__v)				\
		);						\
	  } else {						\
	    printf("%s, line %d: %s is NULL\n"			\
		   , __FILE__					\
		   , __LINE__					\
		   , #__v					\
		);						\
	  }							\
	} while (0)

#define	BOP(__v)						\
	do {							\
	    printf("%s, line %d: %s\n"				\
		   , __FILE__					\
		   , __LINE__					\
		   , (const char *)(__v)			\
		);						\
	} while (0)


#define LOG(fmt, args...) \
       { \
	 if (thisAce->verbose) \
	   fprintf(stderr,"TestMicroAce: " fmt,##args); \
       } \

#define ERROR(fmt, args...) fprintf(stderr,"DwardMicroAce: " fmt,##args)

/**************************************************************************/

/* Define the ace structure for this ace */

typedef struct my_event         my_event;
typedef struct myAce		myAce;
struct my_event {
  ix_event base[1];
  ix_time period[1];
  myAce *acep;
};

struct myAce {

  ix_ace                          base[1];
  char                            name[128];
  unsigned int                    numberOfPackets;
  int                             outputPort;
  int                             tag;        
  int                             loopPacket:1;
  int                             sendOverTarget:1;
  int                             verbose:1;
  int                             meMask;
  char                            blockName[128];
  my_event 		          tick[1];
};


/**************************************************************************/

/* prototypes */

ix_error MicroAceInit(myAce *thisAce);
ix_error AllocateAce(int argc, char** argv, myAce** thisAce);
ix_error ParseOptions(int argc, char **argv, myAce* thisAce);
ix_error PrintOptions(void);
int      ExceptionHandler(void *ctxp, ix_ring ring, ix_buffer buf);
ix_error my_tick(ix_event *evp);

/*
 * initialize the data structures
 */
void initFlowTableEntries (void);
void initFlowTable (void);

void initConnTable (void);

/*
 * allocate data for a memory area and then patch this
 */
ix_error allocAndPatch (myAce * thisAce, 
			RmMemoryType memoryType,
			char ** placeToPutIt,
			int size,
			char * variableName);

char *
intIPtoDotIP (uint32_t intIP, char * dotIP);


/**************************************************************************/


#endif/*__DWARD_MICROACE_H__*/
