/* 
** INTEL CORPORATION PROPRIETARY INFORMATION 
** This software is supplied under the terms of a license agreement or 
** nondisclosure agreement with Intel Corporation and may not be copied 
** or disclosed except in accordance with the terms of that agreement. 
** Copyright (C) 2000 Intel Corporation. All rights Reserved. 
*/ 
 
/***************************************************************************/ 
#include <string.h> 
#include "ingress_ace.h" 
 
#define INGRESS_ACE_IDL 
 
 
/*************************************************************************** 
 *	 Globals 
 */ 
 
ingress       	*pIng = NULL; 
RmSysConfig   	sysConfig; 
tListeners	*pListenHead = NULL;	/* list of aces listen to our status changes */
tRegisterEvent	tick;			/* derived ix_event, for asynchronous job */
 
/*************************************************************************** 
 * 	local functions 
 */ 
 
static ix_error ifSlowIngressConfig(ingress *, int, RmUengConfig *); 
static ix_error ifFastIngressConfig(ingress *, int, int, RmUengConfig *, 
				    RmUengConfig *); 


#ifdef __cplusplus 
extern "C" { 
#endif 

static ix_error ingressAceIdlInit(void); 
static ix_error ingressAceIdlFini(void); 
static int	isValidIpAddr(unsigned int addr, unsigned int mask);
static int	isValidMacAddr(const unsigned char *mac);


#ifdef IDLTEST 
extern void	ingressIdlPortTest(long); 
extern void	ingressIdlIfTest(long,long); 
#endif


#ifdef __cplusplus 
}
#endif 
 
#if 0
static void printPortConfig(void); 
static void printIfConfig(int port); 
#endif

/*************************************************************************** 
 *	Ingress Class constructor and destructor 
 */ 

ingress::ingress() 
{ 
  DBG_MSG("ingress : Instantiated.\n"); 
} 
 
ingress::~ingress() 
{ 
  ixAce::fini(); 
} 
 
/*************************************************************************** 
 * ingress class init function 
 */ 
 
ix_error ingress::init(char *pName) 
{ 
 
  int      i; 
  ix_error err; 
  char     deviceName[128]; 
 
  DBG_MSG("init : Called.\n"); 
 
  /* validate name of ace */ 
 
  if (!pName) 
    IGA_ERROR(IX_ERROR_NULL, "init : NULL passed for name.\n"); 
 
  /* store name of ace */ 
   
  memset(ingressName,0,sizeof(ingressName)); 
   
  if(strlen(pName) > sizeof(ingressName)) 
    strncpy (ingressName, pName, strlen(pName)-2); 
  else 
    strcpy (ingressName, pName); 
     
  DBG_MSG("init : Name %s stored.\n",ingressName); 
 
  /* Initialize ACE specific stuff */ 
 
  err = ixAce::init(pName); 
   
  if(err) 
    IGA_ERROR_CHAIN(err, init); 
/*
    { 
      DBG_MSG("init : ixAce::init failed.\n"); 
      return err; 
    } 
*/
     
     
  DBG_MSG("init : ixAce::init() called.\n"); 
 
  /* Initializa the resource manager */ 
 
  if ((err = RmInit()) != 0) 
    IGA_ERROR_CHAIN(err, RmInit); 
       
  /* Get the system configuration */ 
   
  if ((err = RmGetSysConfig(&sysConfig)) != 0) 
    IGA_ERROR_CHAIN(err, RmGetSysConfig); 
 
  /* zero out the port structure */ 
 
  memset(&port[0], 0, sizeof(tIfIngressPortConfig) * MAX_NUM_PORTS); 
 
  /* Initialize port level configuration */ 
 
  for (i = 0; i < MAX_NUM_PORTS; i++) 
    { 
      port[i].portNum = MAX_NUM_PORTS + 1; 
    } 
 
  /* Stop all the ports specified in the system  
     configuration. Also initialize an array of 
     ports with the default configuration information 
  */ 
 
  for (i = 0; i < sysConfig.numberOfPorts; i++) 
    { 
       
      int mode       = STOP_RX_ONLY; 
      int portNumber = sysConfig.ports[i].portNumber; 
       
      /* create device name based on port */ 
 
      memset(deviceName,0,sizeof(deviceName)); 
      sprintf(deviceName,"/dev/if%d", portNumber); 
 
      /* open device */ 
 
      port[portNumber].drvFd = open (deviceName,O_RDONLY); 
 
      if(port[portNumber].drvFd < 0) 
          IGA_ERROR(IX_ERROR_UNSPECIFIED, "init : Couldn't open device %s.\n",
            deviceName); 
 
      /* Stop the receive */ 
 
      if (ioctl(port[portNumber].drvFd,STOP_RX_ONLY,&mode)<0) 
          IGA_ERROR(IX_ERROR_UNSPECIFIED, "init : Couldn't stop port %d.\n",
            i); 
 
      DBG_MSG("init : Stopped port %d.\n",i); 
 
      /* Assign default values to port physical properties */ 
 
      port[portNumber].type        = RM_UCODE_OTHER; 
      port[portNumber].pHelper     = NULL; 
      port[portNumber].memHandle   = (unsigned char*) -1;  
      port[portNumber].portNum     = portNumber; 
      port[portNumber].portType    = sysConfig.ports[i].portType; 
      port[portNumber].flags       = 0; 
      port[portNumber].mtu         = IF_DEFAULT_MTU; 
 
      memset(port[portNumber].mac,0,MAX_HWARE_ADDR_LEN); 
 
      DBG_MSG("init : Initialize physical properties for port %d.\n",i); 
       
      /* 
       * TODO : initialize logical properties. 
       */ 
      port[portNumber].cost = 1; 
      port[portNumber].pLogicIf = NULL; 

      DBG_MSG("init : Initialize logical properties for port %d.\n",i); 

    } 

    /* Allocate space for the system wide MAC address filter table */
    err = RmMalloc(RM_SRAM, &p_macFilterTable, 
                   INGRESS_MAC_ADDR_TABLE_NUM_ENTRIES *
                   sizeof(mac_addr_filter_node_t));
    if (err) 
      IGA_ERROR_CHAIN(err, RmMalloc);

    return 0; 
 
} 
 
/*************************************************************************** 
 * provide an exception packet handler.  
 */ 
 
int ingressAceExHandler(ix_ace *pAce, ix_ring ring, ix_buffer buf) 
{ 
  (void)pAce;
  (void)ring;
  (void)buf;
  return 0; 
} 
 
/*************************************************************************** 
 *	ix_init: This is the function the ASL calls to initialize the ace  
 */ 
ix_error  ix_init(int ac, char *av[], ix_ace **pAce) 
{ 
 
  ingress      *pIntf = NULL; 
  ix_error     err; 
  int          meNum; 
  int          i; 
 
  (void)ac;
  /* Instantiate ingress class */ 
  pIntf = new ingress; 
 
  /* call the init function of the ingress class */ 
  if((err = (pIntf->init(av[1])))) 
    return err;        /* not deleting pIntf */ 
 
  DBG_MSG("ix_init : ingress object instantiated.\n"); 
 
  /* Loop through all the microengine */ 
 
  for( meNum=0; meNum < MAX_NUM_UENG; meNum++) 
    { 
     
      RmUengConfig uengConfig; 
 
      /* Get the configuration for this microengine */ 
      err = RmUengGetConfig(meNum,&uengConfig); 
 
      if (err) 
        IGA_ERROR_CHAIN(err, RmUengGetConfig); 
 
      DBG_MSG("ix_init : Read configuration for ME %d.\n",meNum); 
 
      /* check if it is ingress/egress type */ 
      if (uengConfig.ucodeType < RM_UCODE_OTHER) 
        { 
	   
	  switch(uengConfig.ucodeType) 
            { 
 
	    case RM_UCODE_SLOW_INGRESS : 
 
	      /* If it is slow ingress, then call slow ingress config */ 
 
	      DBG_MSG("ix_init : ME %d configured for SLOWINGRESS.\n",meNum); 
 
	      err = ifSlowIngressConfig(pIntf,meNum,&uengConfig); 
	      if (err)  
		IGA_ERROR_CHAIN(err, ifSlowIngressConfig); 
 
	      break; 
 
	    case RM_UCODE_FAST_INGRESS : 
 
	      /* Important Assumptions(for now): 
	       * ------------------------------- 
	       * 1. 1 Gig port always needs two microengines.  
	       * 2. These two microengines assigned are consecutive. 
	       * 3. Erik's e-mail indicated some problem when the 
	       *    second thread in chain is '12'. So, we will 
	       *    always chain as follows. 
	       *    ME1_0->ME2_3->ME1_1->ME2_2->ME1_2->ME2_1->ME1_3->ME2_0 
	       */ 
 
	      { 
               
		RmUengConfig uengConfig2; 
		int          prevMe = meNum; 
 
		meNum++; 
 
		/* If it is fast ingress, then get the config for the next ME and 
		   make sure it is also fast ingress  
		*/ 
                 
		err = RmUengGetConfig(meNum,&uengConfig2); 
 
		if (err)
                  IGA_ERROR_CHAIN(err, RmUengGetConfig); 
                   
		DBG_MSG("ix_init : Read configuration for ME %d.\n",meNum); 
 
		if (uengConfig2.ucodeType != RM_UCODE_FAST_INGRESS)
                  IGA_ERROR(IX_ERROR_UNSPECIFIED, 
                    "ix_init : FastIngress MEs should be consecutive.\n"); 
                   
		DBG_MSG("ix_init: ME %d,%d configured for FAST INGRESS.\n", 
			meNum,prevMe); 
 
		/* Call fast ingress config */ 
 
		err = ifFastIngressConfig(pIntf,prevMe, 
					  meNum,&uengConfig,&uengConfig2); 
				 
		if (err)  
		  IGA_ERROR_CHAIN(err, ifFastIngressConfig);
 
	      } 
               
	      break; 
 
	    default    : 
	 
	      DBG_MSG("ix_init: Microcode Type %d for ME %d is not INGRESS.\n", 
		      uengConfig.ucodeType,meNum); 
	      break; 
             
	    }  /* End switch */ 
 
        } /* end if uengConfig.ucodeType ... */ 
 
    } 
 
  /* start ports that were included in configuration for rx */ 
 
  for (i = 0; i < sysConfig.numberOfPorts; i++) 
    { 
       
      int mode = RX_ONLY; 
      int portNumber = sysConfig.ports[i].portNumber; 
 
      /* if the port is not specified during RmSetPortConfig, then 
	 dont enable it 
      */ 
      if (pIntf->port[portNumber].type == RM_UCODE_OTHER) 
	continue; 
 
      /* Else enable the port */ 
      if (ioctl(pIntf->port[portNumber].drvFd,START_DEVICE,&mode)<0) 
        IGA_ERROR(IX_ERROR_UNSPECIFIED, "init : Couldn't stop port %d.\n", i); 
    } 
 
  pIng = pIntf; 
 
  err = ingressAceIdlInit(); 
  if (err)
    IGA_ERROR_CHAIN(err, ingressAceIdlInit); 
 
  DBG_MSG("ix_init : Initialized IDL interface.\n"); 
 
  /* Now return a pointer to the ace structure */ 
 
  *pAce = pIntf->ace; 

#ifdef IDLTEST
  
  for (i = 0; i < 8; i++)
    {
      if (pIng->port[i].flags & INGRESS_FLAGS_CONFIGURED)
	{
	  ingressIdlPortTest(i);
	  ingressIdlIfTest(i, 0);
	}
    }

#endif

  return 0; 
 
} 
 
