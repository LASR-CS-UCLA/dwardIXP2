/*
** INTEL CORPORATION PROPRIETARY INFORMATION
** This software is supplied under the terms of a license agreement or
** nondisclosure agreement with Intel Corporation and may not be copied
** or disclosed except in accordance with the terms of that agreement.
** Copyright (C) 2000 Intel Corporation. All rights Reserved.
*/

/***************************************************************************
 * octMac.c - 21440 Octal MAC Ethernet Controller Driver.
 *
 * Description :
 * -------------
 * This file implements 21440 Octal MAC driver. The driver is implemented
 * as a simple character device driver providing functionality mainly to
 * configure the device and gather statistics.
 *
 * Howto :
 * -------
 * The driver supports 8 MAC ports present in 21440. Each of these ports
 * require an Ethernet address to work properly. These addresses can be
 * passed as arguments to 'insmod' command or can be setup later using an
 * 'ioctl'. In addition, each device requires a Minor number to register 
 * with kernel. The start of successive minor numbers is passed as an 
 * argument to 'insmod'. The syntax for 'insmod' command is as follows.
 *
 * $ insmod octMacDriver minorStart=xyz [mac[0-7]="xx:yy:zz:aa:bb:cc"]
 *
 * The driver doesn't need a major number, as the devices are registered
 * under Major number '10'. (misc devices).
 *
 * After insmod, the ports can be installed under /dev tree as follows.
 *
 * $ mknod /dev/mac[0-7] c 10 [minorStart - minorStart+7]
 * 
 * Default Values
 * --------------
 * 1. Device names start with "octMac". (The ports are then registered as
 *    octMac0, octMac1 ... octMac7.
 * 2. Minor numbers start from 130.
 *
 * Note :
 * ------
 * *) Multiple applications can 'open' same port.
 * *) Driver doesn't support interrupts, although the code to autodetect
 *    IRQ and ISR exist. They are not tested.
 * *) Status flags are not updated.
 *
 *
 * Revision History :
 * ------------------
 * 16aug00	Eswar Eduri		Create original
 *
 **************************************************************************/

#ifndef	OCTMAC_DEV_NAME		
#define	OCTMAC_DEV_NAME		"octMac"
#endif

#ifndef	OCTMAC_DFLT_MINOR
#define	OCTMAC_DFLT_MINOR	130
#endif

#undef OCTAL_MAC_INT

/*
 * include files 
 */
#include	"octmac.h"

/**************************************************************************/

/* NOTE:
      
   THIS DRIVER ASSUMES THAT ALL OCTAL MAC DEVICES ARE LOCATED CONTIGUOSLY
   IN THE MEMORY MAP. SO IF YOU HAVE OCTAL MAC DEVICES THAT ARE NOT
   CONTIGUOUS, THEN YOU NEED TO MODIFY THE DRIVER
   
   ALSO IT SUPPORTS A MAX OF 16 PORTS

*/

/**************************************************************************/

/*
 * FORWARD DECLARATIONS
 */

static int	octMacOpen( struct inode *,struct file *);
static int	octMacClose(struct inode *,struct file *);
static int	octMacIoctl(struct inode *,struct file *,
				unsigned int,unsigned long);
static int	octMacConfig(int,tOctMacConfig *);
static int	octMacFillMac(tOctMacDevDesc *,char *);

#ifdef	DRV_DEBUG
static void	octMacPrintReg(int port,char *s);
#endif

#ifdef	OCTAL_MAC_INT
static void detectIrq21440(void);
static void	isr21440(int,void *,struct pt_regs *);
#endif

/**************************************************************************/

/*
 * GLOBALS HERE
 */

static struct file_operations	octMacFops =
{
	NULL,	/* lseek */
	NULL,	/* read */
	NULL,	/* write */
	NULL,	/* readdir */
	NULL,	/* select */
	octMacIoctl,
	NULL,	/* mmap */
	octMacOpen,
	NULL,	/* flush */
	octMacClose,
};

int    numMacPorts;

static tOctMacDevDesc	octMacDev[64];


/*
 * let insmod fill these values. (Check for version)
 */
char	*mac0,*mac1,*mac2,*mac3,*mac4,*mac5,*mac6,*mac7;
char	*mac8,*mac9,*mac10,*mac11,*mac12,*mac13,*mac14,*mac15;

int	minorStart=OCTMAC_DFLT_MINOR;

ixp_board_config boardConfig;

/**************************************************************************/

/*
 *	MODULE INTERFACE
 */

EXPORT_NO_SYMBOLS;

MODULE_PARM(minorStart,"i");	/* start of OCTMAC Minor numbers */
MODULE_PARM(mac0,"s");
MODULE_PARM(mac1,"s");
MODULE_PARM(mac2,"s");
MODULE_PARM(mac3,"s");
MODULE_PARM(mac4,"s");
MODULE_PARM(mac5,"s");
MODULE_PARM(mac6,"s");
MODULE_PARM(mac7,"s");
MODULE_PARM(mac8,"s");
MODULE_PARM(mac9,"s");
MODULE_PARM(mac10,"s");
MODULE_PARM(mac11,"s");
MODULE_PARM(mac12,"s");
MODULE_PARM(mac13,"s");
MODULE_PARM(mac14,"s");
MODULE_PARM(mac15,"s");

