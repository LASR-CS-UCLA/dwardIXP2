/* 
** INTEL CORPORATION PROPRIETARY INFORMATION 
** This software is supplied under the terms of a license agreement or 
** nondisclosure agreement with Intel Corporation and may not be copied 
** or disclosed except in accordance with the terms of that agreement. 
** Copyright (C) 2000 Intel Corporation. All rights Reserved. 
*/ 
 
/***************************************************************************/ 
 
#include "egress_ace.h" 
 
/***************************************************************************/ 
 
/* 
 * local functions 
 */ 
 
ix_error ifFastEgressConfig(egress *,int ,RmUengConfig *); 
ix_error ifSlowEgressConfig(egress *,int ,RmUengConfig *); 
int exceptionHandler(void *ctxp, ix_ring ring, ix_buffer buf); 
 
/***************************************************************************/ 
 
/* 
 * global 
 */ 
 
egress              *pEgr = NULL; 
RmSysConfig         sysConfig; 
FastEgressHelper    *pFeH; 
SlowEgressHelper    *pSeH; 
 
/*************************************************************************** 
 
 egress Class impemenation 
 
*/ 
 
egress::egress() 
{ 
    DBG_MSG("egress : Instantiated.\n"); 
} 
 
egress::~egress() 
{ 
    ixAce::fini(); 
} 
 
/***************************************************************************/ 
 
/* 
 * egress class init function 
 */ 
 
ix_error egress::init(char *pName) 
{ 
    int        i; 
    ix_error   err; 
    char       deviceName[128]; 
 
    DBG_MSG("init : Called.\n"); 
 
    /* validate name of ace */ 
    if (!pName) 
    { 
      DBG_ERR("init : NULL passed for name.\n"); 
      return (err=IX_ERROR_UNSPECIFIED); 
    } 
 
    /* store name */ 
    memset(egressName,0,sizeof(egressName)); 
     
    if(strlen(pName) > sizeof(egressName)) 
      strncpy (egressName, pName, strlen(pName)-2); 
    else 
      strcpy (egressName, pName); 
     
    DBG_MSG("init : Name %s stored.\n",egressName); 
 
    /* Initialize ACE specific stuff */ 
    err = ixAce::init(pName); 
    if(err) 
    { 
        DBG_MSG("init : ixAce::init failed.\n"); 
        return err; 
    } 
     
    DBG_MSG("init : ixAce::init() called.\n"); 
 
    /* Initialize the resource manager */ 
    if ((err = RmInit()) != 0) 
    { 
      DBG_ERR("init : RmInit() failed\n"); 
      return err; 
    } 
       
    /* Get the system configuration */ 
    if ((err = RmGetSysConfig(&sysConfig)) != 0) 
    { 
      DBG_ERR("Could not get system configuration\n"); 
      return err; 
    } 
 
 
   /* Initialize port level configuration */ 
 
   for (i = 0; i < MAX_NUM_PORTS; i++) 
    { 
      port[i].portNum = MAX_NUM_PORTS + 1; 
    } 
 
   for (i = 0; i < sysConfig.numberOfPorts; i++) 
    { 
 
      int mode       = STOP_TX_ONLY; 
      int portNumber = sysConfig.ports[i].portNumber; 
 
      /* create device name for port */ 
      memset(deviceName,0,sizeof(deviceName)); 
      sprintf(deviceName,"/dev/if%d",portNumber); 
       
      /* open the device associated with the port */ 
      port[portNumber].drvFd = open (deviceName,O_RDONLY); 
 
      if(port[portNumber].drvFd < 0) 
        { 
	  DBG_ERR("init : Couldn't open device %s.\n", deviceName); 
	  return(err = IX_ERROR_UNSPECIFIED); 
        } 
 
      /* Stop the TX on the port */ 
      if (ioctl(port[portNumber].drvFd,STOP_TX_ONLY,&mode)<0) 
        { 
	  DBG_ERR("init : Couldn't stop port %d.\n", portNumber); 
	  return(err = IX_ERROR_UNSPECIFIED); 
        } 
 
      DBG_MSG("init : Stopped port %d.\n",portNumber); 
       
      /* Initialize the port properties */ 
    
      port[portNumber].type = RM_UCODE_OTHER; 
      port[portNumber].pHelper = NULL; 
      port[portNumber].memHandle = (unsigned char*) -1; 
      port[portNumber].portNum = i; 
      port[portNumber].portType = PORTTYPE_INVALID; /* TODO : define */ 
      port[portNumber].flags = 0; 
      port[portNumber].mru = IF_DEFAULT_MRU; 
 
      DBG_MSG("init : Initialize physical properties for port %d.\n",portNumber); 
       
      /* 
       * TODO : initialize logical properties. 
       */ 
	 
      DBG_MSG("init : Initialize logical properties for port %d.\n",portNumber); 
    } 
     
   DBG_MSG("init : Default MRU = %d.\n",IF_DEFAULT_MRU); 
    
   return 0; 
} 
 