/*************************************************************************** 
 * ifSlowIngressConfig() : Ingress Slow Ingress Configuration 
 * 
 */ 
static ix_error ifSlowIngressConfig  
    ( 
    ingress      *pIntf, 
    int          meNum, 
    RmUengConfig *pUengConfig 
    ) 
{ 
 
  tIfIngressPortConfig *pPort; 
  ix_error             err; 
  int                  j; 
  unsigned char*       siPtr; 
  unsigned int         pSiPhys, pMacTablePhys; 
  SlowIngressHelper    *pSiH; 
  int                  siSize = sizeof(slow_ingress_control_block_t); 
 
  /* Create helper class */ 
 
  pSiH = new SlowIngressHelper; /* does this fail ?     */ 
 
  DBG_MSG("ifSlowIngressConfig : Called for ME %d.\n",meNum); 
 
  if((pUengConfig->numberOfPorts > SLOWINGRESS_MAX_NUM_PORTS) || 
     (pUengConfig->rfifoSlotCount < MAX_NUM_THREADS_PER_UENG))
    IGA_ERROR(IX_ERROR_UNSPECIFIED, 
      "ifSlowIngressConfig : Number of Ports OR Rfifo slot count INVALID.\n"); 
 
  /* Allocate memory for the control block */ 
 
  err = RmMalloc(RM_SRAM,&siPtr,siSize); 
   
  if (err)
    IGA_ERROR_CHAIN(err, RmMalloc); 
 
  DBG_MSG("ifSlowIngressConfig : Allocated Control Block handle 0x%x size %d bytes.\n", 
	  (unsigned int)siPtr,siSize); 
   
  /* get the physical address of the control block */ 
 
  if ((err = RmGetPhysOffset(RM_SRAM, siPtr, &pSiPhys)) != 0)
    IGA_ERROR_CHAIN(err, RmGetPhysOffset);
  
  /* get the physical address of the MAC filter table */ 
  if ((err = RmGetPhysOffset(RM_SRAM, pIntf->p_macFilterTable, 
                             &pMacTablePhys)) != 0) 
    IGA_ERROR_CHAIN(err, RmGetPhysOffset);
 
  DBG_MSG("ifSlowIngressConfig : Control Block buffer at 0x%x.\n",pSiPhys); 
  DBG_MSG("ifSlowIngressConfig : MAC filter table at 0x%x.\n", pMacTablePhys); 
  DBG_MSG("ifSlowIngressConfig : helper class is at 0x%p.\n",pSiH); 
 
  /* Initialize the helper class */ 
 
  err = pSiH->Init((unsigned int)   meNum,  
		   (unsigned int *) pUengConfig->rfifoSlots, 
		   (unsigned int)   pSiPhys, 
           (unsigned int)   pMacTablePhys,
		   (unsigned char)  pUengConfig->numberOfPorts, 
		   (unsigned int *) pUengConfig->portNumbers); 
   
  if (err)
    IGA_ERROR_CHAIN(err, pSiH->Init); 

  DBG_MSG("ifSlowIngressConfig : Created Slow Ingress Helper.\n"); 
 
  /* Now patch symbols */ 
   
  RmImportedSymbol    symbol; 
  bool                empty = false; 
 
  /* get the first symbol from the helper class */ 
 
  err = pSiH->GetFirstLinkerVar(symbol);  
  if (err) 
    IGA_ERROR_CHAIN(err, pSiH->GetFirstLinkerVar);  
 
  /* patch it in */ 
 
  err = RmUengPatchSymbols (meNum,&symbol,1); 
  if (err) 
    IGA_ERROR_CHAIN(err, RmUengPatchSymbols); 
     
  DBG_MSG("ifSlowIngressConfig : Patched %s , val %u for ME %d.\n", 
	  symbol.name,symbol.value, meNum); 
 
  /* Now loop until we have patched them all */ 
 
  while (1) 
    { 
       
      /* Get the next symbol */ 
      err = pSiH->GetNextLinkerVar(symbol, empty); 
      if (err) 
        IGA_ERROR_CHAIN(err, pSiH->GetNextLinkerVar); 
 
      /* Check if the list is empty */ 
      if (empty) 
	break; 
 
      /* patch the symbol */ 
      err = RmUengPatchSymbols (meNum,&symbol,1); 
      if (err) 
        IGA_ERROR_CHAIN(err, RmUengPatchSymbols); 
 
      DBG_MSG("ifSlowIngressConfig : Patched %s , val %u for ME %d.\n", 
	      symbol.name,symbol.value, meNum); 
     
    } 
 
    for( j=0; j < SLOWINGRESS_MAX_NUM_PORTS; j++) /* not numberOfPorts */ 
    { 
        if (j >= pUengConfig->numberOfPorts) 
	  break; 
 
        pPort             = &pIntf->port[pUengConfig->portNumbers[j]]; 

        pPort->type       = RM_UCODE_SLOW_INGRESS; 
        pPort->pHelper    = (void *)pSiH; 
        pPort->memHandle  = siPtr; 
        pPort->portType   = FAST_ETHERNET;  
        pPort->portNum    = pUengConfig->portNumbers[j]; 
	pPort->flags	 |= INGRESS_FLAGS_CONFIGURED; 
 
	/* Now set the port in promiscous mode by default */ 
	err = pSiH->SetFlags(pPort->portNum, INGRESS_FLAGS_UP | INGRESS_FLAGS_PROMISC); 
	 
	if (err) 
	  IGA_ERROR_CHAIN(err, pSiH->SetFlags); 
 
        DBG_MSG("ifSlowIngressConfig : Port %d now controlled by ME %d.\n", 
                 pPort->portNum, meNum); 
	
	pIntf->numPorts++;

    } 
 
    return 0; 
} 
 
/*************************************************************************** 
 * ifFastIngressConfig() : FAST Ingress Configuration 
 * 
 */ 