/**************************************************************************/

int init_module(void)
{
 return octMacInit();
}

int cleanup_module(void)
{
 return octMacClean();
}


/*
 * DRIVER
 */
int octMacInit(void)
{

	int	        i;
	tOctMacConfig	dfltCfg;
	char	        *eth[64];

	get_board_config(&boardConfig);
	
	if (!strcmp(boardConfig.board_name,"SPECTACLE_ISLAND")) 
	  {
	    volatile int y= *(volatile int *)(GB_RESET_TEMP_ADDR);
	    (void)y;
	  }
	
	DBG_LOG(DEFAULT_LVL,"octMacInit called ...\n");

	memset((void *)octMacDev,0,sizeof(octMacDev));

	minorStart = (minorStart <0)? (-minorStart):minorStart;

	eth[0] = mac0;
	eth[1] = mac1;
	eth[2] = mac2;
	eth[3] = mac3;
	eth[4] = mac4;
	eth[5] = mac5;
	eth[6] = mac6;
	eth[7] = mac7;
	eth[8] = mac8;
	eth[9] = mac9;
	eth[10] = mac10;
	eth[11] = mac11;
	eth[12] = mac12;
	eth[13] = mac13;
	eth[14] = mac14;
	eth[15] = mac15;

	/* figure out how many ports are there */

	for (i = 0; i < boardConfig.number_of_ix_devices; i++)
	  {
	    if (boardConfig.ix_device_types[i] == DEVICE_TYPE_FAST_ETHERNET)
	      numMacPorts += boardConfig.ix_ports_on_device[i];
	  }
	
	DBG_LOG(DEFAULT_LVL,"numMacPorts is %d\n", numMacPorts);

	for(i=0; i < numMacPorts; i++)
	{

	  tOctMacDevDesc *pDev = &octMacDev[i];

	  octMacDev[i].pRegBase = (volatile unsigned char *)((unsigned int)
				OCTMAC_REG_BASE + i * OCTMAC_REG_MAP_SIZE);

	  sprintf(pDev->name,"%s%d",OCTMAC_DEV_NAME,i);

	  if (eth[i]!=NULL)
	    {

	      if(octMacFillMac(&octMacDev[i],eth[i])!=OK)
		{
		  DBG_LOG(DBG_ERR,"octMacInit : MAC entry for port %d incorrect.\n",
			  i);
		  return ERROR;
		}
	      else
		DBG_LOG(DEFAULT_LVL,"MAC decoded %x:%x:%x:%x:%x:%x for port %d.\n",
			pDev->mac[0], pDev->mac[1],pDev->mac[2],pDev->mac[3],
			pDev->mac[4],pDev->mac[5],i);
	    }

	  pDev->sysDesc.minor = minorStart + i;
	  pDev->sysDesc.fops = &octMacFops;
	  pDev->sysDesc.name = pDev->name;

	  /* register as misc device */
	  if (misc_register(&pDev->sysDesc)!=0)
	    {
	      DBG_LOG(DBG_ERR,"misc_register failed for minor %d, %s.\n",
		      pDev->sysDesc.minor, pDev->sysDesc.name);
	      return ERROR;
	    }
		
	  DBG_LOG(DEFAULT_LVL,"Minor number %d registered.\n",pDev->sysDesc.minor);

	}

	/*
	 * 1. configure all ports with default config & start
	 */

	memset((void *)&dfltCfg,0,sizeof(dfltCfg));

	dfltCfg.duplexMode = FULL_DUPLEX;

	if (boardConfig.bus_mode == IX_BUS_MODE_32_BIT)
	  {
	    dfltCfg.busSplit = FIFO_BUS_SPLIT_ON;
	    dfltCfg.busWidth = FIFO_BUS_WIDTH_32;
	  }
	else
	  {
	    dfltCfg.busWidth = FIFO_BUS_WIDTH_64;
	    dfltCfg.busSplit = FIFO_BUS_SPLIT_OFF;
	  }

	dfltCfg.endianness = FIFO_BIG_ENDIAN;
	dfltCfg.rxHdrRdyEnable = HDR_READY_ENABLE;
	dfltCfg.txPktMode = SINGLE_PKT_MODE;
	dfltCfg.xonMode = XON_DISABLE;
	dfltCfg.flwCtrl = FLOW_CNTL_MODE_ENABLE;
	dfltCfg.txCrcAppend = TX_CRC_APPEND_ENABLE;
	dfltCfg.txPadAppend = TX_PAD_APPEND_ENABLE;
	dfltCfg.txPktTshd = PKT_TX_TSHD_124;	/* need some idea on this */
	dfltCfg.rxCrcRemove = RX_CRC_REMOVE;
	dfltCfg.rxHdrReplay = HDR_REPLAY_DISABLE;
	dfltCfg.rxHdrReplaySize = 16;
	dfltCfg.txPauseTime = 0x10f;
	dfltCfg.serMode = MII_MODE;
	dfltCfg.txTshd = FFO_TSHD_64;
	dfltCfg.rxTshd = FFO_TSHD_64;

	for(i=0;i<numMacPorts;i++)
	{
		DBG_LOG(DEFAULT_LVL,"Configuring port %d ...\n",i);
		memcpy(dfltCfg.mac,octMacDev[i].mac,MAX_HWARE_ADDR_LEN);
		octMacConfig(i,&dfltCfg);
		DBG_LOG(DEFAULT_LVL,"Starting port %d ...\n",i);
		START_TX_RX(&octMacDev[i]);
	}


#ifdef	OCTAL_MAC_INT
	detectIrq21440();
#endif

	return OK;
}