/*************************************************************************** 
 
  ix_init():  This is the function that the ASL will call. In here we need  
  to create our ace class and return a pointer to it. 
 
*/ 
 
ix_error  ix_init(int ac, char *av[], ix_ace **pAce) 
{ 
 
  egress       *pIntf = NULL; 
  ix_error     err; 
  int          meNum; 

  (void)ac;
 
  /* Instantiate class */ 
  pIntf = new egress; 
 
  if((err = (pIntf->init(av[1])))) 
    return err;        /* not deleting pIntf */ 
 
  DBG_MSG("ix_init : egress object instantiated.\n"); 
   
  for(meNum=0;meNum<MAX_NUM_UENG;meNum++) 
    { 
     
      RmUengConfig uengConfig; 
       
      err = RmUengGetConfig(meNum,&uengConfig); 
      if (err) 
        { 
	  DBG_ERR("%s : Failed to read config for ME %d.\n",av[0],meNum); 
	  return err; 
        } 
         
      DBG_MSG("ix_init : Read configuration for ME %d.\n",meNum); 
 
      if (uengConfig.ucodeType < RM_UCODE_OTHER) /* egress code */ 
        { 
	   
	  switch(uengConfig.ucodeType) 
	    { 
	     
	    case RM_UCODE_SLOW_EGRESS  : 
             
	      DBG_MSG("ix_init : ME %d configured for SLOW EGRESS.\n",meNum); 
               
	      err = ifSlowEgressConfig(pIntf,meNum,&uengConfig); 
	      if(err) return err; 
	       
	      break; 
 
	    case RM_UCODE_FAST_EGRESS  : 
             
	      DBG_MSG("ix_init: ME %d configured for FAST EGRESS.\n",meNum); 
	      err = ifFastEgressConfig(pIntf,meNum,&uengConfig); 
               
	      if(err) return err; 
	      break; 
 
	    default    : 
	       
	      DBG_MSG("ix_init: Microcode Type %d for ME %d is not EGRESS.\n", 
		      uengConfig.ucodeType,meNum); 
	      break; 
 
            } /* End switch ... */ 
 
        } /* End if (uengCo...  */ 
 
    }  /* End for .. */ 
 
  /* we cannot really do this verify until both Helpers are completely 
     configured  
  */ 
 
  if (pFeH) 
    { 
      err = pFeH->Verify(); 
      if (err) 
	{ 
	  DBG_ERR("ifFastEgressConfig : Fast Egress Verify failed\n"); 
	  return err; 
	} 
 
      DBG_MSG("ifFastEgressConfig : Verify successful for Fast Egress\n"); 
    } 
   
  if (pSeH) 
    { 
      err = pSeH->Verify(); 
      if (err) 
	{ 
	  DBG_ERR("ifSlowEgressConfig : Verify failed for slow egress\n"); 
	  return err; 
	} 
       
      DBG_MSG("ifSlowEgressConfig : Verify succeeded for Slow egress\n"); 
    } 
 
  /* Get the mask of microengines that this ace runs on. It is always in  
     av[2] 
  */ 
 
  int meMask = atoi(av[2]); 
 
  DBG_MSG("ix_init: microengine mask %x \n", meMask); 
 
  /* Now register with the resource manager. We only do this to send packets 
     down. So the exception handler is NULL 
  */ 
   
  if ((err = RmRegister( 
			&(pIntf->tag), 
			EGRESS_BLOCK_NAME, 
			pIntf->ace, 
			exceptionHandler, 
			(void *)pIntf, 
			meMask 
		       )) != 0) 
    { 
      DBG_ERR("ix_init: Could not register with resource manager\n"); 
      return err; 
    } 
 
  /* start ports for tx that are in config */ 
  for (int i = 0; i < sysConfig.numberOfPorts; i++) 
    { 
       
      int mode = TX_ONLY; 
      int portNumber = sysConfig.ports[i].portNumber; 
       
      /* if the port is not specified during RmSetPortConfig, then 
	 dont enable it 
      */ 
      if (pIntf->port[portNumber].type == RM_UCODE_OTHER) 
	continue; 
 
      if (ioctl(pIntf->port[portNumber].drvFd,START_DEVICE,&mode)<0) 
        { 
	  DBG_ERR("init : Couldn't start port %d.\n", i); 
	  return IX_ERROR_UNSPECIFIED; 
        } 
    } 
 
  /* initialize IDL interface */ 
  DBG_MSG("ix_init : Initialized IDL interface.\n"); 
     
  pEgr = pIntf; 
  *pAce = pIntf->ace; 
  return 0; 
 
} 
 