static ix_error ifFastIngressConfig  
    ( 
     ingress       *pIntf, 
     int           meNum1, 
     int           meNum2, 
     RmUengConfig *pUengConfig1, 
     RmUengConfig *pUengConfig2 
    ) 
{ 
    tIfIngressPortConfig *pPort; 
    ix_error             err; 
    unsigned char*       fiPtr; 
    unsigned int         pFiPhys, pMacTablePhys; 
    FastIngressHelper    *pFiH; 
    int                   fiSize = sizeof(fast_ingress_control_block_t); 
 
    /* allocate helper class */ 
 
    pFiH= new FastIngressHelper; /* does this fail ?     */ 
 
    DBG_MSG("ifFastIngressConfig : Called for MEs %d and %d.\n",meNum1,meNum2); 
 
    /* some sanity checks */ 
    /* 1. both uEngines refer to same port? */ 
 
    if((pUengConfig1->numberOfPorts != 1) || (pUengConfig2->numberOfPorts !=1) 
       || (pUengConfig1->portNumbers[0] != pUengConfig2->portNumbers[0]))
      IGA_ERROR(IX_ERROR_UNSPECIFIED, 
        "ifFastIngressConfig : uEngine port config is not valid.\n"); 
    
    /* 2. check if the passed port is Gig port or not ? */  
    /* 3. Verify uniqueness of rfifo slots. Is it done in helper->Init function ? */ 
 
    unsigned int threads[8],rfifo[8]; 
    int          i; 
    int          port; 
     
    /* assign threads */ 
 
    for(i=0;i<4;i++)   /* use MAX_THREADS */ 
        threads[i] = meNum1 * 4 + i; 
 
    for(i=0;i<4;i++)   /* use MAX_THREADS */ 
        threads[i+4] = meNum2 * 4 + i; 
 
    DBG_MSG("ifFastIngressConfig : Created thread IDs.\n"); 
     
    /* assign rfifo slots */ 
    for(i=0;i<4;i++) 
        rfifo[i] = pUengConfig1->rfifoSlots[i]; 
 
    for(i=0;i<4;i++) 
        rfifo[i+4] = pUengConfig2->rfifoSlots[i]; 
 
    DBG_MSG("ifFastIngressConfig : Read RFIFO slots.\n"); 
 
    /* Get the port number */ 
    port = pUengConfig1->portNumbers[0]; 
 
    DBG_MSG("ifFastIngressConfig : Controlling Port %d.\n",port); 
 
    /* allocate control block */ 
    err = RmMalloc(RM_SRAM,&fiPtr,fiSize); 
 
    if (err)
      IGA_ERROR_CHAIN(err, RmMalloc); 
 
    DBG_MSG("ifFastIngressConfig : Allocated Control Block handle 0x%x, size %d bytes.\n", 
             (unsigned int)fiPtr,fiSize); 
 
    /* Get the physical offset of the control block */ 
    err = RmGetPhysOffset(RM_SRAM, fiPtr,&pFiPhys); 
 
    if (err) 
      IGA_ERROR_CHAIN(err, RmGetPhysOffset);
  
    /* get the physical address of the MAC filter table */ 
    if ((err = RmGetPhysOffset(RM_SRAM, pIntf->p_macFilterTable, 
                               &pMacTablePhys)) != 0) 
      IGA_ERROR_CHAIN(err, RmGetPhysOffset);
 
    DBG_MSG("ifFastIngressConfig : Control Block buffer at 0x%x.\n",pFiPhys); 
    DBG_MSG("ifFastIngressConfig : MAC filter table at 0x%x.\n",
            pMacTablePhys); 
 
    /* Initialize the helper class */ 
    err = pFiH->Init ( 
		      8,                 /* number of threads */ 
		      threads,           /* associated threads */ 
		      rfifo,             /* rfifo slots */ 
		      (SRAM_ADDR)pFiPhys, /* Control block */ 
              (SRAM_ADDR)pMacTablePhys, /* Mac address filter table */
		      port 
		     ); 
    if (err) 
      IGA_ERROR_CHAIN(err, pFiH->Init);
 
    DBG_MSG("ifFastIngressConfig : Fast Ingress Helper created.\n"); 
 
    /* Set the port up in promiscous by default */ 
    err = pFiH->SetFlags(INGRESS_FLAGS_UP | INGRESS_FLAGS_PROMISC); 
     
    if (err) 
      IGA_ERROR_CHAIN(err, pFiH->SetFlags);
 
    /* chain threads */ 
    for(i=0; i<4; i++) 
    { 
     
      err = pFiH->ChainThreads(threads[i],threads[7-i]); 
       
      if (err) 
        IGA_ERROR_CHAIN(err, pFiH->ChainThreads);
 
      DBG_MSG("ifFastIngressConfig : Chained threads %d, %d.\n", 
	      threads[i],threads[7-i]); 
 
      err = pFiH->ChainThreads(threads[7-i],threads[(i+1)%4]); 
       
      if (err) 
        IGA_ERROR_CHAIN(err, pFiH->ChainThreads);
 
      DBG_MSG("ifFastIngressConfig : Chained threads %d, %d.\n", 
                   threads[7-i],threads[(i+1)%4]); 
    } 
 
    /* verify and update settings */ 
 
    err = pFiH->VerifyAndUpdate(); 
 
    if (err) 
      IGA_ERROR_CHAIN(err, pFiH->VerifyAndUpdate); 
 
    /* Now patch symbols */ 
     
    RmImportedSymbol    symbol; 
    bool                empty = false; 
 
    /* Get the first symbol */ 
    err = pFiH->GetFirstLinkerVar(symbol);  
     
    if (err) 
      IGA_ERROR_CHAIN(err, pFiH->GetFirstLinkerVar);  
 
    /* patch it in */ 
    err = RmUengPatchSymbols (symbol.meNumber,&symbol,1); 
         
    if (err) 
      IGA_ERROR_CHAIN(err, RmUengPatchSymbols);
     
    DBG_MSG("ifFastIngressConfig : Patched %s , val %u for ME %d.\n", 
	    symbol.name,symbol.value, meNum1); 
     
    /* Now loop until all symbols are found */ 
    while (1) 
    { 
       
      /* Get the next symbol */ 
      err = pFiH->GetNextLinkerVar(symbol, empty); 
 
      if (err) 
        IGA_ERROR_CHAIN(err, pFiH->GetNextLinkerVar); 
	 
      /* if list is empty then break */ 
      if (empty) 
	break; 
 
      /* patch the next symbol */ 
      err = RmUengPatchSymbols (symbol.meNumber,&symbol,1); 
         
      if (err) 
        IGA_ERROR_CHAIN(err, RmUengPatchSymbols); 
             
      DBG_MSG("ifFastIngressConfig : Patched %s , val %u for ME %d.\n", 
	      symbol.name,symbol.value, symbol.meNumber); 
 
    } 
 
    /* Set the port properties */ 
 
    pPort                   = &pIntf->port[port]; 
    pPort->type             = RM_UCODE_FAST_INGRESS; 
    pPort->pHelper          = (void *)pFiH; 
    pPort->memHandle        = fiPtr; 
    pPort->portType         = GIGABIT_ETHERNET;  
    pPort->portNum          = port; 
    pPort->flags	 |= INGRESS_FLAGS_CONFIGURED; 

    pIntf->numPorts++;

    return 0; 
 
} 
 
 
ix_error ix_fini(int ac,char *av[], ix_ace *pAce) 
{ 
  ix_error	        err; 
  int			i, j; 
  tIfIngressPortConfig *pPort; 
 
  (void)ac; (void)av;
  for( i=0; i < MAX_NUM_PORTS; i++)  
    { 
       
      pPort             = &pIng->port[i]; 

      if (pPort->memHandle == (unsigned char*) -1) 
	continue;
 
      /* check if we deleted this one before */ 
 
      for (j = 0; j < i; j++) 
	if (pIng->port[j].memHandle == pPort->memHandle) 
	  break; 
       
      if (j < i) 
	continue; 
       
      RmFree(pPort->memHandle); 
       
      if (pPort->portType == FAST_ETHERNET) 
	{ 
	  if (pPort->pHelper)	 
	    delete (SlowIngressHelper *)pPort->pHelper; 
	   
	} 
      else if(pPort->portType == GIGABIT_ETHERNET) 
	{ 
	  if (pPort->pHelper)	 
	    delete (FastIngressHelper *)pPort->pHelper; 
	} 
    } 

  /* Free the MAC filter table */
  RmFree(((ingress *)pAce)->p_macFilterTable);
    
  RmTerm();

  err = ingressAceIdlFini(); 
  if (err) 
    IGA_ERROR_CHAIN(err, ingressAceIdlFini); 
	 
  err = ix_ace_fini(pAce); 
  if(err) 
    IGA_ERROR_CHAIN(err, ix_ace_fini); 
 
  delete pIng; 
 
  return 0; 
 
} 
 
 
/***************************************************************************** 
 * IDL Interface implementation for Ingress (Egress also) 
 ****************************************************************************/ 
 
