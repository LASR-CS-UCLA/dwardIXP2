/* 
** INTEL CORPORATION PROPRIETARY INFORMATION 
** This software is supplied under the terms of a license agreement or 
** nondisclosure agreement with Intel Corporation and may not be copied 
** or disclosed except in accordance with the terms of that agreement. 
** Copyright (C) 2000 Intel Corporation. All rights Reserved. 
*/ 
 
/***************************************************************************/ 
 
#ifndef INCLUDE_INGRESS_H 
#define INCLUDE_INGRESS_H 
 
/***************************************************************************/ 
 
#include "ix/asl.h" 
#include "ix/res.h" 
#include "ix/microace/rm.h" 
#include <ix/asl/ixbasecc.h> 
#include "ievent_stub_c.h" 

#include "SlowIngressHelper.h" 
#include "FastIngressHelper.h" 
#include "IngressControlBlockCommon.h" 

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
#define DBG_MSG(args...)    fprintf(stderr,"ingressAce : "##args) 
#else 
#define DBG_MSG(args...)     
#endif 
#endif 
 
#ifdef DEBUG_INTF_IDL 
#define DBG_MSG_IDL(args...)    fprintf(stderr,"ingressAce : "##args) 
#else 
#define DBG_MSG_IDL(args...)     
#endif 

#ifndef DBG_ERR 
#ifdef ERROR_INTF 
#define DBG_ERR(args...)    fprintf(stderr,"ingressAce : "##args) 
#else 
#define DBG_ERR(args...)     
#endif 
#endif 
 
/***************************************************************************/ 

/* Since ERROR also defined in octdrv and mybe defined in other files, 
   so use IGA_ERROR & IGA_ERROR_CHAIN for EROR & ERROR_CHAIN            */
/* This expects an error number */

#define	IGA_ERROR(__e, __fmt, __args...)                  		\
    do {							\
          return ix_error_new                                   \
                 (IX_ERROR_LEVEL_LOCAL, __e, 0,                 \
                     "%s, line %d: "__fmt                       \
                     , __FILE__                                 \
                     , __LINE__                                 \
                     , ##__args                                 \
                 );                                             \
    } while (0)

/* This expects an error token */

#define IGA_ERROR_CHAIN(__e, __func)                                    \
  do {                                                              \
          return ix_error_new(                                      \
                           0,0,__e,"%s, line %d: failure in '%s'",  \
			   __FILE__,                                \
			   __LINE__,                                \
                           #__func                                  \
			  );                                        \
  } while (0)



/***************************************************************************/ 
 
/* 
 * The InterfaceAce class  
 */ 
 
#define    IF_DEFAULT_MTU      1500 
#define    MAX_INGRESSNAME_LEN 64 
 
#define	INGRESS_LOGIC_IF_MAX_NAME_LEN	64 

typedef struct ifIngressLogicConfig 
{ 

  struct ifIngressLogicConfig	*pNext; 
  ix_ace			*pAce; 
  unsigned int   		ipV4Addr; 
  unsigned int		        ipV4Mask; 
  unsigned int		        flags; 
  int				ifNum; 
  char				name[INGRESS_LOGIC_IF_MAX_NAME_LEN]; 

} tIfIngressLogicConfig; 
 
#define INGRESS_PORT_LOCAL_FLAGS_MASK   0xf0000000 
#define	INGRESS_FLAGS_CONFIGURED	0x80000000 
 
typedef	struct	ifIngressPortConfig 
{ 
 
  int	        drvFd; 
  int	        portNum; 
  RmPortType	portType; 
  int	        flags; 
  int	        mtu; 
  int           cost; 
  char	        mac[MAX_HWARE_ADDR_LEN]; 
  RmUcodeType	type; 
  void	        *pHelper; 
  unsigned char *memHandle; 
	 
  /* logical properties */ 
 
  tIfIngressLogicConfig	*pLogicIf; 
 
} tIfIngressPortConfig; 
 
/*  
 * structure for a list of clients listening to events 
 */ 
 
typedef struct listeners 
{ 

  char *pAceName;		/* name of the ace listening to our events */ 
  ix_base_t base[1];		/* stub of the listening ace */ 
  struct listeners *pNext; 

} tListeners; 
 

typedef struct { 
  ix_event base[1];
  ixAce *pAce;
  tListeners *pListen;
} tRegisterEvent;

/***************************************************************************/ 
 
class ingress: public ixAce 
{ 
 
  public : 
     
  	ingress(); 
   	~ingress(); 
 
  ix_error 	init(char *); 
 
  public : 
     
  char		ingressName[MAX_INGRESSNAME_LEN]; 
  tIfIngressPortConfig	port[MAX_NUM_PORTS];	 
  int 		numPorts; 
  unsigned char *p_macFilterTable;
 
    /* IDL calls */ 
 
}; 
 
/***************************************************************************/ 
 
#endif 