/***************************************************************************/ 
 
/* 
 * egress Fast Egress configuration 
 */ 
ix_error ifFastEgressConfig  
    ( 
    egress *pIntf, 
    int        meNum, 
    RmUengConfig *pUengConfig 
    ) 
{ 
 
  tIfEgressPortConfig *pPort; 
  ix_error            err; 
  FAST_EGRESS_MODE    mode; 
  int                 startTfifo; 
   
  /* Allocate a egress helper class */ 
  pFeH = new FastEgressHelper; /* does this fail ?     */ 
 
  DBG_MSG("ifFastEgressConfig : Called for ME %d.\n",meNum); 
 
  /* TODO : check tfifoslot  & numberOfPorts count for non zero */ 
 
  if( pUengConfig->tfifoSlotCount == 8) 
    { 
       
      mode = FAST_EGRESS_MODE_8_TFIFO; 
      startTfifo = pUengConfig->tfifoSlots[0]; /* will be 0 or 1 */ 
       
      DBG_MSG("ifFastEgressConfig : FAST_EGRESS_MODE_8_FIFO, startTfifo = %d for ME %d.\n", 
	      startTfifo,meNum); 
    } 
  else  
    { 
      if(pUengConfig->tfifoSlotCount == 16) 
	{ 
       
	  mode = FAST_EGRESS_MODE_16_TFIFO; 
	  startTfifo = pUengConfig->tfifoSlots[0]; /* Not needed. */ 
       
	  DBG_MSG("ifFastEgressConfig : FAST_EGRESS_MODE_16_FIFO for ME %d.\n", 
                meNum); 
	} 
      else 
	{ 
	  DBG_ERR("Illegal value for tfifoSlotCount %d\n",pUengConfig->tfifoSlotCount); 
	  return IX_ERROR_UNSPECIFIED; 
	} 
    } 
   
 
  /* Initialize the fast egress class */ 
  err = pFeH->Init( 
		   (unsigned int)meNum,  
                    mode, 
		    startTfifo, 
		   pUengConfig->portNumbers[0] 
		  ); 
 
  if (err) 
    { 
      DBG_ERR("ifFastEgressConfig : FastEgressHelper init  failed for ME %d.\n", 
	      meNum); 
      return err; 
    } 
 
  DBG_MSG("ifFastEgressConfig : Fast Egress Helper created.\n"); 
 
 
  /* Now patch symbols */ 
 
  RmImportedSymbol    symbol; 
  bool                empty = false; 
 
  /* get the first symbol */ 
  err = pFeH->GetFirstLinkerVar(symbol);  
  if (err) 
    { 
      DBG_ERR("ifFastEgressConfig : GetFirstLinkerVar failed for ME %d.\n",meNum); 
      return err; 
    } 
 
  /* patch it */ 
  err = RmUengPatchSymbols (meNum,&symbol,1); 
  if (err) 
    { 
      DBG_ERR("ifFastEgressConfig : Failed to patch %s for ME %d.\n", 
	      symbol.name,meNum); 
      return err; 
    } 
     
  DBG_MSG("ifFastEgressConfig : Patched %s , val %u for ME %d.\n", 
             symbol.name,symbol.value, meNum); 
     
  /* Now loop through all the other symbols */ 
  while (1) 
    { 
       
      /* get the next symbol */ 
      err = pFeH->GetNextLinkerVar(symbol, empty); 
      if (err) 
        { 
	  DBG_ERR("ifFastEgressConfig : GetNextLinkerVar failed for ME %d.\n",meNum); 
	  return err; 
        } 
 
      /* Check if the list is null */ 
      if (empty) 
	break; 
 
      /* patch in the symbol */ 
      err = RmUengPatchSymbols (meNum,&symbol,1); 
      if (err) 
        { 
	  DBG_ERR("ifFastEgressConfig : Failed to patch %s for ME %d.\n", 
		  symbol.name,meNum); 
	  return err; 
        } 
         
      DBG_MSG("ifFastEgressConfig : Patched %s , val %u for ME %d.\n", 
	      symbol.name,symbol.value, meNum); 
     
    } 
     
 
  /* Now set the correct port properties */ 
 
  pPort            = &pIntf->port[pUengConfig->portNumbers[0]]; 
  pPort->type      = RM_UCODE_FAST_EGRESS; 
  pPort->pHelper   = (void *)pFeH; 
  pPort->memHandle = (unsigned char*) -1; /* TODO : add INVALID value. */ 
  pPort->portType  = GIGABIT_ETHERNET;  /* TODO: This may overwrite previous config */ 
  pPort->portNum   = pUengConfig->portNumbers[0]; 
 
  DBG_MSG("ifFastEgressConfig : Now ME %d controlling Port %d \n",meNum, 
             pPort->portNum); 
 
    return 0; 
} 
 