#ifdef	INGRESS_ACE_IDL 
#ifdef	__cplusplus 
extern "C" { 
#endif 
 
#include "ingress_ace_stub_c.h" 
#include "ingress_ace_sk_c.h" 
#include "ingress_ace_idl.h" 
 
/* 
 * local 
 */ 
ix_base_t	baseArray[3]; /* for two IDL interfaces */ 
 
/* checks if port is a valid port number */

#define IS_VALID_PORT(port) ((((port)>=0)&&((port) < MAX_NUM_PORTS)) ? 1 : 0) 
/*
#define IS_VALID_PORT(port) (0)
*/
#define	IS_VALID_MTU(x)		((x) > 0 ? 1 : 0)

/* checks if the port actually is configured */

#define PORT_CONFIGURED(pPort) (pPort->flags & INGRESS_FLAGS_CONFIGURED)

/************************************************************************ 
 *	ingressAceIdlInit() 
 */ 
ix_error	ingressAceIdlInit(void) 
{ 
 
  ix_error err; 
  ix_ace	*pAce = (ix_ace *)pIng; 
  CC_VMT_portMgmt* pVmtPort = 0; 
  CC_VMT_logicalIfMgmt *pVmtLogical = 0; 
  CC_VMT_event *pVmtEvent = 0; 
 
  err = sk_portMgmt_init (&baseArray[0],&pAce->cap[0]); 
  if (err) 
    IGA_ERROR_CHAIN(err, sk_portMgmt_init); 
 
  err = getCCVMT_portMgmt(&baseArray[0], &pVmtPort); 
  if (err) 
    IGA_ERROR_CHAIN(err, getCCVMT_portMgmt); 
 
  pVmtPort->_pCC_portMgmt_portGetPorts = portGetPorts;  
  pVmtPort->_pCC_portMgmt_portGetConfig = portGetConfig;  
  pVmtPort->_pCC_portMgmt_portSetConfig = portSetConfig;  
  pVmtPort->_pCC_portMgmt_portEnable = portEnable;  
  pVmtPort->_pCC_portMgmt_portDisable = portDisable;  
  pVmtPort->_pCC_portMgmt_portGetFlags = portGetFlags;  
  pVmtPort->_pCC_portMgmt_portSetFlags = portSetFlags;  
  pVmtPort->_pCC_portMgmt_portAddMacAddrFilter = portAddMacAddrFilter; 
  pVmtPort->_pCC_portMgmt_portRemoveMacAddrFilter = portRemoveMacAddrFilter; 
  pVmtPort->_pCC_portMgmt_portGetMacAddr = portGetMacAddr;  
  pVmtPort->_pCC_portMgmt_portSetMacAddr = portSetMacAddr;  
  pVmtPort->_pCC_portMgmt_portSetPromiscMode = portSetPromiscMode;  
  pVmtPort->_pCC_portMgmt_portClearPromiscMode = portClearPromiscMode;  
  pVmtPort->_pCC_portMgmt_portClearStats = portClearStats;  
  pVmtPort->_pCC_portMgmt_portGetSnmpStats = portGetSnmpStats; 
 
  DBG_MSG_IDL("ingressAceIdlInit : portMgmt init successful.\n"); 
 
  err = sk_logicalIfMgmt_init (&baseArray[1],&pAce->cap[0]); 
  if (err) 
    IGA_ERROR_CHAIN(err, sk_logicalIfMgmt_init); 
 
  err = getCCVMT_logicalIfMgmt(&baseArray[1], &pVmtLogical); 
  if (err) 
    IGA_ERROR_CHAIN(err, getCCVMT_logicalIfMgmt);
 
  pVmtLogical->_pCC_logicalIfMgmt_ifGetIfs = ifGetIfs; 
  pVmtLogical->_pCC_logicalIfMgmt_ifGetConfig = ifGetConfig; 
  pVmtLogical->_pCC_logicalIfMgmt_ifSetConfig = ifSetConfig; 
  pVmtLogical->_pCC_logicalIfMgmt_ifGetFlags = ifGetFlags; 
  pVmtLogical->_pCC_logicalIfMgmt_ifSetFlags = ifSetFlags; 
  pVmtLogical->_pCC_logicalIfMgmt_ifAddIf = ifAddIf; 
  pVmtLogical->_pCC_logicalIfMgmt_ifRemoveIf = ifRemoveIf; 
 
  DBG_MSG_IDL("ingressAceIdlInit : logicalIfMgmt init successful.\n"); 
 
  err = sk_event_init (&baseArray[2],&pAce->cap[0]); 
  if (err) 
    IGA_ERROR_CHAIN(err, sk_event_init);
 
  err = getCCVMT_event(&baseArray[2], &pVmtEvent); 
  if (err) 
    IGA_ERROR_CHAIN(err, getCCVMT_event);
 
  pVmtEvent->_pCC_event_eventRegister = eventRegister; 
  pVmtEvent->_pCC_event_eventUnregister = eventUnregister; 
 
  DBG_MSG_IDL("ingressAceIdlInit : event init successful.\n"); 
 
  return 0; 
 
} 
 
 
/************************************************************************ 
 *	ingressAceIdlFini() 
 */ 
ix_error	ingressAceIdlFini(void) 
{ 
 
  ix_error err; 
 
  err = sk_portMgmt_fini (&baseArray[0]); 
  if (err) 
    IGA_ERROR_CHAIN(err, sk_portMgmt_fini);
	 
  DBG_MSG_IDL("ingressAceIdlFini : portMgmt fini successful.\n"); 
 
  err = sk_logicalIfMgmt_fini (&baseArray[1]); 
  if (err) 
    IGA_ERROR_CHAIN(err, sk_logicalIfMgmt_fini);
	 
  DBG_MSG_IDL("ingressAceIdlFini : logicalIfMgmt fini successful.\n"); 
 
  return 0; 
} 
 
/************************************************************************ 
 *	portGetPorts() 
 * 
 * 	This function returns details of all configured ports. 
 */ 
ix_error	portGetPorts(ix_base_t *basep, tAPortConfig *pAbc) 
{ 
 
  int           i; 
  tPortConfig	*pCfg; 
  ix_error      err;
  int           count = 0;

  (void)basep; 
	 
  DBG_MSG_IDL("portGetPorts : Called, numPorts %d\n",pIng->numPorts); 

  /* Allocate memory for all the ports to be returned */ 
 
  pAbc->_buffer = (tPortConfig *)calloc (pIng->numPorts * sizeof(tPortConfig),1); 
	 
  if (!pAbc->_buffer)
    IGA_ERROR(IX_ERROR_OOM, "portGetPorts : Can't allocate memory for _buffer.\n"); 
	 
  pCfg = pAbc->_buffer; 
 
  /* Loop through the array of ports and return only those that are 
     actually present in hardware  
  */ 

  pAbc->_length = pAbc->_maximum = pIng->numPorts;

  for (i=0;i<MAX_NUM_PORTS;i++) 
    { 

      if (pIng->port[i].flags & INGRESS_FLAGS_CONFIGURED) 
	{ 

	  /* Get the flags from the helper class */
      
	  if ((err = portGetFlags(basep, i, (long unsigned int*) 
				  &(pCfg[count].flags)))
	      != 0)
	    IGA_ERROR_CHAIN(err, portGetFlags); 

	  /* copy the rest of the values in */

	  pCfg[count].portNum = pIng->port[i].portNum; 
	  pCfg[count].portType = pIng->port[i].portType; 
	  pCfg[count].mtu = pIng->port[i].mtu; 
	  pCfg[count].cost = pIng->port[i].cost; 
	  memcpy(pCfg[count].mac, pIng->port[i].mac, 6); 

	  /* This keeps track of how many valid ports we have seen */

	  count++;

	}	 
    } 
  
  return 0; 
 
} 
 
/************************************************************************ 
 *	portGetConfig() 
 * 
 * 	This function returns configuration of specified port. 
 */ 
ix_error	portGetConfig(ix_base_t *basep, long port,tPortConfig *pCfg) 
{ 
 
  tIfIngressPortConfig *pPort; 
  ix_error             err;

  DBG_MSG_IDL("portGetConfig : Called.\n"); 
	 
  if (!IS_VALID_PORT(port)) 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portGetConfig : port %d is not valid.\n", (int)port); 
	 
  pPort = &pIng->port[port]; 
 
  /* check if this is actually a port that exists 
     in hardware. If so return info on it. 
  */ 
 
  if (PORT_CONFIGURED(pPort))
    { 
      
      /* Get the flags from the helper class */
      
      if ((err = portGetFlags(basep, port, (long unsigned int*) 
			      &(pCfg->flags)))
	  != 0)
        IGA_ERROR_CHAIN(err, portGetFlags);

      pCfg->portNum = pPort->portNum; 
      pCfg->portType = pPort->portType; 
      pCfg->mtu = pPort->mtu; 
      pCfg->cost = pPort->cost; 
      memcpy(pCfg->mac, pPort->mac, 6); 

    } 
  else 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portGetConfig : port %d not configured.\n", (int)port); 
   
  return 0; 
 
} 
 
/************************************************************************ 
 *	portSetConfig() 
 * 
 * 	This function sets configuration of specified port.	 
 * 	Currently, this is MTU,cost. 
 */ 
ix_error portSetConfig(ix_base_t *basep, long port,const tPortConfig *pCfg) 
{ 
 
  tIfIngressPortConfig *pPort; 
  ix_error             err; 
  tMacAddr             macAddr; 
 
  DBG_MSG_IDL("portSetConfig : Called.\n"); 
	 
  if (!IS_VALID_PORT(port)) 
  {
      DBG_ERR("portSetConfig : port %d is not valid.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portSetConfig : port %d is not valid.\n", (int)port); 
  }

  if (!IS_VALID_MTU(pCfg->mtu))
  {
      DBG_ERR("portSetConfig : MTU %d is not valid.\n", (int)pCfg->mtu); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portSetConfig : MTU %d is not valid.\n", (int)pCfg->mtu); 
  }
	 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
  {
      DBG_ERR("portSetConfig : port %d not configured.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portSetConfig : port %d not configured.\n", (int)port); 
  }
 
  pPort->mtu = pCfg->mtu; 
  pPort->cost = pCfg->cost; 
   
  /* Set the flags */ 
 
  if ((err = portSetFlags(basep, port, pCfg->flags)) != 0) 
  {
    IGA_ERROR_CHAIN(err, portSetFlags);
  }
 
  memcpy(macAddr.mac,pCfg->mac, 6); 
 
  /* Set the MAC address */ 
 
  if ((err = portSetMacAddr(basep, port, &macAddr)) != 0) 
    IGA_ERROR_CHAIN(err, portSetMacAddr); 

  // [SYNC] ??? does flags include enable & disable
  tListeners *pListen;
  for (pListen = pListenHead; pListen; pListen = pListen->pNext) 
    {
      if (ix_oms_is_connected(pListen->base)) 
	{
	  stub_ifaceEvent_eventSetMTU(pListen->base, port, pCfg->mtu);
	  stub_ifaceEvent_eventSetL2Address(pListen->base, port, (ifaceEvent_tMac *)&macAddr); 
	}
    }
  // [SYNC]

  return 0; 
 
} 
 
/************************************************************************ 
 *	portEnable() 
 * 
 * 	This function enables the port for both TX and RX 
 * 	Status is reflected in FLAG settings. 
 */ 
ix_error	portEnable(ix_base_t *basep, long port) 
{ 
 
  ix_error             err; 
  tIfIngressPortConfig *pPort; 

  (void)basep;	 
  DBG_MSG_IDL("portEnable : Called.\n"); 
	 
  if (!IS_VALID_PORT(port)) 
  {
      DBG_ERR("portEnable : port %d is invalid.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portEnable : port %d is invalid.\n", (int)port); 
  }
 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
  {
      DBG_ERR("portEnable : port %d not configured.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portEnable : port %d not configured.\n", (int)port); 
  }
 
  if (pPort->portType == FAST_ETHERNET) 
    { 
	 
      SlowIngressHelper *pH = (SlowIngressHelper *)(pPort->pHelper); 
      unsigned int flags; 
      int mode = TX_AND_RX; 
       
      /* Work with helper classes to get and then set the flags */ 
 
      if ((err = pH->GetFlags((uint32_t)port,flags))) 
        IGA_ERROR_CHAIN(err, pH->GetFlags);
	 
      flags |= INGRESS_FLAGS_UP; 
 
      if ((err = pH->SetFlags((uint32_t)port,(uint32_t)flags))) 
        IGA_ERROR_CHAIN(err, pH->SetFlags); 
	 
      /* start the driver */ 
 
      if (ioctl(pPort->drvFd,START_DEVICE,&mode)<0) 
        IGA_ERROR(IX_ERROR_UNSPECIFIED, 
	  "portEnable : Can't start port %d.\n", (int)port); 
    } 
    else if (pPort->portType == GIGABIT_ETHERNET) 
    { 
 
      FastIngressHelper *pH = (FastIngressHelper *)(pPort->pHelper); 
      unsigned int flags; 
      unsigned short mode; 
 
      /* USe the helper classes to let the microengine know */ 
 
      flags  = pH->GetFlags(); 
      flags |= INGRESS_FLAGS_UP; 
 
      if ((err = pH->SetFlags((uint32_t)flags))) 
        IGA_ERROR_CHAIN(err, pH->SetFlags); 
 
      /* turn driver on */ 
 
      if (ioctl(pPort->drvFd,ENABLE_XMIT,&mode)<0) 
        IGA_ERROR(IX_ERROR_UNSPECIFIED, 
	  "portEnable : Can't start port tx %d.\n", (int)port); 
	 
      if (ioctl(pPort->drvFd,ENABLE_RX,&mode)<0) 
        IGA_ERROR(IX_ERROR_UNSPECIFIED, 
	  "portEnable : Can't start port rx %d.\n", (int)port); 
    } 
 
  pPort->flags |= INGRESS_FLAGS_UP; 


  // [SYNC] 
  tListeners *pListen;
  for (pListen = pListenHead; pListen; pListen = pListen->pNext) 
    {
      if (ix_oms_is_connected(pListen->base)) 
	  stub_ifaceEvent_eventEnableInterface(pListen->base, port);
    }
  // [SYNC]

  return 0; 
 
} 
 
/************************************************************************ 
 *	portDisable() 
 * 
 * 	This function disables the port from both TX and RX  
 * 	Status is reflected in FLAG settings. 
 */ 
ix_error	portDisable(ix_base_t *basep, long port) 
{ 
 
  ix_error err; 
  tIfIngressPortConfig *pPort; 

  (void)basep;	 
  DBG_MSG_IDL("portDisable : called.\n"); 
 
  if (!IS_VALID_PORT(port)) 
  {
      DBG_ERR("portDisable : port %d is invalid.\n", (int)port); 
    IGA_ERROR(IX_ERROR_UNSPECIFIED, 
      "portDisable : port %d is invalid.\n", (int)port); 
  }
 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
  {
      DBG_ERR("portDisable : port %d. not configured.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portDisable : port %d. not configured.\n", (int)port); 
   }
	 
  if (pPort->portType == FAST_ETHERNET) 
    { 
	 
      SlowIngressHelper *pH = (SlowIngressHelper *)(pPort->pHelper); 
      unsigned int flags; 
 
      /* Tell the helper clases */ 
 
      if ((err = pH->GetFlags((uint32_t)port,flags))) 
        IGA_ERROR_CHAIN(err, pH->GetFlags); 
 
      flags &= ~INGRESS_FLAGS_UP; 
       
      if ((err = pH->SetFlags((uint32_t)port,(uint32_t)flags))) 
        IGA_ERROR_CHAIN(err, pH->SetFlags); 
	 
      /* octmac driver needs to be informed */ 
 
      if (ioctl(pPort->drvFd,STOP_DEVICE,NULL)<0) 
	IGA_ERROR(IX_ERROR_UNSPECIFIED, 
	  "portDisable : Can't stop port %d.\n", (int)port); 
    } 
    else if (pPort->portType == GIGABIT_ETHERNET) 
    { 
 
      FastIngressHelper *pH = (FastIngressHelper *)(pPort->pHelper); 
      unsigned int flags; 
      unsigned short mode; 
 
      flags  = pH->GetFlags(); 
      flags &= ~INGRESS_FLAGS_UP; 
 
      if ((err = pH->SetFlags((uint32_t)flags))) 
        IGA_ERROR_CHAIN(err, pH->SetFlags); 
	 
      /* gigamac stuff */ 
      if (ioctl(pPort->drvFd,DISABLE_XMIT,&mode)<0) 
        IGA_ERROR(IX_ERROR_UNSPECIFIED, 
	  "portDisable : Can't stop port tx %d.\n", (int)port); 
	 
      if (ioctl(pPort->drvFd,DISABLE_RX,&mode)<0) 
        IGA_ERROR(IX_ERROR_UNSPECIFIED, 
	  "portDisable : Can't stop port rx %d.\n", (int)port); 

      /* CR #1043 Fix. Octal appears to reset counters upon disable. 
         Hence this hack.
         */
      if (ioctl(pPort->drvFd,RESET_COUNTER,&mode)<0) 
        IGA_ERROR(IX_ERROR_UNSPECIFIED, 
	  "portDisable : Can't reset port counters %d.\n", (int)port); 
    } 
 
  pPort->flags &= ~INGRESS_FLAGS_UP; 


  // [SYNC] 
  tListeners *pListen;
  for (pListen = pListenHead; pListen; pListen = pListen->pNext) 
    {
      if (ix_oms_is_connected(pListen->base)) 
	  stub_ifaceEvent_eventDisableInterface(pListen->base, port);
    }
  // [SYNC]

  return 0; 
 
} 
 
 
/************************************************************************ 
 *	portGetFlags() 
 * 
 * 	This function returns the flags field of in the control block 
 * 	structure. 
 */ 
ix_error	portGetFlags(ix_base_t *basep, long port,unsigned long *pFlags) 
{ 
 
  ix_error err; 
  tIfIngressPortConfig *pPort; 

  (void)basep;
  DBG_MSG_IDL("portGetFlags : Called.\n"); 
	 
  if (!IS_VALID_PORT(port)) 
    IGA_ERROR(IX_ERROR_UNSPECIFIED, 
      "portGetFlags : port %d is invalid.\n", (int)port); 
 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
    IGA_ERROR(IX_ERROR_RANGE, 
      "portGetFlags : port %d not configured.\n", (int)port); 
	 
  if (pPort->portType == FAST_ETHERNET) 
    { 
      SlowIngressHelper *pH = (SlowIngressHelper *)(pPort->pHelper); 
      unsigned int flags; 
	 
      if ((err = pH->GetFlags((uint32_t)port,flags))) 
        IGA_ERROR_CHAIN(err, pH->GetFlags);

      *pFlags = flags; 
    } 
    else if (pPort->portType == GIGABIT_ETHERNET) 
    { 
      FastIngressHelper *pH = (FastIngressHelper *)(pPort->pHelper); 
      *pFlags  = pH->GetFlags(); 
    } 
	 
  return 0; 
 
} 
 
/************************************************************************ 
 *	portSetFlags() 
 * 
 * 	This function sets the flags field of the control block 
 * 	structure. The flags field of the port structure is also updated. 
 */ 
ix_error	portSetFlags(ix_base_t *basep, long port,unsigned long flags) 
{ 
  ix_error err; 
  tIfIngressPortConfig *pPort; 

  (void)basep;	 
  DBG_MSG_IDL("portSetFlags : Called.\n"); 
   
  if (!IS_VALID_PORT(port)) 
  {
      DBG_ERR("portSetFlags : port %d is not valid.\n", (int)port); 
    IGA_ERROR(IX_ERROR_UNSPECIFIED, 
      "portSetFlags : port %d is not valid.\n", (int)port); 
  }
 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
  {
      DBG_ERR("portSetFlags : port %d not configured.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portSetFlags : port %d not configured.\n", (int)port); 
  }

  if (pPort->portType == FAST_ETHERNET) 
    { 
      SlowIngressHelper *pH = (SlowIngressHelper *)(pPort->pHelper); 
      if ((err = pH->SetFlags((uint32_t)port,(uint32_t)flags))) 
        IGA_ERROR_CHAIN(err, pH->SetFlags); 
    } 
    else if (pPort->portType == GIGABIT_ETHERNET) 
    { 
      FastIngressHelper *pH = (FastIngressHelper *)(pPort->pHelper); 
      if ((err = pH->SetFlags((uint32_t)flags))) 
        IGA_ERROR_CHAIN(err, pH->SetFlags); 
    } 
 
  pPort->flags = (pPort->flags & INGRESS_PORT_LOCAL_FLAGS_MASK) | flags; 
  return 0; 
 
} 
 
/************************************************************************ 
 *	portSetMacAddr() 
 * 
 *	This function returns all the MAC addresses configured 
 * 	for this port. This is essentially an address filter  
 * 	list. 
 */ 
ix_error	portSetMacAddr(ix_base_t *basep, long port,const tMacAddr *pAddr) 
{ 
 
  ix_error err; 
  tIfIngressPortConfig *pPort; 
  char mymac[]={0x0,0x0,0x0,0x0,0x0,0x0}; 

  (void) basep;	 
  DBG_MSG_IDL("portSetMacAddr : Called.\n"); 
   
  if (!IS_VALID_PORT(port)) 
  {
      DBG_ERR("portSetMacAddr : port %d is not valid.\n", (int)port); 
    IGA_ERROR(IX_ERROR_UNSPECIFIED, 
      "portSetMacAddr : port %d is not valid.\n", (int)port); 
  }

  if (!isValidMacAddr(pAddr->mac))
  {
      DBG_ERR("portSetMacAddr : MAC address passed is INVALID.\n"); 
    IGA_ERROR(IX_ERROR_UNSPECIFIED, 
      "portSetMacAddr : MAC address passed is INVALID.\n"); 
  }
 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
  {
      DBG_ERR("portSetMacAddr : port %d not configured.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portSetMacAddr : port %d not configured.\n", (int)port); 
  }
 
  if (!memcmp(pPort->mac,mymac,MAX_HWARE_ADDR_LEN)) 
    { 
 
      memcpy(pPort->mac,pAddr->mac,MAX_HWARE_ADDR_LEN); 
       
      DBG_MSG_IDL("portSetMacAddr : Set %x %x %x %x %x %x.\n", 
	      pPort->mac[0], pPort->mac[1], pPort->mac[2], pPort->mac[3], 
	      pPort->mac[4], pPort->mac[5]); 
		 
      if (pPort->portType == FAST_ETHERNET) 
	{ 
	  SlowIngressHelper *pH = (SlowIngressHelper *)(pPort->pHelper); 
	   
	  if ((err = pH->AddMacAddrFilter((uint32_t)port,(uint8_t *)pPort->mac))) 
        IGA_ERROR_CHAIN(err, pH->AddMacAddrFilter); 
	} 
      else if (pPort->portType == GIGABIT_ETHERNET) 
	{ 
	  FastIngressHelper *pH = (FastIngressHelper *)(pPort->pHelper); 
	   
	  if ((err = pH->AddMacAddrFilter((uint8_t *)pPort->mac))) 
        IGA_ERROR_CHAIN(err, pH->AddMacAddrFilteri); 
	} 

      // [SYNC] ??? does flags include enable & disable
      tListeners *pListen;
      for (pListen = pListenHead; pListen; pListen = pListen->pNext) 
	{
	  if (ix_oms_is_connected(pListen->base)) 
	    stub_ifaceEvent_eventSetL2Address(pListen->base, port, (const ifaceEvent_tMac *)pAddr); 
	}
      // [SYNC]

      return 0; 
    } 
  else 
    { 
      IGA_ERROR(IX_ERROR_RANGE,
        "portSetMacAddr : Already exists %x %x %x %x %x %x.\n", 
	      pPort->mac[0], pPort->mac[1], pPort->mac[2], pPort->mac[3], 
	      pPort->mac[4], pPort->mac[5]); 
    } 
} 
 
/************************************************************************ 
 *	portGetMacAddr() 
 * 
 */ 
ix_error	portGetMacAddr(ix_base_t *basep, long port,tMacAddr *pAddr) 
{ 
 
  tIfIngressPortConfig *pPort; 
  (void) basep;	 
  DBG_MSG_IDL("portGetMacAddr : Called.\n"); 
	 
  if (!IS_VALID_PORT(port)) 
    IGA_ERROR(IX_ERROR_UNSPECIFIED, 
      "portGetMacAddr : port %d is not valid.\n", (int)port); 
	 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
    IGA_ERROR(IX_ERROR_RANGE, 
      "portGetMacAddr : port %d not configured.\n", (int)port); 
 
  if (!pAddr) 
    IGA_ERROR(IX_ERROR_NULL, "portGetMacAddr : NULL passed.\n"); 
 
  memcpy(pAddr->mac,pPort->mac,MAX_HWARE_ADDR_LEN); 
  return 0; 
 
} 
 
/************************************************************************ 
 *	portAddMacAddrFilter() 
 * 
 * 	This function sets a MAC address by adding it in the 
 * 	INGRESS mac address filter. 
 */ 
ix_error	portAddMacAddrFilter(ix_base_t *basep, long port,const tMacAddr *pAddr) 
{ 
 
  ix_error             err; 
  tIfIngressPortConfig *pPort; 
  int                  i; 
  unsigned char macBuf[6];
  (void) basep;	 
  DBG_MSG_IDL("portAddMacAddrFilter : Called.\n"); 
 
  if (!IS_VALID_PORT(port)) 
  {
      DBG_ERR("portAddMacAddrFilter : port %d is not valid.\n", (int)port); 
    IGA_ERROR(IX_ERROR_UNSPECIFIED, 
      "portAddMacAddrFilter : port %d is not valid.\n", (int)port); 
  }
	 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
  {
      DBG_ERR("portAddMacAddrFilter : port %d not configured.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portAddMacAddrFilter : port %d not configured.\n", (int)port); 
  }

  memcpy(macBuf, pAddr->mac, 6); 
  if (!isValidMacAddr(macBuf))
  {
      DBG_ERR("portAddMacAddrFilter : MAC address passed is INVALID.\n"); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portAddMacAddrFilter : MAC address passed is INVALID.\n"); 
  }

  if (pPort->portType == FAST_ETHERNET) 
    { 
       
      SlowIngressHelper *pH = (SlowIngressHelper *)(pPort->pHelper); 
       
      /* Try and add the address. If we get an error indicating we 
	 are out of memory then allocate some  
      */ 
 
      for (i = 0; i < 2; i++) 
	{ 
 
	  err = pH->AddMacAddrFilter((uint32_t)port,macBuf); 
 
	  if (err == 0) 
	    break; 
 
	  IGA_ERROR_CHAIN(err, pH->AddMacAddrFilter); 
	} 
	 
    } 
  else if (pPort->portType == GIGABIT_ETHERNET) 
    { 
 
      FastIngressHelper *pH = (FastIngressHelper *)(pPort->pHelper); 
 
      /* Try and add the address. If we get an error indicating we 
	 are out of memory then allocate some  
      */ 
 
      for (i = 0; i < 2; i++) 
	{ 
	   
	  err = pH->AddMacAddrFilter(macBuf); 
 
	  if (err == 0) 
	    break; 
 
	  IGA_ERROR_CHAIN(err, pH->AddMacAddrFilter); 
	} 
    } 
   
  return 0; 
 
} 
 
 
/************************************************************************ 
 *	portRemoveMacAddrFilter() 
 * 
 * 	This function removes a MAC address from the address  
 * 	filter list. 
 */ 
ix_error	portRemoveMacAddrFilter(ix_base_t *basep, long port, const tMacAddr *pAddr) 
{ 
 
  ix_error err; 
  tIfIngressPortConfig *pPort; 
  unsigned char macBuf[6]; /* get rid of compiler warnings for const */
  (void) basep;	 
  DBG_MSG_IDL("portRemoveMacAddrFilter : Called.\n"); 
 
  if (!IS_VALID_PORT(port)) 
  {
      DBG_ERR("portRemoveMacAddrFilter : port %d is not valid.\n", (int)port); 
    IGA_ERROR(IX_ERROR_UNSPECIFIED, 
      "portRemoveMacAddrFilter : port %d is not valid.\n", (int)port); 
  }
	 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
  {
      DBG_ERR("portRemoveMacAddrFilter : port %d not configured.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portRemoveMacAddrFilter : port %d not configured.\n", (int)port); 
  }

  memcpy(macBuf, pAddr->mac, 6); 
  if (!isValidMacAddr(macBuf))
  {
      DBG_ERR("portRemoveMacAddrFilter : MAC address passed is INVALID.\n"); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portRemoveMacAddrFilter : MAC address passed is INVALID.\n"); 
  }

  if (pPort->portType == FAST_ETHERNET) 
    { 
      SlowIngressHelper *pH = (SlowIngressHelper *)(pPort->pHelper); 
 
      if ((err = pH->RemoveMacAddrFilter((uint32_t)port,macBuf))) 
        IGA_ERROR_CHAIN(err, pH->RemoveMacAddrFilter); 
    } 
  else if (pPort->portType == GIGABIT_ETHERNET) 
    { 
      FastIngressHelper *pH = (FastIngressHelper *)(pPort->pHelper); 
      if ((err = pH->RemoveMacAddrFilter(macBuf)))
        IGA_ERROR_CHAIN(err, pH->RemoveMacAddrFilter); 
    } 
   
  return 0; 
 
} 
 
/************************************************************************ 
 *	portSetPromiscMode() 
 * 
 *	This function sets the port in promiscuous mode 
 */ 
ix_error	portSetPromiscMode(ix_base_t *basep, long port) 
{ 
 
  ix_error err; 
  tIfIngressPortConfig *pPort; 
  (void) basep;	 
  DBG_MSG_IDL("portSerPromiscMode : Called.\n"); 
	 
  if (!IS_VALID_PORT(port)) 
  {
      DBG_ERR("portSetPromiscMode : port %d is not valid.\n", (int)port); 
    IGA_ERROR(IX_ERROR_UNSPECIFIED, 
      "portSetPromiscMode : port %d is not valid.\n", (int)port); 
  }
	 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
  {
      DBG_ERR("portSetPromiscMode : port %d not configured.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portSetPromiscMode : port %d not configured.\n", (int)port); 
  }
 
  if (pPort->portType == FAST_ETHERNET) 
    { 
      SlowIngressHelper *pH = (SlowIngressHelper *)(pPort->pHelper); 
      unsigned int flags; 
	 
      if ((err = pH->GetFlags((uint32_t)port,flags)))
        IGA_ERROR_CHAIN(err, pH->GetFlags); 
       
      flags |= INGRESS_FLAGS_PROMISC; 
 
      if ((err = pH->SetFlags((uint32_t)port,flags))) 
        IGA_ERROR_CHAIN(err, pH->SetFlags); 
 
    } 
  else if(pPort->portType == GIGABIT_ETHERNET) 
    { 
      FastIngressHelper *pH = (FastIngressHelper *)(pPort->pHelper); 
      unsigned int flags; 
 
      flags  = pH->GetFlags(); 
      flags |= INGRESS_FLAGS_PROMISC; 
 
      if ((err = pH->SetFlags(flags))) 
        IGA_ERROR_CHAIN(err, pH->SetFlags); 
    } 
	 
  pPort->flags |= INGRESS_FLAGS_PROMISC; 
 
  return 0; 
 
} 
 
/************************************************************************ 
 *	portClearPromiscMode() 
 * 
 * 	This function brings the port out of promiscuous mode 
 */ 
ix_error  	portClearPromiscMode(ix_base_t *basep, long port) 
{ 
 
  ix_error err; 
  tIfIngressPortConfig *pPort; 
  (void) basep;	 
  DBG_MSG_IDL("portClearPromiscMode : Called.\n"); 
	 
  if (!IS_VALID_PORT(port)) 
  {
      DBG_ERR("portClearPromiscMode : port %d is not valid.\n", (int)port); 
    IGA_ERROR(IX_ERROR_UNSPECIFIED, 
      "portClearPromiscMode : port %d is not valid.\n", (int)port); 
  }
	 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
  {
      DBG_ERR("portClearPromiscMode : port %d not configured.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portClearPromiscMode : port %d not configured.\n", (int)port); 
  }
 
  if (pPort->portType == FAST_ETHERNET) 
    { 
       
      SlowIngressHelper *pH = (SlowIngressHelper *)(pPort->pHelper); 
      unsigned int flags; 
	 
      if ((err = pH->GetFlags((uint32_t)port,flags))) 
        IGA_ERROR_CHAIN(err, pH->GetFlags);
	 
      flags &= ~INGRESS_FLAGS_PROMISC; 
       
      if ((err = pH->SetFlags((uint32_t)port,flags))) 
        IGA_ERROR_CHAIN(err, pH->SetFlags); 
 
    } 
  else if(pPort->portType == GIGABIT_ETHERNET) 
    { 
      FastIngressHelper *pH = (FastIngressHelper *)(pPort->pHelper); 
      unsigned int flags; 
       
      flags  = pH->GetFlags(); 
      flags &= ~INGRESS_FLAGS_PROMISC; 
 
      if ((err = pH->SetFlags(flags))) 
        IGA_ERROR_CHAIN(err, pH->SetFlags); 
    } 
 
  pPort->flags &= ~INGRESS_FLAGS_PROMISC; 
  return 0; 
 
} 
 
/************************************************************************ 
 *	portClearStats() 
 * 
 * 	This function clears the stats of specified port 
 */ 
ix_error	portClearStats(ix_base_t *basep, long port) 
{ 
   
  tIfIngressPortConfig *pPort; 
  (void) basep;	 
  DBG_MSG_IDL("portClearStats : Called.\n"); 
	 
  if (!IS_VALID_PORT(port)) 
  {
      DBG_ERR("portClearStats : port %d is not valid.\n", (int)port); 
    IGA_ERROR(IX_ERROR_UNSPECIFIED, 
      "portClearStats : port %d is not valid.\n", (int)port); 
  }
	 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
  {
      DBG_ERR("portClearStats : port %d not configured.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "portClearStats : port %d not configured.\n", (int)port); 
  }
 
  if (pPort->portType == FAST_ETHERNET) 
    { 
      if(ioctl(pPort->drvFd,RESET_STATS,NULL)<0) 
        IGA_ERROR(IX_ERROR_UNSPECIFIED, 
	  "portClearStats : Can't clear stats for port %d.\n",(int)port); 
    } 
  else if(pPort->portType == GIGABIT_ETHERNET) 
    { 
      if(ioctl(pPort->drvFd,RESET_COUNTER,NULL)<0) 
        IGA_ERROR(IX_ERROR_UNSPECIFIED, 
	  "portClearStats : Can't clear stats for port %d.\n",(int)port); 
    } 
 
  return 0; 
 
} 
 
/************************************************************************ 
 *	portGetSnmpStats() 
 * 
 * 	This function gets stats from specified port. 
 */ 
ix_error	portGetSnmpStats(ix_base_t *basep, long port,tPortSnmpStats *pStats) 
{ 
	 
  tIfIngressPortConfig *pPort; 
  (void) basep;	 
  DBG_MSG_IDL("portGetSnmpStats : Called.\n"); 
 
  if (!IS_VALID_PORT(port)) 
    IGA_ERROR(IX_ERROR_UNSPECIFIED, 
      "portGetSnmpStats : port %d is not valid.\n", (int)port); 
	 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
    IGA_ERROR(IX_ERROR_RANGE, 
      "portGetSnmpStats : port %d not configured.\n", (int)port); 
 
  if (pPort->portType == FAST_ETHERNET) 
    { 
      tOctMacSnmpStats snmp ;
      memset(&snmp, 0, sizeof(snmp)); 
      if(ioctl(pPort->drvFd,GET_SNMP_STATS,(long)&snmp)<0) 
        IGA_ERROR(IX_ERROR_UNSPECIFIED,  
	  "portGetSnmpStats : Can't get stats for port %d.\n",(int)port); 
  	 
      pStats->rcvdFramesOk = snmp.FramesReceivedOK; 
      pStats->sentFramesOk = snmp.FramesTransmittedOK; 
      pStats->rcvdBytes = snmp.OctetsReceivedOK; 
      pStats->sentBytes = snmp.OctetsTransmittedOK; 
      pStats->sentMCastFrames = snmp.MulticastFramesXmittedOK; 
      pStats->rcvdMCastFrames = snmp.MulticastFramesReceivedOK; 
      pStats->sentBCastFrames = snmp.BroadcastFramesXmittedOK; 
      pStats->rcvdBCastFrames = snmp.BroadcastFramesReceivedOK; 	 
       
    } 
  else if(pPort->portType == GIGABIT_ETHERNET) 
    { 
      SNMP_STAT snmp;
      memset(&snmp, 0, sizeof(snmp));
      if(ioctl(pPort->drvFd,GET_SNMP_STAT,&snmp)<0) 
        IGA_ERROR(IX_ERROR_UNSPECIFIED, 
	  "portGetSnmpStats : Can't get stats for port %d.\n",(int)port); 
 
      pStats->rcvdFramesOk = snmp.fr_ok; 
      pStats->sentFramesOk = snmp.ft_ok; 
      pStats->rcvdBytes = snmp.oct_rx_ok; 
      pStats->sentBytes = snmp.oct_tx_ok; 
      pStats->sentMCastFrames = snmp.mlt_ftx_ok; 
      pStats->rcvdMCastFrames = snmp.mlt_frx_ok; 
      pStats->sentBCastFrames = snmp.brd_ftx_ok; 
      pStats->rcvdBCastFrames = snmp.brd_frx_ok; 	 
 
    } 
	 
  return 0; 
 
} 
 
/*************************************************************** 
 * IDL implementation of Logical interface. 
 */ 
 
 
ix_error	ifGetIfs(ix_base_t *basep, long port, tAIfConfig *pIf) 
{ 
 
  tIfIngressPortConfig  *pPort; 
  tIfIngressLogicConfig *pTemp; 
  tIfConfig	        *pCfg; 
  int                   i; 
  (void) basep;	 
  DBG_MSG_IDL("ifGetIfs : Called.\n"); 
 
  if (pIf == NULL)
    IGA_ERROR(IX_ERROR_NULL, "ifGetIfs : Null passed.\n"); 
	 
  if (!IS_VALID_PORT(port)) 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifGetIfs : port %d is not valid.\n", (int)port); 
	 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifGetIfs : port %d not configured.\n", (int)port); 
 
  /* Find the number of interfaces */ 
 
  for(i=0, pTemp = pPort->pLogicIf; pTemp; i++, pTemp = pTemp->pNext); 
 
  pIf->_maximum = i ;  
  pIf->_length = i ; 
 
  DBG_MSG_IDL("ifGetIfs:Number of logical interfaces is %d\n", i); 
 
  if (i) 
    { 
	 
      pIf->_buffer = (tIfConfig *)calloc (i * sizeof(tIfConfig),1);	 
	 
      if (pIf->_buffer == NULL) 
        IGA_ERROR(IX_ERROR_OOM,
           "ifGetIfs : pIf->_buffer is null.\n"); 
 
      /* do I need to do anything with _release ? */ 
 
      for (pCfg = pIf->_buffer, pTemp = pPort->pLogicIf;i>0;i--, pTemp = pTemp->pNext, pCfg++) 
	{ 
	  pCfg->portNum = port; 
	  pCfg->ifNum = pTemp->ifNum; 
	  pCfg->ipV4Addr = pTemp->ipV4Addr;	 
	  pCfg->ipV4Mask = pTemp->ipV4Mask;	 
	  pCfg->flags = pTemp->flags; 
	  strncpy(pCfg->name,pTemp->name, INGRESS_LOGIC_IF_MAX_NAME_LEN); 
	} 
    } 
 
  return 0; 
 
} 
 
ix_error ifGetConfig(ix_base_t *basep, long port, long ifNum,tIfConfig *pCfg) 
{ 
	 
  tIfIngressPortConfig *pPort; 
  tIfIngressLogicConfig *pTemp; 
  (void) basep;	 
  DBG_MSG_IDL("ifGetConfig : Called.\n"); 
   
  if (!IS_VALID_PORT(port)) 
    IGA_ERROR(IX_ERROR_UNSPECIFIED, 
      "ifGetConfig : port %d is not valid.\n", (int)port); 
	 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifGetConfig : port %d not configured.\n", (int)port); 
 
  if (ifNum < 0)
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifGetConfig : ifNum %d can't be negative.\n", (int)ifNum); 

  for(pTemp = pPort->pLogicIf;pTemp;pTemp = pTemp->pNext) 
    if (pTemp->ifNum == ifNum) break; 
 
  if (!pTemp) 
    IGA_ERROR(IX_ERROR_RANGE, "ifGetConfig : ifNum %d not found.\n", (int)ifNum); 
 
  pCfg->ifNum = pTemp->ifNum; 
  pCfg->ipV4Addr = pTemp->ipV4Addr;	 
  pCfg->ipV4Mask = pTemp->ipV4Mask;	 
  pCfg->flags = pTemp->flags; 
 
  strncpy(pCfg->name,pTemp->name, INGRESS_LOGIC_IF_MAX_NAME_LEN); 
 
  return 0; 
 
} 
 
ix_error	ifSetConfig(ix_base_t *basep, long port, long ifNum,const tIfConfig *pCfg) 
{ 
 
  tIfIngressPortConfig *pPort; 
  tIfIngressLogicConfig *pTemp; 
  (void) basep;	 
  DBG_MSG_IDL("ifSetConfig : Called.\n"); 
 
  if (!IS_VALID_PORT(port)) 
  {
      DBG_ERR("ifSetConfig : port %d is not valid.\n", (int)port); 
    IGA_ERROR(IX_ERROR_UNSPECIFIED, 
      "ifSetConfig : port %d is not valid.\n", (int)port); 
  }
	 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
  {
      DBG_ERR("ifSetConfig : port %d not configured.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifSetConfig : port %d not configured.\n", (int)port); 
  }

  if (ifNum < 0)
  {
      DBG_ERR("ifSetConfig : ifNum %d can't be negative.\n", (int)ifNum); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifSetConfig : ifNum %d can't be negative.\n", (int)ifNum); 
  }

  if (!isValidIpAddr(pCfg->ipV4Addr, pCfg->ipV4Mask))
  {
      DBG_ERR("ifSetConfig : IP address 0x%x, Mask 0x%x not VALID.\n", 
		(unsigned int)pCfg->ipV4Addr, (unsigned int)pCfg->ipV4Mask); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifSetConfig : IP address 0x%x, Mask 0x%x not VALID.\n", 
		(unsigned int)pCfg->ipV4Addr, (unsigned int)pCfg->ipV4Mask); 
  }
	 
  for(pTemp = pPort->pLogicIf;pTemp;pTemp = pTemp->pNext) 
    if (pTemp->ifNum == ifNum) break; 
 
  if (!pTemp) 
    IGA_ERROR(IX_ERROR_RANGE, "ifSetConfig : ifNum %d not found.\n", (int)ifNum); 
 
  pTemp->ifNum = pCfg->ifNum; 
  pTemp->ipV4Addr = pCfg->ipV4Addr;	 
  pTemp->ipV4Mask = pCfg->ipV4Mask;	 
  pTemp->flags = pCfg->flags; 
  strncpy(pTemp->name, pCfg->name, INGRESS_LOGIC_IF_MAX_NAME_LEN - 2); 
  pTemp->name[INGRESS_LOGIC_IF_MAX_NAME_LEN-1] = '\0'; 
 

  // [SYNC] ??? does flags include enable & disable
  tListeners *pListen;
  for (pListen = pListenHead; pListen; pListen = pListen->pNext) 
    {
      if (ix_oms_is_connected(pListen->base)) 
	stub_ifaceEvent_eventAddL3Address(pListen->base, port, pCfg->ipV4Addr, pCfg->ipV4Mask);
    }
  // [SYNC]

  return 0; 
 
} 
 
ix_error	ifSetFlags(ix_base_t *basep, long port, long ifNum, unsigned long flags) 
{ 
	 
  tIfIngressPortConfig *pPort; 
  tIfIngressLogicConfig *pTemp; 
  (void) basep;	 
  DBG_MSG_IDL("ifSetFlags : Called.\n"); 

  if (!IS_VALID_PORT(port)) 
  {
      DBG_ERR("ifSetFlags : port %d is not valid.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifSetFlags : port %d is not valid.\n", (int)port); 
  }
 
  pPort = &pIng->port[port]; 

  if (!(PORT_CONFIGURED(pPort)))
  {
      DBG_ERR("ifSetFlags : port %d not configured.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifSetFlags : port %d not configured.\n", (int)port); 
  }
 
  if (ifNum < 0)
  {
      DBG_ERR("ifSetFlags : ifNum %d can't be negative.\n", (int)ifNum); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifSetFlags : ifNum %d can't be negative.\n", (int)ifNum); 
  }

  for(pTemp = pPort->pLogicIf;pTemp;pTemp = pTemp->pNext) 
    if (pTemp->ifNum == ifNum) break; 
   
  if (!pTemp) 
    IGA_ERROR(IX_ERROR_RANGE, "ifSetFlags : ifNum %d not found.\n", (int)ifNum); 
  else 
    pTemp->flags = flags; 
 
  return 0; 
 
} 
 
ix_error	ifGetFlags(ix_base_t *basep, long port, long ifNum, unsigned long *pFlags) 
{ 
 
  tIfIngressPortConfig *pPort; 
  tIfIngressLogicConfig *pTemp; 
  (void) basep;	 
  DBG_MSG_IDL("ifGetFlags : Called.\n"); 
   
  if (!IS_VALID_PORT(port)) 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifGetFlags : port %d is not valid.\n", (int)port); 
 
  pPort = &pIng->port[port]; 

  if (!(PORT_CONFIGURED(pPort)))
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifGetFlags : port %d not configured.\n", (int)port); 
   
  if (ifNum < 0)
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifGetFlags : ifNum %d can't be negative.\n", (int)ifNum); 

  for(pTemp = pPort->pLogicIf;pTemp;pTemp = pTemp->pNext) 
    if (pTemp->ifNum == ifNum) break; 
	 
  if (!pTemp) 
    IGA_ERROR(IX_ERROR_RANGE, "ifGetFlags : ifNum %d not found.\n", (int)ifNum); 
  else 
    *pFlags = pTemp->flags; 
 
  return 0; 
 
} 
 
ix_error	ifAddIf(ix_base_t *basep, long port, long ifNum, const char *pName, 
				unsigned long ipV4Addr,  
				unsigned long ipV4Mask) 
{ 
 
  tIfIngressPortConfig *pPort; 
  tIfIngressLogicConfig *pIf; 
  tIfIngressLogicConfig *pTemp; 
	 
  (void) basep;	 
  DBG_MSG_IDL("ifAddIf : Called.\n"); 
	 
  if ((!IS_VALID_PORT(port)) || (!pName)) 
  {
      DBG_ERR("ifAddIf : port %d is not valid or null name.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifAddIf : port %d is not valid or null name.\n", (int)port); 
  }
	 
  pPort = &pIng->port[port]; 
 
  if (!(PORT_CONFIGURED(pPort)))
  {
      DBG_ERR("ifAddIf : port %d not configured.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifAddIf : port %d not configured.\n", (int)port); 
  }

  if (ifNum < 0)
  {
      DBG_ERR("ifAddIf : ifNum %d can't be negative.\n", (int)ifNum); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifAddIf : ifNum %d can't be negative.\n", (int)ifNum); 
  }

  if (!isValidIpAddr((unsigned int)ipV4Addr, (unsigned int)ipV4Mask))
  {
      DBG_ERR("ifAddIf : IP address 0x%x, Mask 0x%x not VALID.\n", (unsigned int)ipV4Addr, (unsigned int)ipV4Mask); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifAddIf : IP address 0x%x, Mask 0x%x not VALID.\n", (unsigned int)ipV4Addr, (unsigned int)ipV4Mask); 
  }
 
  pIf = (tIfIngressLogicConfig *)calloc (1, sizeof(tIfIngressLogicConfig));
 
  if (pIf == NULL) 
    IGA_ERROR(IX_ERROR_OOM, "ifAddIf : Can't allocate memory for Interface.\n"); 
 
  /* check if this interface already exists or not */ 
 
  for(pTemp = pPort->pLogicIf;pTemp;pTemp = pTemp->pNext) 
    { 
      if((pTemp->ifNum == ifNum) || 
	 (pTemp->ipV4Addr == ipV4Addr)) break; 
    } 
 
  if (pTemp) 
  {
      DBG_ERR("ifAddIf : Entry already exists IPAddr = 0x%x, ifNum = %d.\n", 
	pTemp->ipV4Addr,pTemp->ifNum); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifAddIf : Entry already exists IPAddr = 0x%x, ifNum = %d.\n", 
	pTemp->ipV4Addr,pTemp->ifNum); 
  }
 
  pIf->ipV4Addr = ipV4Addr; 
  pIf->ipV4Mask = ipV4Mask; 
  pIf->ifNum 	  = ifNum; 
  strncpy(pIf->name,pName,INGRESS_LOGIC_IF_MAX_NAME_LEN - 1); 
  pIf->name[INGRESS_LOGIC_IF_MAX_NAME_LEN-1] = '\0'; 
   
  pIf->pAce = (ix_ace *)pIng; 
  pIf->pNext = pPort->pLogicIf; 
  pPort->pLogicIf = pIf; 
 

  // [SYNC] ??? does flags include enable & disable
  tListeners *pListen;
  for (pListen = pListenHead; pListen; pListen = pListen->pNext) 
    {
      if (ix_oms_is_connected(pListen->base)) 
	stub_ifaceEvent_eventAddL3Address(pListen->base, port, ipV4Addr, ipV4Mask);
    }
  // [SYNC]

  return 0; 
 
} 
 
 
ix_error	ifRemoveIf(ix_base_t *basep, long port, long ifNum, unsigned long ipV4Addr,  
				unsigned long ipV4Mask) 
{ 
 
  tIfIngressPortConfig *pPort; 
  tIfIngressLogicConfig *pPrev = NULL; 
  tIfIngressLogicConfig *pTemp; 
  (void) basep;	 
  DBG_MSG_IDL("ifRemoveIf : Called.\n"); 
 
  if (!IS_VALID_PORT(port)) 
  {
      DBG_ERR("ifRemoveIf : port %d is not valid.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifRemoveIf : port %d is not valid.\n", (int)port); 
  }
	 
  pPort = &pIng->port[port]; 
   
  if (!(PORT_CONFIGURED(pPort)))
  {
      DBG_ERR("ifRemoveIf : port %d not configured.\n", (int)port); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifRemoveIf : port %d not configured.\n", (int)port); 
  }
	 
  if (ifNum < 0)
  {
      DBG_ERR("ifRemoveIf : ifNum %d can't be negative.\n", (int)ifNum); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifRemoveIf : ifNum %d can't be negative.\n", (int)ifNum); 
  }

  /* check if this interface already exists or not */ 
  for(pTemp = pPort->pLogicIf;pTemp;pPrev = pTemp, pTemp = pTemp->pNext) 
    { 
      if((pTemp->ifNum == ifNum) && 
	 (pTemp->ipV4Addr == ipV4Addr) && 
	 (pTemp->ipV4Mask == ipV4Mask)) break; 
    } 
 
  if (!pTemp) 
  {
      DBG_ERR("ifRemoveIf : Entry doesn't exist IPAddr = 0x%x, ifNum = %d.\n", 
	(unsigned int)ipV4Addr,(int)ifNum); 
    IGA_ERROR(IX_ERROR_RANGE, 
      "ifRemoveIf : Entry doesn't exist IPAddr = 0x%x, ifNum = %d.\n", 
	(unsigned int)ipV4Addr,(int)ifNum); 
  }
 
  if (!pPrev)	/* first element */ 
    pPort->pLogicIf = pTemp->pNext; 
  else 
    pPrev->pNext = pTemp->pNext; 
 
  free (pTemp); 
 
  // [SYNC] ??? does flags include enable & disable
  tListeners *pListen;
  for (pListen = pListenHead; pListen; pListen = pListen->pNext) 
    {
      if (ix_oms_is_connected(pListen->base)) 
	stub_ifaceEvent_eventRemoveL3Address(pListen->base, port, ipV4Addr, ipV4Mask);
    }
  // [SYNC]

  return 0; 
 
} 

