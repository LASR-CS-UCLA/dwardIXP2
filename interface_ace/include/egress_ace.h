/*
** INTEL CORPORATION PROPRIETARY INFORMATION
** This software is supplied under the terms of a license agreement or
** nondisclosure agreement with Intel Corporation and may not be copied
** or disclosed except in accordance with the terms of that agreement.
** Copyright (C) 2000 Intel Corporation. All rights Reserved.
*/

/***************************************************************************/

#ifndef INCLUDE_EGRESS_H
#define INCLUDE_EGRESS_H

/***************************************************************************/


#include "ix/asl.h"
#include "ix/asl.h"
#include "ix/res.h"
#include "ix/ossl.h"
#include "ix/microace/rm.h"

#include "SlowEgressHelper.h"
#include "FastEgressHelper.h"

/* These get redefined by the linux headers below
   and give nasty warnings. If you remove the linux 
   headers, then remove this too
*/

#ifdef WNOHANG
#undef WNOHANG
#undef WUNTRACED
#endif

#include "octmac.h"
#include "gigadrv.h"
#include <sys/types.h>
#include <sys/stat.h>
#include <sys/ioctl.h>
#include <fcntl.h>
#include <unistd.h>
#include <stdlib.h>

/***************************************************************************

 Debugging Macros

*/

#ifndef DBG_MSG
#ifdef DEBUG_INTF
#define DBG_MSG(args...)    fprintf(stderr,"egressAce : "##args)
#else
#define DBG_MSG(args...)    
#endif
#endif

#ifndef DBG_ERR
#ifdef ERROR_INTF
#define DBG_ERR(args...)    fprintf(stderr,"egressAce : "##args)
#else
#define DBG_ERR(args...)    
#endif
#endif

/***************************************************************************/

/*
 * The InterfaceAce class 
 */

#define    IF_DEFAULT_MRU        1500
#define    MAX_EGRESSNAME_LEN    64

typedef	struct	ifEgressPortConfig
{
	int		drvFd;
	int		portNum;
	int		portType;
	int		flags;
	int		mru;
	RmUcodeType	type;
	void	        *pHelper;
        unsigned char*  memHandle;
	
	/* logical properties */

} tIfEgressPortConfig;


class egress:public ixAce
{
	public :
	egress();
	~egress();

	ix_error 	        init(char *);

	public :
	
	char		        egressName[MAX_EGRESSNAME_LEN];
	tIfEgressPortConfig	port[MAX_NUM_PORTS];	
	RmTag                   tag;


	/* IDL calls */
};

/***************************************************************************/

#endif /* #ifndef INCLUDE_EGRESS_H */

/***************************************************************************/