/***************************************************************************/ 
 
ix_error ifSlowEgressConfig  
    ( 
    egress       *pIntf, 
    int           meNum, 
    RmUengConfig *pUengConfig 
    ) 
{ 
  tIfEgressPortConfig *pPort; 
  ix_error            err; 
  unsigned char*      sePtr; 
  unsigned int        pSePhys; 
  SLOW_EGRESS_MODE    mode; 
  unsigned char       startTfifo; 
  int                 seSize = 64*4; /* TODO : define in .h file */ 
  int                 j; 
 
  /* allocate slow egress helper */ 
  pSeH = new SlowEgressHelper; /* does this fail ?     */ 
 
  DBG_MSG("ifSlowEgressConfig : Called for ME %d.\n",meNum); 
 
  /* allocate the control block */ 
  err = RmMalloc(RM_SRAM,&sePtr,seSize); 
  if (err) 
    { 
      DBG_ERR("ifSlowEgressConfig : RmMalloc failed for size %d.\n",seSize); 
      return err; 
    } 
     
  DBG_MSG("ifSlowEgressConfig : Allocated Control Block handle 0x%x, size %d words.\n", 
	  sePtr,seSize); 
 
  /* get the physical offset for it */ 
  if ((err = RmGetPhysOffset(RM_SRAM, sePtr, &pSePhys)) != 0) 
    { 
      DBG_ERR("ifSlowEgressConfig : RmGetPhysOffset failed for handle 0x%x.\n",(unsigned)sePtr); 
      return err; 
    } 
 
  DBG_MSG("ifSlowEgressConfig : Control Block buffer at 0x%x.\n",pSePhys); 
 
  /* TODO : check tfifoslot  & numberOfPorts count for non zero */ 
   
  if(pUengConfig->tfifoSlotCount == 8) 
    { 
      mode = SLOW_EGRESS_MODE_8_TFIFO; 
      startTfifo = pUengConfig->tfifoSlots[0]; /* will be 0 or 1 */ 
       
      DBG_MSG("ifSlowEgressConfig : SLOW_EGRESS_MODE_8_FIFO, startTfifo = %d for ME %d.\n", 
                startTfifo,meNum); 
    } 
  else  
    { 
      if(pUengConfig->tfifoSlotCount == 16) 
	{ 
	  mode = SLOW_EGRESS_MODE_16_TFIFO; 
	  startTfifo = pUengConfig->tfifoSlots[0]; /* Not needed. */ 
       
	  DBG_MSG("ifFastEgressConfig : SLOW_EGRESS_MODE_16_FIFO for ME %d.\n",meNum); 
	} 
      else 
	{ 
	  DBG_ERR("Illegal tfifoSlotCount %d\n",pUengConfig->tfifoSlotCount); 
	  return IX_ERROR_UNSPECIFIED; 
	} 
    } 
 
  /* Initialize the slow egress helper */ 
  err = pSeH->Init( 
		   (unsigned char)meNum,  
		   mode, 
		   (SRAM_ADDR)pSePhys, 
		   startTfifo, 
		   (unsigned char)pUengConfig->portNumbers[0] 
		  ); 
  if (err) 
    { 
      DBG_ERR("ifSlowEgressConfig : SlowEgressHelper init  failed for ME %d.\n", 
	      meNum); 
      return err; 
    } 
 
  DBG_MSG("ifSlowEgressConfig : Slow Egress Helper created.\n"); 
 
  /* Now patch symbols */ 
  RmImportedSymbol    symbol; 
  bool                empty = false; 
 
  /* get the first symbol */ 
  err = pSeH->GetFirstLinkerVar(symbol);  
  if (err) 
    { 
        DBG_ERR("ifSlowEgressConfig : GetFirstLinkerVar failed for ME %d.\n",meNum); 
        return err; 
    } 
 
  /* patch it in */ 
  err = RmUengPatchSymbols (meNum,&symbol,1); 
  if (err) 
    { 
        DBG_ERR("ifSlowEgressConfig : Failed to patch %s for ME %d.\n", 
             symbol.name,meNum); 
        return err; 
    } 
 
  DBG_MSG("ifSlowEgressConfig : Patched %s , val %u for ME %d.\n", 
             symbol.name,symbol.value, meNum); 
     
  /* loop through the rest of symbols */ 
  while (1) 
    { 
     
      err = pSeH->GetNextLinkerVar(symbol, empty); 
      if (err) 
        { 
            DBG_ERR("ifSlowEgressConfig : GetNextLinkerVar failed for ME %d.\n",meNum); 
            return err; 
        } 
 
      if (empty) 
	break; 
 
      err = RmUengPatchSymbols (meNum,&symbol,1); 
      if (err) 
        { 
            DBG_ERR("ifSlowEgressConfig : Failed to patch %s for ME %d.\n", 
                 symbol.name,meNum); 
            return err; 
        } 
       
      DBG_MSG("ifSlowEgressConfig : Patched %s , val %u for ME %d.\n", 
	      symbol.name,symbol.value, meNum); 
     
    } 
 
 
    for(j=0; j<8; j++) /* TODO : Max slow egress ports  */ 
    { 
 
      if (j>=pUengConfig->numberOfPorts) 
            break; 
       
      pPort            = &pIntf->port[pUengConfig->portNumbers[j]]; 
      pPort->type      = RM_UCODE_SLOW_INGRESS; 
      pPort->pHelper   = (void *)pSeH; 
      pPort->memHandle = (unsigned char*) -1; 
      pPort->portType  = FAST_ETHERNET;  
      pPort->portNum   = pUengConfig->portNumbers[j]; 
 
      DBG_MSG("ifSlowEgressConfig : Port %d now controlled by ME %d.\n", 
                 pPort->portNum, meNum); 
    } 
 
    return 0; 
 
} 
 