#define DEFAULT_PERIODIC_TIME	100	/* in milliseconds */
static ix_error  resetTimer(ixAce *pAce, ix_event *pEvent, int millSecs = DEFAULT_PERIODIC_TIME);

static ix_error resetTimer(ixAce *acep, ix_event *pEvent, int milliSecs /* = DEFAULT_PERIODIC_TIME */)
{
  ix_time period[1];
  ix_time then[1];
  ix_error err = 0;

  err = ix_time_set(period, 0, milliSecs * 1000 * 1000);
  if (err)
    IGA_ERROR_CHAIN(err, ix_time_set);

  /* Get current time */
  err = ix_time_real(then);
  if (err)
    IGA_ERROR_CHAIN(err, ix_time_real);

  err = ix_time_add(then, then, period);
  if (err)
    IGA_ERROR_CHAIN(err, ix_time_add);

  err = ix_event_schedule(acep->cap(), pEvent, then);
  if (err)
    IGA_ERROR_CHAIN(err, ix_event_schedule);

  return 0;

}

ix_error  periodicTimer(ix_event *pEvent)
{
        ix_error err;
	tRegisterEvent *pev = (tRegisterEvent *)pEvent;
	tListeners *pListen = pev->pListen;
	ix_base_t *pBaseClient = pListen->base;
	char *pAceName = pListen->pAceName;

#ifdef DEBUG

	tListeners *pTemp;
	for (pTemp = pListenHead; pTemp; pTemp = pTemp->pNext) {
	  if (pListen == pTemp)
	    break;
	}
	if (pTemp == NULL)
	  printf("WARNING!!!! periodicTimer: pListen is not in the list\n");

	printf("Ingress: Connecting to ace %s\n", pAceName);
#endif

	err = ix_oms_connect(pBaseClient, pAceName);
	if (err) 
          IGA_ERROR_CHAIN(err, ix_oms_connect);
    return err;          
}