static int octMacFillMac
	(
	tOctMacDevDesc *pDev,
	char	*pMac
	)
{
	int i;
	char *tok;

	tok = strtok(pMac,":");
	if (tok == NULL)
	{
		DBG_LOG(DBG_ERR,"MAC should be in \"aa:bb:cc:dd:ee:ff\" format.\n");
		return ERROR;
	}
	pDev->mac[0] = (unsigned char)(simple_strtoul(tok,NULL,16) & 0xff);

	for(i=1;i<MAX_HWARE_ADDR_LEN;i++)
	{
		tok = strtok(NULL,":");
		if (tok == NULL)
		{
			DBG_LOG(DBG_ERR,"MAC should be in \"aa:bb:cc:dd:ee:ff\" format.
				\n");
			return ERROR;
		}
		pDev->mac[i] = (unsigned char)(simple_strtoul(tok,NULL,16) & 0xff);
	}
	return OK;
}


int octMacClean(void)
{
	int i;
	DBG_LOG(DEFAULT_LVL,"OctMacClean called...\n");

	for(i=0;i<numMacPorts;i++)
	{
		STOP_TX_RX(&octMacDev[i]);
		RESET_PORT(&octMacDev[i]);
		RESET_CONTROL(&octMacDev[i]);
		RESET_COUNTERS(&octMacDev[i]);
		misc_deregister((struct miscdevice *)(&octMacDev[i]));
	}

	return 0;
}


#ifdef	OCTAL_MAC_INT
static void detectIrq21440(void)
{
	int irq;
	unsigned long mask = probe_irq_on();

	DBG_LOG(DBG_ERR,"Probing for Interrupt ...\n");
	/* Auto-detection
	 * --------------
	 * 1. start port
	 * 2. stop port
	 * 3. get Interrupt
	 */
	SETBITS(&octMacDev[0],INT_EN,BIT6);

	START_TX_RX(&octMacDev[0]);

	STOP_TX_RX(&octMacDev[0]);

	CLEARBITS(&octMacDev[0],INT_EN,BIT6);
	irq = probe_irq_off(mask);	

	DBG_LOG(DBG_ERR,"probe_irq_off returned %d... \n",irq);

	if(irq==0)
		DBG_LOG(DBG_ERR,"macInit : NO IRQ reported.\n");
	else if(irq <0)
		DBG_LOG(DBG_ERR,"macInit : Ambiguous IRQ reported.\n");
	else
	{
		int ret;
		/* we have IRQ number now.(From VxWorks code this is 
		 * '9'.) */
		ret = request_irq(irq,isr21440,SA_INTERRUPT|SA_SHIRQ,
					"octMac",(void *)octMacDev);
		if (ret >= 0)
			DBG_LOG(DBG_ERR,"IRQ %d request successful.\n",irq);
		else if (ret <0)
			if(ret == -EBUSY)
				DBG_LOG(DBG_ERR,"IRQ is already in use.\n");
		/*free_irq(irq,(void *)octMacDev);*/
	}

}
#endif


static int	octMacOpen
	(
	struct inode	*pInode,
	struct file		*pFile
	)
{
	int	port = INODE_TO_PORT(pInode);
	DBG_LOG(DEFAULT_LVL,"octMacOpen : Port passed is %d.\n",port);
	if (!IS_PORT_OK(port))
		return ERROR;
	return 0;
}

static int	octMacClose
	(
	struct inode	*pInode,
	struct file		*pFile
	)
{
	int	port = INODE_TO_PORT(pInode);
	if (!IS_PORT_OK(port))
		return ERROR;
	DBG_LOG(DEFAULT_LVL,"octMacClose called for port %d.\n",port);
	return 0;
}


/*
 * All of the driver action is here.
 */
int	octMacIoctl
	(
	struct inode	*pInode,
	struct file 	*pFile,
	unsigned int	cmd,
	unsigned long	params
	)
{
	int	port = INODE_TO_PORT(pInode);
	tOctMacDevDesc	*pMac = &octMacDev[port];
        int 	i=0;

	if (!IS_PORT_OK(port))
		return ERROR;
	
	DBG_LOG(DEFAULT_LVL,"octMacIoctl Called for port %d.\n",port);

	switch(cmd)
	{

	case START_DEVICE	:
	{
		int	opMode = *(int *)(params);

		DBG_LOG(DEFAULT_LVL,"Ioctl : START_DEVICE for port %d.\n",port);

		if (opMode & TX_ONLY)
			START_TX(pMac);
                
		if (opMode & RX_ONLY)
			START_RX(pMac);

		/*SETBITS(pMac,INT_EN,BIT4|BIT5|BIT6);*/
	}
	return 0;

	case STOP_DEVICE	:	
		DBG_LOG(DEFAULT_LVL,"Ioctl : STOP_DEVICE for port %d.\n",port);
		/*CLEARBITS(pMac,INT_EN,BIT0|BIT2|BIT4|BIT5|BIT6);*/
		STOP_TX_RX(pMac);
		while(!IS_PORT_STOPPED(pMac));
		return 0;

	case RESTART_DEVICE	:
	{
		int opMode = *(int *)(params);

		DBG_LOG(DEFAULT_LVL,"Ioctl : RESTART_DEVICE for port %d.\n",port);

		RESET_TX_RX(pMac);

		RESET_COUNTERS(pMac);

		if (opMode & TX_ONLY)
			START_TX(pMac);

		if (opMode & RX_ONLY)
			START_RX(pMac);

		/*SETBITS(pMac,INT_EN,BIT4|BIT5|BIT6);*/
	}
	return 0;

	case RESET_DEVICE	:
		DBG_LOG(DEFAULT_LVL,"Ioctl : RESET_DEVICE for port %d.\n",port);

		RESET_PORT(pMac);

		RESET_CONTROL(pMac);

		RESET_COUNTERS(pMac);

		return 0;

	case CONFIG_DEVICE	:
	{
		tOctMacConfig *pCfg = (tOctMacConfig *)params;
		return (octMacConfig(port,pCfg));
	}

	case START_SELF_TEST:
	{
		int	mode = *(int *)params;
		DBG_LOG(DEFAULT_LVL,"Ioctl : START_SELF_TEST for port %d.\n",port);

		STOP_TX_RX(pMac);
		while (!IS_PORT_STOPPED(pMac));

		if(mode == INTERNAL_LOOPBACK)
			SETBITS(&octMacDev[port],SER_MOD,BIT5);
		else if(mode == EXTERNAL_LOOPBACK)
			SETBITS(&octMacDev[port],SER_MOD,BIT4);

		START_TX_RX(pMac);
	}	
	return 0;

	case STOP_SELF_TEST	:
		DBG_LOG(DEFAULT_LVL,"Ioctl : STOP_SELF_TEST for port %d.\n",port);
		STOP_TX_RX(pMac);
		while (!IS_PORT_STOPPED(pMac));
		CLEARBITS(&octMacDev[port],SER_MOD,BIT4|BIT5);
		return 0;	

	case GET_SNMP_STATS	:
	{
		tOctMacSnmpStats *pStats = (tOctMacSnmpStats *)params;

		DBG_LOG(DEFAULT_LVL,"Ioctl : GET_SNMP_STATS for port %d.\n",port);

		pStats-> SingleCollisionFrames 	=  TX_SCOL_CNT(pMac) ;
		pStats-> MultipleCollisionFrames =  TX_MCOL_CNT(pMac) ;
		pStats-> FramesCheckSequenceErrors =  RX_NORM_CRC_CNT(pMac);
		pStats-> AlignmentErrors =  RX_NORM_ALI_CNT(pMac);
		pStats-> OctetsTransmittedOK =  TX_OCT_OK_CNT(pMac);
		pStats-> FramesWithDeferredXmissions =  TX_DEFER_CNT(pMac);
		pStats-> LateCollisions =  TX_LCOL_CNT(pMac);
		pStats-> FramesAbortedDueToXSColls =  TX_XCOL_CNT(pMac) ;
		pStats-> OctetsReceivedOK =  RX_OCT_OK_CNT(pMac);
		pStats-> MulticastFramesXmittedOK =  TX_MLT_OK_CNT(pMac);
		pStats-> BroadcastFramesReceivedOK =  RX_BRD_OK_CNT(pMac) ;
		pStats-> MulticastFramesReceivedOK =  RX_MLT_OK_CNT(pMac) ;
		pStats-> BroadcastFramesXmittedOK =  TX_BRD_OK_CNT(pMac) ;
		pStats-> PauseFramesTransmitted =  TX_PAUSE_CNT(pMac);
		pStats-> PauseFramesReceived =  RX_PAUSE_CNT(pMac) ;

		pStats-> FrameTooLongErrors =  
			RX_LONG_OK_CNT(pMac) + RX_LONG_CRC_CNT(pMac);
		pStats-> FramesReceivedOK 		=  
			RX_UNI_OK_CNT(pMac) + RX_MLT_OK_CNT(pMac) +   RX_BRD_OK_CNT(pMac) ;
		pStats-> FramesTransmittedOK 	= 
			TX_UNI_OK_CNT(pMac) + TX_MLT_OK_CNT(pMac) + 
			TX_BRD_OK_CNT(pMac) ;
	}
	return 0;

	case GET_RMON_HOST_STATS:
	{
		tOctMacRmonHostGrp	*pStats = (tOctMacRmonHostGrp *)params;

		DBG_LOG(DEFAULT_LVL,"Ioctl : GET_RMON_HOST_STATS for port %d.\n",port);

    	pStats-> hostInOctets = TX_OCT_OK_CNT(pMac);
		pStats-> hostOutBroadcastPkts = RX_BRD_OK_CNT(pMac);
		pStats-> hostOutMulticastPkts = RX_MLT_OK_CNT(pMac);

    	pStats-> hostOutOctets = RX_OCT_OK_CNT(pMac) + RX_OCT_BAD_CNT(pMac);

	    pStats-> hostInPkts = 
			TX_UNI_OK_CNT(pMac) + TX_MLT_OK_CNT(pMac) + 
			TX_BRD_OK_CNT(pMac);

    	pStats-> hostOutPkts = 
			RX_UNI_OK_CNT(pMac) + RX_MLT_OK_CNT(pMac) + 
			RX_BRD_OK_CNT(pMac) + RX_NORM_ALI_CNT(pMac) + 
			RX_NORM_CRC_CNT(pMac) + RX_SHORT_OK_CNT(pMac)+
			RX_LONG_OK_CNT(pMac) + RX_LONG_CRC_CNT(pMac) + 
			TX_COL_CNT(pMac) + TX_LCOL_CNT(pMac);

		pStats-> hostOutErrors = 
			RX_NORM_ALI_CNT(pMac) + RX_NORM_CRC_CNT(pMac) +
 			RX_SHORT_OK_CNT(pMac) +RX_SHORT_CRC_CNT(pMac) +
            RX_LONG_OK_CNT(pMac) + RX_LONG_CRC_CNT(pMac) + 
			TX_COL_CNT(pMac) + TX_LCOL_CNT(pMac);
	}
	return 0;

	case GET_RMON_ETH_STATS	:
	{
		tOctMacRmonStatGrp *pStats = (tOctMacRmonStatGrp *)params;

		DBG_LOG(DEFAULT_LVL,"Ioctl : GET_RMON_ETH_STATS for port %d.\n",port);

		pStats-> dropEvents = RX_OVF_CNT(pMac);
		pStats-> undersizePkts = RX_SHORT_OK_CNT(pMac);
		pStats-> oversizePkts = RX_LONG_OK_CNT(pMac);
		pStats-> jabber = RX_LONG_CRC_CNT(pMac);
		pStats-> dropEvents = RX_OVF_CNT(pMac);


		pStats-> broadcastPkts = TX_BRD_OK_CNT(pMac) + RX_BRD_OK_CNT(pMac);
		pStats-> multicastPkts = TX_MLT_OK_CNT(pMac) + RX_MLT_OK_CNT(pMac);
		pStats-> pkts64Octets = TX_PKT_64_CNT(pMac) + RX_PKT_64_CNT(pMac);
		pStats-> pkts128to255Octets = TX_PKT_128_CNT(pMac) + 
			RX_PKT_128_CNT(pMac);
		pStats-> pkts256to511Octets = TX_PKT_256_CNT(pMac) + 
			RX_PKT_256_CNT(pMac);
		pStats-> pkts512to1023Octets = TX_PKT_512_CNT(pMac) + 
			RX_PKT_512_CNT(pMac);
		pStats-> pkts65to127Octets = TX_PKT_65_CNT(pMac) + RX_PKT_65_CNT(pMac);
		pStats-> pkts1024to1518Octets = 
			TX_UNI_1024_CNT(pMac) + RX_PKT_1024_CNT(pMac);
		pStats-> fragments = RX_SHORT_CRC_CNT(pMac) + TX_COL_CNT(pMac);

		pStats-> CRCAlignErrors = 
			RX_NORM_ALI_CNT(pMac) + RX_NORM_CRC_CNT(pMac) + TX_ERR_CNT(pMac);

		pStats-> octets = 
			TX_OCT_OK_CNT(pMac) + TX_OCT_BAD_CNT(pMac) + 
			RX_OCT_OK_CNT(pMac) + RX_OCT_BAD_CNT(pMac);
		pStats-> collisions = 
			RX_RUNT_CNT(pMac) + RX_SHORT_CRC_CNT(pMac) + TX_COL_CNT (pMac)+
 			TX_LCOL_CNT(pMac);
		pStats-> octets = 
			TX_OCT_OK_CNT(pMac) + TX_OCT_BAD_CNT(pMac) + RX_OCT_OK_CNT(pMac) +
			RX_OCT_BAD_CNT(pMac);

 	   	pStats-> pkts = 
			TX_UNI_OK_CNT(pMac) + TX_LCOL_CNT(pMac) + RX_UNI_OK_CNT(pMac) +
 			pStats->broadcastPkts +pStats->multicastPkts +
			pStats->CRCAlignErrors + pStats->undersizePkts +
        	pStats->fragments + pStats->oversizePkts +
 			pStats->jabber;
	}
	return 0;

	case RESET_STATS	:
	DBG_LOG(DEFAULT_LVL,"Ioctl : RESET_STATS for port %d.\n",port);
	SETBITS(&octMacDev[port],PORT_CTR,BIT0);
	return 0;

	case GET_LOCAL_FLAGS :
	*(int *)params = pMac->localFlags;
	return 0;

	case GET_DEVICE_ID	:
	*(int *)params = OCTAL_MAC_REG_READ(&octMacDev[0],DEV_ID);
	return 0;

	case GET_REVISION_ID :
	*(int *)params = OCTAL_MAC_REG_READ(&octMacDev[0],REV_ID);
	return 0;

	case OCTAL_GET_MAC_ADDR :

	for(i=0;i<MAX_HWARE_ADDR_LEN;i++)
        {
		pMac->mac[i]= (unsigned char)OCTAL_MAC_REG_READ(pMac,
			PHY_ADD+MACTOSA_ADDR_FACTOR*i);
        } 
	memcpy((char *)params,pMac->mac,MAX_HWARE_ADDR_LEN);
	return 0;

/* additional commands, for testing */
    case START_TX_ONLY :
        DBG_LOG(DBG_INFO,"Ioctl : START_TX_ONLY for port %d.\n",port);
        START_TX(pMac);
        break;
    case STOP_TX_ONLY :
        DBG_LOG(DBG_INFO,"Ioctl : STOP_TX_ONLY for port %d.\n",port);
        STOP_TX(pMac);
        break;
    case START_RX_ONLY :
        DBG_LOG(DBG_INFO,"Ioctl : START_RX_ONLY for port %d.\n",port);
        START_RX(pMac);
        break;
    case STOP_RX_ONLY :
        DBG_LOG(DBG_INFO,"Ioctl : STOP_RX_ONLY for port %d.\n",port);
        STOP_RX(pMac);
        break;

    case OCTAL_GET_PORT_CTR :
        DBG_LOG(DBG_INFO,"Ioctl : OCTAL_GET_PORT_CTR for port %d.\n",port);
	*(unsigned char *)params = (unsigned char)OCTAL_MAC_REG_READ(pMac, PORT_CTR);
        break;

    case OCTAL_GET_OCT_CSR :
    {
        tOctMacCsrGrp *pStats = (tOctMacCsrGrp *)params;
        DBG_LOG(DEFAULT_LVL,"Ioctl : OCTAL_GET_OCT_CSR for port %d.\n",port);
        pStats->chip_int=(unsigned char)OCTAL_MAC_REG_READ(pMac, CHIP_INT);
        pStats->int_stt=(unsigned char)OCTAL_MAC_REG_READ(pMac, INT_STT);
        pStats->int_en=(unsigned char)OCTAL_MAC_REG_READ(pMac, INT_EN);
        pStats->txmt_stt=(unsigned char)OCTAL_MAC_REG_READ(pMac, TXMT_STT);
        pStats->recv_stt=(unsigned char)OCTAL_MAC_REG_READ(pMac, RECV_STT);
        pStats->port_ctr=(unsigned char)OCTAL_MAC_REG_READ(pMac, PORT_CTR);
        pStats->dev_id=(unsigned char)OCTAL_MAC_REG_READ(pMac, DEV_ID);
        pStats->rev_id=(unsigned char)OCTAL_MAC_REG_READ(pMac, REV_ID);
        pStats->ser_com=(unsigned char)OCTAL_MAC_REG_READ(pMac, SER_COM);
        pStats->ffo_tshd=(unsigned char)OCTAL_MAC_REG_READ(pMac, FFO_TSHD);
        pStats->ffo_bus=(unsigned char)OCTAL_MAC_REG_READ(pMac, FFO_BUS);
        pStats->tx_param=(unsigned char)OCTAL_MAC_REG_READ(pMac, TX_PARAM);
        pStats->tx_err_mod=(unsigned char)OCTAL_MAC_REG_READ(pMac, TX_ERR_MOD);
        pStats->tx_tshd_boff=(unsigned char)OCTAL_MAC_REG_READ(pMac, TX_TSHD_BOFF);
        pStats->rx_param=(unsigned char)OCTAL_MAC_REG_READ(pMac, RX_PARAM);
        pStats->rx_filt_mod=(unsigned char)OCTAL_MAC_REG_READ(pMac, RX_FILT_MOD);
        pStats->pause_time=(unsigned short)OCTAL_MAC_REG_READ(pMac, PAUSE_TIME_LSB) +
            (((unsigned short)OCTAL_MAC_REG_READ(pMac, PAUSE_TIME_MSB)) << 8);
        pStats->pkt_max_sz=(unsigned short)OCTAL_MAC_REG_READ(pMac, PKT_MAX_SZ_LSB) +
            (((unsigned short)OCTAL_MAC_REG_READ(pMac, PKT_MAX_SZ_MSB)) << 8);
        pStats->ser_mod=(unsigned char)OCTAL_MAC_REG_READ(pMac, SER_MOD);
        pStats->lnk_stt=(unsigned char)OCTAL_MAC_REG_READ(pMac, LNK_STT);
        pStats->phy_addr=(((unsigned long long)OCTAL_MAC_REG_READ(pMac, PHY_ADD_BYTE0)) << 56) +
            (((unsigned long long)OCTAL_MAC_REG_READ(pMac, PHY_ADD_BYTE1)) << 48) +
            (((unsigned long long)OCTAL_MAC_REG_READ(pMac, PHY_ADD_BYTE2)) << 40) +
            (((unsigned long long)OCTAL_MAC_REG_READ(pMac, PHY_ADD_BYTE3)) << 32) +
            (((unsigned long long)OCTAL_MAC_REG_READ(pMac, PHY_ADD_BYTE4)) << 24) +
            (((unsigned long long)OCTAL_MAC_REG_READ(pMac, PHY_ADD_BYTE5)) << 16); 
        pStats->ipg=(unsigned short)OCTAL_MAC_REG_READ(pMac, IPG_LSB) +
            (((unsigned short)OCTAL_MAC_REG_READ(pMac,IPG_MSB)) << 8);
    }
    return 0;

	default				:
	DBG_LOG(DBG_ERR,"Ioctl : Unknown command for port %d.\n",port);
	return 0;

	}
	return 0;
}


static int	octMacConfig
	(
	int	port,
	tOctMacConfig *pCfg
	)
{
	tOctMacDevDesc *pMac = &octMacDev[port];

        unsigned char b=0;

	DBG_LOG(DEFAULT_LVL,"octMacConfig : CONFIG_DEVICE for port %d.\n",port);
	/*CLEARBITS(pMac,INT_EN,BIT0|BIT2|BIT4|BIT5|BIT6);*/
	SETBITS(pMac,INT_EN,BIT6);

	/*octMacPrintReg(port,"Before stop");*/
	/*OCTAL_MAC_REG_WRITE(pMac,PORT_CTR,0x00);*/

	STOP_TX_RX(pMac);
	while(!IS_PORT_STOPPED(pMac));

	RESET_PORT(pMac);

	RESET_CONTROL(pMac);

	RESET_COUNTERS(pMac);

	/*octMacPrintReg(port,"After stop");*/

	b = OCTAL_MAC_REG_READ(pMac,FFO_BUS);

	if (pCfg->busSplit == FIFO_BUS_SPLIT_ON)
		b |= BIT4;
	else		
		b &= ~BIT4;

	if (pCfg->busWidth == FIFO_BUS_WIDTH_64)
		b |= BIT1;
	else		
		b &= ~BIT1;

	if (pCfg->endianness == FIFO_BIG_ENDIAN)
		b |= BIT0;
	else
		b &= ~BIT0;

	if (pCfg->rxHdrRdyEnable == HDR_READY_DISABLE)
		b |= BIT2;
	else
		b &= ~BIT2;
	OCTAL_MAC_REG_WRITE(pMac,FFO_BUS,b);

	b = OCTAL_MAC_REG_READ(pMac,TX_PARAM);
	if (pCfg->txPktMode == SINGLE_PKT_MODE)
		b |= BIT4;
	else
		b &= ~BIT4;
	if (pCfg->xonMode == XON_DISABLE)
		b |= BIT3;
	else
		b &= ~BIT3;
	if (pCfg->txCrcAppend == TX_CRC_APPEND_DISABLE)
		b |= BIT1;
	else
		b &= ~BIT1;
	if (pCfg->txPadAppend == TX_PAD_APPEND_DISABLE)
		b |= BIT0;
	else
		b &= ~BIT0;
	OCTAL_MAC_REG_WRITE(pMac,TX_PARAM,b);

	if (pCfg->txPktTshd)
	{
		b = OCTAL_MAC_REG_READ(pMac,TX_TSHD_BOFF);
		b &= ~0x0f;
		b |= (pCfg->txPktTshd & 0x0f);
		OCTAL_MAC_REG_WRITE(pMac,TX_TSHD_BOFF,b);
	}

	b = OCTAL_MAC_REG_READ(pMac,RX_PARAM);
	if (pCfg->rxCrcRemove == RX_CRC_REMOVE)
		b |= BIT7;
	else
		b &= ~BIT7;
	if (pCfg->rxHdrReplay == HDR_REPLAY_ENABLE)
		b |= BIT6;
	else
		b &= ~BIT6;
	if (pCfg->rxHdrReplaySize)
		if((pCfg->rxHdrReplaySize >= 4) && (pCfg->rxHdrReplaySize <= 48))
		b = (b & ~0x3f) | (pCfg->rxHdrReplaySize);
	OCTAL_MAC_REG_WRITE(pMac,RX_PARAM,b);

	if (pCfg->txPauseTime)
	{
		OCTAL_MAC_REG_WRITE(pMac,PAUSE_TIME_LSB,pCfg->txPauseTime & 0xff);
		OCTAL_MAC_REG_WRITE(pMac,PAUSE_TIME_MSB,
				((pCfg->txPauseTime & 0xff00) >> 8));

	}

	if ((pCfg->maxRxPktSize) && (pCfg->maxRxPktSize != 1518))
	{
		OCTAL_MAC_REG_WRITE(pMac,PKT_MAX_SZ_LSB,
				(pCfg->maxRxPktSize & 0xff));
		OCTAL_MAC_REG_WRITE(pMac,PKT_MAX_SZ_MSB,
			((pCfg->maxRxPktSize & 0x7f00)>> 8));
	}

	if (pCfg->duplexMode == FULL_DUPLEX)
		SETBITS(pMac,SER_MOD,BIT3);
	else
		CLEARBITS(pMac,SER_MOD,BIT3);

	if (pCfg->serMode == SYM_MODE)
	{
		SETBITS(pMac,SER_MOD,BIT0);
		pMac->localFlags |= SER_MODE_SYM;
	}
	else
	{
		CLEARBITS(pMac,SER_MOD,BIT1);
		pMac->localFlags &= ~SER_MODE_SYM;
	}

	b = (pCfg->txTshd & 0x0f)<<4 | (pCfg->rxTshd & 0x0f);
	OCTAL_MAC_REG_WRITE(pMac,FFO_TSHD,b);

	if (pCfg->mac[0] != 0x0)
	{
		int	i;
		memcpy(pMac->mac,pCfg->mac,MAX_HWARE_ADDR_LEN);

		for(i=0;i<MAX_HWARE_ADDR_LEN;i++)
			OCTAL_MAC_REG_WRITE(pMac,
				PHY_ADD+MACTOSA_ADDR_FACTOR*i, (unsigned int)pMac->mac[i]);
	}

	/*SETBITS(pMac,INT_EN,BIT4|BIT5|BIT6);*/
	/*octMacPrintReg(port,"AFTER CONFIGURATION");*/


	return OK;
}




#ifdef	OCTAL_MAC_INT
void	isr21440
	(
	int	irq,
	void	*pDev,
	struct pt_regs *pRegs
	)
{
	static	unsigned long isrCnt=0;
	unsigned char	bits[]={0x1,0x2,0x4,0x8,0x10,0x20,0x40,0x80};
	DBG_LOG(DBG_ERR,"isr21440 : Called. Count %d.\n",++isrCnt);

	for(i=0;i<OCTAL_NUM_MAX_PORTS;i++)
	{
		unsigned char c;
		if(ISSET(&octMacDev[0],CHIP_INT,bits[i]))
		{
			c = OCTAL_MAC_REG_READ(&octMacDev[i],INT_STT);
			if (c & BIT6)	/* port stopped */
				DBG_LOG(DBG_ERR,"isr21440 : Port %d stopped.\n",i);
			if (c & BIT4)
				DBG_LOG(DBG_ERR,"isr21440 : Port %d link status changed .\n",i);
			if (c & BIT5)
				DBG_LOG(DBG_ERR,"isr21440 : Port %d counter overflow..\n",i);
		
		}

	}
}	
#endif

#ifdef	DRV_DEBUG
static void	octMacPrintReg(int port,char *s)
{
	DBG_LOG(DBG_ERR,"--- %s : Register Dump for port %d ------\n",s,port);
	DBG_LOG(DBG_ERR,"CHIP_INT = 0x%x , reset = 0x%x\n",
		OCTAL_MAC_REG_READ(&octMacDev[port],CHIP_INT),0x0);
	DBG_LOG(DBG_ERR,"INT_STT = 0x%x , reset = 0x%x\n",
		OCTAL_MAC_REG_READ(&octMacDev[port],INT_STT),0x0);
	DBG_LOG(DBG_ERR,"INT_EN = 0x%x , reset = 0x%x\n",
		OCTAL_MAC_REG_READ(&octMacDev[port],INT_EN),0x0);
	DBG_LOG(DBG_ERR,"TXMT_STT = 0x%x , reset = 0x%x\n",
		OCTAL_MAC_REG_READ(&octMacDev[port],TXMT_STT),0x0);
	DBG_LOG(DBG_ERR,"RECV_STT = 0x%x , reset = 0x%x\n",
		OCTAL_MAC_REG_READ(&octMacDev[port],RECV_STT),0x0);
	DBG_LOG(DBG_ERR,"PORT_CTR = 0x%x , reset = 0x%x\n",
		OCTAL_MAC_REG_READ(&octMacDev[port],PORT_CTR),0x0);
	DBG_LOG(DBG_ERR,"SER_COM = 0x%x , reset = 0x%x\n",
		OCTAL_MAC_REG_READ(&octMacDev[port],SER_COM),0x0);
	DBG_LOG(DBG_ERR,"FFO_TSHD = 0x%x , reset = 0x%x\n",
		OCTAL_MAC_REG_READ(&octMacDev[port],FFO_TSHD),0x77);
	DBG_LOG(DBG_ERR,"FFO_BUS = 0x%x , reset = 0x%x\n",
		OCTAL_MAC_REG_READ(&octMacDev[port],FFO_BUS),0x0);
	DBG_LOG(DBG_ERR,"TX_PARAM = 0x%x , reset = 0x%x\n",
		OCTAL_MAC_REG_READ(&octMacDev[port],TX_PARAM),0x0);
	DBG_LOG(DBG_ERR,"TX_ERR_MOD = 0x%x , reset = 0x%x\n",
		OCTAL_MAC_REG_READ(&octMacDev[port],TX_ERR_MOD),0x0);
	DBG_LOG(DBG_ERR,"TX_TSHD_BOFF = 0x%x , reset = 0x%x\n",
		OCTAL_MAC_REG_READ(&octMacDev[port],TX_TSHD_BOFF),0xa3);
	DBG_LOG(DBG_ERR,"RX_PARAM = 0x%x , reset = 0x%x\n",
		OCTAL_MAC_REG_READ(&octMacDev[port],RX_PARAM),0x10);
	DBG_LOG(DBG_ERR,"RX_FILT_MOD = 0x%x , reset = 0x%x\n",
		OCTAL_MAC_REG_READ(&octMacDev[port],RX_FILT_MOD),0x0);
	DBG_LOG(DBG_ERR,"SER_MOD = 0x%x , reset = 0x%x\n",
		OCTAL_MAC_REG_READ(&octMacDev[port],SER_MOD),0x0);
	DBG_LOG(DBG_ERR,"LNK_STT = 0x%x , reset = ? \n",
		OCTAL_MAC_REG_READ(&octMacDev[port],LNK_STT));
	DBG_LOG(DBG_ERR,"PAUSE_TIME_LSB = 0x%x , reset = 0x0 \n",
		OCTAL_MAC_REG_READ(&octMacDev[port],PAUSE_TIME_LSB));
	DBG_LOG(DBG_ERR,"PAUSE_TIME_MSB = 0x%x , reset = 0x0 \n",
		OCTAL_MAC_REG_READ(&octMacDev[port],PAUSE_TIME_MSB));
}	

#endif