/* 
 * ix_fini : cleaup mess. 
 */ 
ix_error ix_fini(int ac,char *av[], ix_ace *pAce) 
{ 
  ix_error	       err; 
  int		       i,j; 
  tIfEgressPortConfig *pPort; 
 
  (void)ac;
  (void)av;

    for( i=0; i < MAX_NUM_PORTS; i++)  
    { 
 
      pPort             = &pEgr->port[i]; 
	 
      /* check if we already deleted this before */ 
 
      for (j = 0; j < i; j++) 
	if (pEgr->port[j].memHandle == pPort->memHandle) 
	  break; 
 
      if (j < i) 
	continue; 
 
      if (pPort->memHandle != (unsigned char*) -1) 
	RmFree(pPort->memHandle); 
	 
      if (pPort->portType == FAST_ETHERNET) 
	{ 
	  if (pPort->pHelper)	 
	    delete (SlowEgressHelper *)pPort->pHelper; 
	   
	} 
      else if(pPort->portType == GIGABIT_ETHERNET) 
	{ 
	  if (pPort->pHelper)	 
	    delete (FastEgressHelper *)pPort->pHelper; 
	} 
    } 
	err = ix_ace_fini(pAce); 
	if(err) 
		return err;	 
 
	delete pEgr; 
 
	return 0; 
} 
/********************************************************************* 
 
 This function is called when you receive packets at the Strong ARM 
 level from other aces or microace. Egress needs to send it down  
 to the microblock  
 
*/ 
 
int ix_action_default(ix_ace *acep, ix_buffer buf) 
{ 
     
  ix_error  error; 
  egress*   pIntf = (egress*) acep;   
 
  DBG_MSG("received packet in ix_action_default\n"); 
 
  /* Send it down to the microblock */ 
   
  if ((error = RmSendPacket(pIntf->tag, buf)) != 0) 
    { 

      if (ix_error_is(error,0,RM_ERROR_RING_FULL))
	DBG_MSG("RmSendPacket failed - ring is full\n"); 
      else 
	{ 
	  DBG_ERR("RmSendPacket failed\n"); 
	  ix_error_dump(stderr, error); 
	} 

      if ((error = ix_buffer_del(buf)) != 0) 
	{ 
	  DBG_ERR("Cannot delete buffer\n"); 
	  ix_error_dump(stderr,error); 
	} 

    } 
  else 
    { 
      DBG_MSG("Sent packet to microengine\n"); 
    } 
 
  return RULE_DONE; 
       
} 
 
/*********************************************************************/ 
 
int exceptionHandler(void *ctxp, ix_ring ring, ix_buffer buf) 
{ 
  (void)ctxp;
  (void)ring;
  (void)buf;

  return 0; 
} 
 
/*********************************************************************/ 