/*
 * should assert pIng..
 */
ix_error	eventRegister(ix_base_t *basep, const char *aceName)
{
	ix_error err;
	tListeners *pListen;
	ix_base_t *pBaseClient;

	(void)basep;
#ifdef DEBUG
	printf("Ingress: eventRegister from ace %s\n", aceName);
#endif

	pListen = (tListeners *)malloc(sizeof(tListeners));
	if (NULL == pListen)
	  return ix_error_new (0,0,0, 
			       "eventListen: Unable to allocate %d bytes tListeners\n", sizeof(tListeners));

	memset(pListen, 0, sizeof(tListeners));

	pBaseClient = pListen->base;
	pListen->pAceName = strdup(aceName);


	if (NULL == pListen->pAceName) {
	  /* only the paranoids survive */
	  err = ix_error_new(0,0,0, "eventListen: unable to strdup %s\n", aceName);
	  goto EventStrdupFailed;
	}

	err = stub_ifaceEvent_init(pBaseClient, pIng->cap());
	if (err) {
	  err = ix_error_new(0,0,err, "eventListen: unable to init ifaceEvent Stub for ace %s\n", aceName);
	  goto EventStubInitFailed;
	}

	/*
	 * Initiate a timer
	 */

	err = ix_event_init(tick.base);	
	if (err) {
	  err = ix_error_new (0,0,err, "eventRegister: event initialisation failed\n");
	  goto EventConnectFailed;
	}

	err = ix_event_call(tick.base, periodicTimer);
	if (err) {
	  err = ix_error_new (0,0,err, "eventRegister: ix_event_call failed for event\n");
	  goto EventConnectFailed;
	}

	tick.pAce = pIng;
	tick.pListen = pListen;

	err = resetTimer(pIng, (ix_event *)&tick); 
	if (err) {
	  err = ix_error_new (0,0,err, "eventRegister: resetTimer failed\n");
	  goto EventConnectFailed;
	}

	/* add the listener to the head of the linked list */

	pListen->pNext = pListenHead;
	pListenHead = pListen;

	return 0;

 EventConnectFailed:
	stub_ifaceEvent_fini(pBaseClient);
 EventStrdupFailed:
	free (pListen->pAceName);
 EventStubInitFailed:
	free(pListen);

	return err;
}

ix_error	eventUnregister(ix_base_t *basep, const char *aceName)
{
	tListeners *pListen;
	tListeners *pPrev = NULL;

	(void)basep;

	for (pListen = pListenHead; pListen; pPrev = pListen, pListen = pListen->pNext)
	  if (!strcmp(pListen->pAceName, aceName)) {

	    if (pPrev)
	      pPrev->pNext = pListen->pNext;
	    else
	      pListenHead = pListen->pNext;

	    stub_ifaceEvent_fini(pListen->base);
	    free(pListen->pAceName);
	    free (pListen);

	    return 0;
	  } 

	/* ace name not found: probably previously not registered */

	return ix_error_new (0,0,0, "eventUnregister: %s not previously registered\n", aceName);
}


/*
 *	Check for IP address validity. IP addresses are in network byte order.
 */
int	isValidIpAddr(unsigned int addr, unsigned int mask)
{
	if (((unsigned int)0x0 == addr) || ((unsigned int)~0x0 == addr) || ((unsigned int)0x0 == mask))
		return 0;
	else
		return 1;
}

/*
 *	Check for MAC address validity
 */
int	isValidMacAddr(const unsigned char *mac)
{
	char mymac[] = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0};

  	if (memcmp((const char *)mac,mymac,MAX_HWARE_ADDR_LEN)) 
		return 1;
	else
		return 0;

}

#ifdef __cplusplus 
} 
#endif 
#endif	/* end INGRESS_ACE_IDL */ 
 
/***************************************************************************** 
 * Debugging Utilities 
 ****************************************************************************/ 
#if 0
static void printPortConfig(void) 
{ 
	int i; 
	tIfIngressPortConfig *pPort; 
 
	printf("---------------------- printPortConfig -----------------------\n"); 
	for(i=0;i<MAX_NUM_PORTS;i++) 
	{ 
		pPort = &pIng->port[i];	 
		if(pPort->flags & INGRESS_FLAGS_CONFIGURED) 
		{ 
			printf("portNum = %d\n",pPort->portNum); 
			printf("portType = %d\n",pPort->portType); 
			printf("flags = 0x%x\n",pPort->flags); 
			printf("mtu = %d\n",pPort->mtu); 
			printf("cost = %d\n",pPort->cost); 
			printf("UcodeType = %d.\n\n",pPort->type); 
		} 
	} 
} 
#endif
 
#if 0
static void printIfConfig(int port) 
{ 
	tIfIngressPortConfig *pPort; 
	tIfIngressLogicConfig *pTemp; 
	 
	if (!IS_VALID_PORT(port)) 
         IGA_ERROR(IX_ERROR_RANGE, 
           "printIfConfig : port %d is not valid.\n", (int)port); 
	 
	printf("---------- printIfConfig  Port = %d ---------------\n",port); 
	pPort = &pIng->port[port]; 
	for(pTemp = pPort->pLogicIf;pTemp;pTemp = pTemp->pNext) 
	{ 
		printf("Name = %s\n",pTemp->name); 
		printf("ifNum = %d\n",pTemp->ifNum); 
		printf("flags = 0x%x\n",pTemp->flags); 
		printf("ipV4Addr = 0x%x\n",pTemp->ipV4Addr); 
		printf("ipV4Mask = 0x%x\n\n",pTemp->ipV4Mask); 
	} 
 
} 
#endif
 
 
