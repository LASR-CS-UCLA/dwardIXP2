/* ixf1002utl.c */
/*
** INTEL CORPORATION PROPRIETARY INFORMATION
** This software is supplied under the terms of a license agreement or
** nondisclosure agreement with Intel Corporation and may not be copied
** or disclosed except in accordance with the terms of that agreement.
** Copyright (C) 2000 Intel Corporation. All rights Reserved.
*/
#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/fs.h>

#include <asm/arch/board.h>

#include "gigadrv.h"
#include "ixf1002.h"
#include "ifixf1002.h"
#include "ixf1002utl.h"

/* By default turn multipacket mode off */

int multipacket_mode_on = 0;

ERR_CODE verify_dev_id(IXF1002_CTRL_REG * ctrl_ptr)
{
  
  /* Check if device MRID is 1. If it is then the
     gig card revision is "EC". Otherwise it is "ED" or greater.
     For higher revisions of the card turn multipacket mode on
  */

  if (((RD_REG(ctrl_ptr->id_rev[1])) & 0xf0) != 0x10)
    {

      printk("Multipacket mode is on \n");

      /* turn multipacket_mode_on */

      multipacket_mode_on = 1;
      
    }

  printk("device id is %x\n", RD_REG(ctrl_ptr->id_rev[0]));

  return SUCC;

}

ERR_CODE port_config(GIGA_DEV_PORT * port_ptr)
{

  ixp_board_config board_config;

  IXF1002_CTRL_REG * ctrl_ptr = port_ptr->ctrl_reg_ptr;

  get_board_config(&board_config);

  WR_REG(ctrl_ptr->port_ctr[0], 0x07); /* Reset the port */
  WR_REG(ctrl_ptr->port_ctr[1], 0x00);
  WR_REG(ctrl_ptr->port_ctr[0], 0x00); /* clear the reset */
  WR_REG(ctrl_ptr->port_ctr[1], 0x00);
  WR_REG(ctrl_ptr->int_en[0], 0x00);   /* disable interrupt*/
  WR_REG(ctrl_ptr->int_en[1], 0x00);

  /* Set GPCS mode */
  WR_REG(ctrl_ptr->port_mode[0], (RD_REG(ctrl_ptr->port_mode[0]) | 0x01)); 

  if (board_config.bus_mode == IX_BUS_MODE_64_BIT)
    {
      /* Bus 64 bits. Big endian*/
      WR_REG(ctrl_ptr->port_mode[1], ((RD_REG(ctrl_ptr->port_mode[1]) & 0xe6) | 0x09)); 
    }
  else
    {
      /* Bus split mode. Big endian*/
      WR_REG(ctrl_ptr->port_mode[1], ((RD_REG(ctrl_ptr->port_mode[1]) & 0xe6) | 0x11)); 
    }


  WR_REG(ctrl_ptr->ffo_tshd[0], 0x07); /* rx fifo thresold 0x07*/

  /* make this 512 bytes */

  WR_REG(ctrl_ptr->ffo_tshd[1], 0x1f); /* tx fifo thresold 0x1f */

  WR_REG(ctrl_ptr->tx_tshd[0], 0xbe); /* Transmit thresold 0xbe*/

  WR_REG(ctrl_ptr->tx_rx_param[1],(RD_REG(ctrl_ptr->tx_rx_param[1])| 0x80) ); /* Remove CRC bytes*/
  
  if (multipacket_mode_on)
    {
      /* Set Multipacket mode for cards that have revision higher than "EC" */
      WR_REG(ctrl_ptr->port_mode[1], ((RD_REG(ctrl_ptr->port_mode[1]) & 0xdf) | 0x20));
    }

  return SUCC;

}

void port_start(GIGA_DEV_PORT * port_ptr)
{

  /* start the port */
  
  IXF1002_CTRL_REG * ctrl_ptr=port_ptr->ctrl_reg_ptr;
  WR_REG(ctrl_ptr->port_ctr[0], 0x18); 

}

void port_show_addr(GIGA_DEV_PORT * port_ptr)
{ 
  IXF1002_CTRL_REG * tmp_ptr=port_ptr->ctrl_reg_ptr;
  printk("int_stt=0x%8lx int_stt=0x%8lx \n", (unsigned long )&(tmp_ptr->int_stt[0]), 
                                         (unsigned long )&(tmp_ptr->int_stt[1]));
  printk("port_ctr0=0x%8lx port_ctr1=0x%8lx \n", (unsigned long)&(tmp_ptr->port_ctr[0]), 
                                         (unsigned long)&(tmp_ptr->port_ctr[1]));
  printk("int_en0=0x%8lx int_en1=0x%8lx \n", (unsigned long)&(tmp_ptr->int_en[0]), 
                                         (unsigned long) &(tmp_ptr->int_en[1]));
  printk("port_mode0=0x%8lx port_mode1=0x%8lx \n",(unsigned long) &(tmp_ptr->port_mode[0]), 
                                         (unsigned long) &(tmp_ptr->port_mode[1]));
  printk("ffo_tshd0=0x%8lx ffo_tshd1=0x%8lx \n", (unsigned long)&(tmp_ptr->ffo_tshd[0]), 
                                        (unsigned long) &(tmp_ptr->ffo_tshd[1]));
  printk("tx_tshd0=0x%8lx tx_tshd1=0x%8lx \n", (unsigned long)&(tmp_ptr->tx_tshd[0]), 
                                         (unsigned long)&(tmp_ptr->tx_tshd[1]));
  printk("tx_rx_param0=0x%8lx tx_rx_param1=0x%8lx \n", (unsigned long)&(tmp_ptr->tx_rx_param[0]), 
                                         (unsigned long)&(tmp_ptr->tx_rx_param[1]));
}

void port_show(GIGA_DEV_PORT * port_ptr)
{ 
  IXF1002_CTRL_REG * tmp_ptr=port_ptr->ctrl_reg_ptr;
  printk("int_stt0=0x%x int_stt1=0x%x \n",RD_REG(tmp_ptr->int_stt[0]), 
                                         RD_REG(tmp_ptr->int_stt[1]));
  printk("port_ctr0=0x%x port_ctr1=0x%x \n", RD_REG(tmp_ptr->port_ctr[0]), 
                                         RD_REG(tmp_ptr->port_ctr[1]));
  printk("int_en0=0x%x int_en1=0x%x \n", RD_REG(tmp_ptr->int_en[0]), 
                                         RD_REG(tmp_ptr->int_en[1]));
  printk("port_mode0=0x%x port_mode1=0x%x \n", RD_REG(tmp_ptr->port_mode[0]), 
                                         RD_REG(tmp_ptr->port_mode[1]));
  printk("ffo_tshd0=0x%x ffo_tshd1=0x%x \n", RD_REG(tmp_ptr->ffo_tshd[0]), 
                                         RD_REG(tmp_ptr->ffo_tshd[1]));
  printk("tx_tshd0=0x%x tx_tshd1=0x%x \n", RD_REG(tmp_ptr->tx_tshd[0]), 
                                         RD_REG(tmp_ptr->tx_tshd[1]));
  printk("tx_rx_param0=0x%x tx_rx_param1=0x%x \n", RD_REG(tmp_ptr->tx_rx_param[0]), 
                                         RD_REG(tmp_ptr->tx_rx_param[1]));
}

void ixf1002_cmd_handle(GIGA_DEV_PORT * port_ptr, IOCTL_CMD cmd, void *param)
{
  IXF1002_CTRL_REG * ctrl_ptr=port_ptr->ctrl_reg_ptr; 
  IXF1002_STAT_REG * stat_ptr=port_ptr->stat_reg_ptr; 
  /*IXF1002_STAT_REG * statcl_ptr=port_ptr->statcl_reg_ptr; */
  unsigned short para;
  unsigned char * ch_ptr; 
  IXF1002_STAT  st; 
  IXF1002_STAT * st_ptr=&st; 

    switch( cmd )
     {
    	case GET_INT_STATUS:
		para = ctrl_ptr->int_stt[0] | (ctrl_ptr->int_stt[1] << 8);
		*(unsigned short*)param= para; 
  		break;
    	case GET_INT_EN:
		para = RD_REG(ctrl_ptr->int_en[0]) | (RD_REG(ctrl_ptr->int_en[1]) << 8);
		*(unsigned short*)param = para; 
		break;
    	case SET_STOP_INT_EN:
		WOR_REG(ctrl_ptr->int_en[1], (1 << STOPE));
		break;
    	case SET_OVFCE_INT_EN:
		WOR_REG(ctrl_ptr->int_en[1], (1 << OVFCE));
		break;
    	case SET_LNCHE_INT_EN:
		WOR_REG(ctrl_ptr->int_en[1], (1 << LNCHE));
		break;
    	case SET_TXOKE_INT_EN:
		WOR_REG(ctrl_ptr->int_en[1], (1 << TXOKE));
		break;
    	case SET_PKEVE_INT_EN:
		WOR_REG(ctrl_ptr->int_en[1], (1 << PKEVE));
		break;
    	case SET_RXOKE_INT_EN:
		WOR_REG(ctrl_ptr->int_en[1], (1 << RXOKE));
		break;
    	case SET_ANERE_INT_EN:
		WOR_REG(ctrl_ptr->int_en[0], (1 << ANERE));
		break;
    	case SET_PGRCE_INT_EN:
		WOR_REG(ctrl_ptr->int_en[0], (1 << PGRCE));
		break;
    	case CL_STOP_INT_EN:
		WAND_REG(ctrl_ptr->int_en[1], ~(1 << STOPE));
		break;
    	case CL_OVFCE_INT_EN:
		WAND_REG(ctrl_ptr->int_en[1], ~(1 << OVFCE));
		break;
    	case CL_LNCHE_INT_EN:
		WAND_REG(ctrl_ptr->int_en[1], ~(1 << LNCHE));
		break;
    	case CL_TXOKE_INT_EN:
		WAND_REG(ctrl_ptr->int_en[1], ~(1 << TXOKE));
		break;
    	case CL_PKEVE_INT_EN:
		WAND_REG(ctrl_ptr->int_en[1], ~(1 << PKEVE));
		break;
    	case CL_RXOKE_INT_EN:
		WAND_REG(ctrl_ptr->int_en[1], ~(1 << RXOKE));
		break;
    	case CL_ANERE_INT_EN:
		WAND_REG(ctrl_ptr->int_en[0], ~(1 << ANERE));
		break;
    	case CL_PGRCE_INT_EN:
		WAND_REG(ctrl_ptr->int_en[0], ~(1 << PGRCE));
		break;
    	case CL_INT_ALL:
		WR_REG(ctrl_ptr->int_en[0], 0);
		WR_REG(ctrl_ptr->int_en[1], 0);
		break;
    	case SET_INT_ALL:
		WR_REG(ctrl_ptr->int_en[0], INT_LOW_ALL);
		WR_REG(ctrl_ptr->int_en[1], INT_HIGH_ALL);
		break;
    	case GET_PORT_CTR:
		para = RD_REG(ctrl_ptr->port_ctr[0]) | (RD_REG(ctrl_ptr->port_ctr[1]) << 8);
		*(unsigned short*)param = para; 
		break;
    	case SET_PORT_CTR:
		para = *(unsigned short*)param;
		WR_REG(ctrl_ptr->port_ctr[0], para) ;
		WR_REG(ctrl_ptr->port_ctr[1],(para >> 8));
		break;
    	case SET_FCT:
		WOR_REG(ctrl_ptr->port_ctr[1], (1 << FCT));
		break;
    	case RESTART_XMIT:
		WOR_REG(ctrl_ptr->port_ctr[0], (1 << TXSTT));
		break;
    	case ENABLE_XMIT:
		WOR_REG(ctrl_ptr->port_ctr[0], (1 << TXEN));
		break;
    	case DISABLE_XMIT:
		WAND_REG(ctrl_ptr->port_ctr[0], ~(1 << TXEN));
		break;
	case ENABLE_RX:
		WOR_REG(ctrl_ptr->port_ctr[0], (1 << RXEN));
		break;
	case DISABLE_RX:
		WAND_REG(ctrl_ptr->port_ctr[0], ~(1 << RXEN));
		break;
    	case RESET_PORT:
		WOR_REG(ctrl_ptr->port_ctr[0], (1 << PTRST));
		break;
    	case RESET_CONTROL:
		WOR_REG(ctrl_ptr->port_ctr[0], (1 << CTRST));
		break;
    	case RESET_COUNTER:
		WOR_REG(ctrl_ptr->port_ctr[0], (1 << CNRST));
		break;
	case GET_ID_REV:
	        *(unsigned short*)param = RD_REG(ctrl_ptr->id_rev[0]) |
                                          (RD_REG(ctrl_ptr->id_rev[1]) << 8); 	
		break;
    	case GET_TX_RX_STATUS:
	        *(unsigned short*)param = RD_REG(ctrl_ptr->tx_rx_stt[0]) |
                                          (RD_REG(ctrl_ptr->tx_rx_stt[1]) << 8); 	
		break;
    	case GET_TX_OV_STATUS:
	        *(unsigned int*)param = RD_REG(ctrl_ptr->tx_ov_stt[0]) |
                                          (RD_REG(ctrl_ptr->tx_ov_stt[1]) << 8) | 	
                                          (RD_REG(ctrl_ptr->tx_ov_stt[2]) << 16) | 	
                                          (RD_REG(ctrl_ptr->tx_ov_stt[3]) << 24); 	
		break;
    	case GET_RX_OV_STATUS:
	        *(unsigned int*)param = RD_REG(ctrl_ptr->rx_ov_stt[0]) |
                                          (RD_REG(ctrl_ptr->rx_ov_stt[1]) << 8) | 	
                                          (RD_REG(ctrl_ptr->rx_ov_stt[2]) << 16) | 	
                                          (RD_REG(ctrl_ptr->rx_ov_stt[3]) << 24); 	
		break;
    	case GET_TX_RX_ERR:
	        *(unsigned short*)param = RD_REG(ctrl_ptr->tx_rx_err[0]) |
                                          (RD_REG(ctrl_ptr->tx_rx_err[1]) << 8); 	
		break;
    	case STOP_TRANSMITION_UNFS:
		WOR_REG(ctrl_ptr->tx_rx_err[0], (1 << UNFS));
		break;
    	case CONT_TRANSMISSION_UNFS:
		WAND_REG(ctrl_ptr->tx_rx_err[0], ~(1 << UNFS));
		break;
    	case GET_FFO_TSHD:
	        *(unsigned short*)param = RD_REG(ctrl_ptr->ffo_tshd[0]) |
                                          (RD_REG(ctrl_ptr->ffo_tshd[1]) << 8); 	
		break;
    	case GET_RX_FFO_TSHD:
	        *(unsigned short*)param = RD_REG(ctrl_ptr->ffo_tshd[0]) & 0x7F;
		break;
    	case GET_TX_FFO_TSHD:
	        *(unsigned short*)param = RD_REG(ctrl_ptr->ffo_tshd[1]) & 0x3F;
		break;
    	case SET_RX_FFO_TSHD:
	        WR_REG(ctrl_ptr->ffo_tshd[0], *(unsigned char *)param);
		break;
    	case SET_TX_FFO_TSHD:
			WR_REG(ctrl_ptr->ffo_tshd[1], *(unsigned char *)param);
		break;
    	case GET_PORT_MODE:
	        *(unsigned short*)param = RD_REG(ctrl_ptr->port_mode[0]) |
                                          (RD_REG(ctrl_ptr->port_mode[1]) << 8); 	
		break;
    	case GET_FIFMD:
	        *(unsigned short*)param =(RD_REG(ctrl_ptr->port_mode[1]) & FIFMD_MSK) >> 3;
		break;
   	case SET_FIFMD:
		WAND_REG(ctrl_ptr->port_mode[1], ~FIFMD_MSK); /*need test for no effect on
                    						current operation*/
                WOR_REG(ctrl_ptr->port_mode[1], ((*(unsigned short*)param & 0x07) << 3));
		break;
    	case DISABLE_HRYD:
		WAND_REG(ctrl_ptr->port_mode[1], ~HRYD_MSK);
		break;
    	case ENABLE_HRYD:
		WOR_REG(ctrl_ptr->port_mode[1], HRYD_MSK);
		break;
    	case DISABLE_PS:
		WAND_REG(ctrl_ptr->port_mode[1], ~PS_D_MSK);
		break;
    	case ENABLE_PS:
		WOR_REG(ctrl_ptr->port_mode[1], PS_D_MSK);
		break;
    	case SET_BIG_ENDIAN:
		WOR_REG(ctrl_ptr->port_mode[1], BEND_MSK);
		break;
    	case SET_LITTLE_ENDIAN:
		WAND_REG(ctrl_ptr->port_mode[1], ~BEND_MSK);
		break;
    	case ENABLE_LOCK_SIGNAL:
		WOR_REG(ctrl_ptr->port_mode[0], LCKE_MSK);
		break;
    	case DISABLE_LOCK_SIGNAL:
		WAND_REG(ctrl_ptr->port_mode[0], ~LCKE_MSK);
		break;
    	case SET_FXECD:
		WOR_REG(ctrl_ptr->port_mode[0], FXECD_MSK);
		break;
    	case RESET_FXECD:
		WAND_REG(ctrl_ptr->port_mode[0], ~FXECD_MSK);
		break;
    	case SET_ILPK:
		WOR_REG(ctrl_ptr->port_mode[0], ILPK_MSK);
		break;
    	case CLEAR_ILPK:
		WAND_REG(ctrl_ptr->port_mode[0], ~ILPK_MSK);
		break;
    	case SET_CPUBW_16:
		WOR_REG(ctrl_ptr->port_mode[0], CPUBW_MSK);
		break;
    	case SET_CPUBW_8:
		WAND_REG(ctrl_ptr->port_mode[0], ~CPUBW_MSK);
		break;
    	case SET_SDDIS:
		WOR_REG(ctrl_ptr->port_mode[0], SDDIS_MSK);
		break;
    	case CLEAR_SDDIS:
		WAND_REG(ctrl_ptr->port_mode[0], ~SDDIS_MSK);
		break;
    	case SET_GPCS:
		WOR_REG(ctrl_ptr->port_mode[0], GPCS_MSK);
		break;
    	case CLEAR_GPCS:
		WAND_REG(ctrl_ptr->port_mode[0], ~GPCS_MSK);
		break;
    	case GET_TX_RX_PARAM:
	        *(unsigned short*)param = RD_REG(ctrl_ptr->tx_rx_param[0]) |
                                          (RD_REG(ctrl_ptr->tx_rx_param[1]) << 8); 	
		break;
    	case REMOVE_CRC:
		WOR_REG(ctrl_ptr->tx_rx_param[1], CRCR_MSK);
		break;
    	case CLEAR_REMOVE_CRC:
		WAND_REG(ctrl_ptr->tx_rx_param[1], ~CRCR_MSK);
		break;
    	case GET_HEADR_SIZE:
	        *(unsigned short*)param = RD_REG(ctrl_ptr->tx_rx_param[1]) & HDRS_MSK; 	
		break;
    	case SET_HEADER_SIZE:
		WAND_REG(ctrl_ptr->tx_rx_param[1], ~HDRS_MSK);
                WOR_REG(ctrl_ptr->tx_rx_param[1], (*(unsigned short*)param & 0x3F));
		break;
    	case SET_ADFC:
		WOR_REG(ctrl_ptr->tx_rx_param[0], ADFC_MSK);
		break;
    	case CLEAR_ADFC:
		WAND_REG(ctrl_ptr->tx_rx_param[0], ~ADFC_MSK);
		break;
    	case SET_SPM:
		WOR_REG(ctrl_ptr->tx_rx_param[0], SPM_MSK);
		break;
    	case CLEAR_SPM:
		WAND_REG(ctrl_ptr->tx_rx_param[0], ~SPM_MSK);
		break;
    	case ENABLE_XON:
		WOR_REG(ctrl_ptr->tx_rx_param[0], XOND_MSK);
		break;
    	case DISABLE_XON:
		WAND_REG(ctrl_ptr->tx_rx_param[0], ~XOND_MSK);
		break;
    	case ENABLE_RFLCE:
		WOR_REG(ctrl_ptr->tx_rx_param[0], RFLCE_MSK);
		break;
    	case DISABLE_RFLCE:
		WAND_REG(ctrl_ptr->tx_rx_param[0], ~RFLCE_MSK);
                break; 
    	case ENABLE_CRCD:
		WOR_REG(ctrl_ptr->tx_rx_param[0], CRCD_MSK);
		break;
    	case DISABLE_CRCD:
		WAND_REG(ctrl_ptr->tx_rx_param[0], ~CRCD_MSK);
		break;
    	case ENABLE_PADD:
		WOR_REG(ctrl_ptr->tx_rx_param[0], PADD_MSK);
		break;
    	case DISABLE_PADD:
		WAND_REG(ctrl_ptr->tx_rx_param[0], ~PADD_MSK);
		break;
    	case GET_TX_TSHD:
	        *(unsigned char*)param = RD_REG(ctrl_ptr->tx_tshd[0]); 	
		break;
        case SET_TX_TSHD:
	        WR_REG(ctrl_ptr->tx_tshd[0], *(unsigned char*)param); 	
		break;
        case GET_PAUSE_TIME:
	        *(unsigned short*)param = RD_REG(ctrl_ptr->pause_time[0]) |
                                          (RD_REG(ctrl_ptr->pause_time[1]) << 8);
		break;
        case SET_PAUSE_TIME:
                para= *(unsigned short*)param;
		WR_REG(ctrl_ptr->pause_time[0], para );
		WR_REG(ctrl_ptr->pause_time[1], (para >> 8));
		break;
        case GET_PKT_MAX_SIZE:
	        *(unsigned short*)param = RD_REG(ctrl_ptr->pkt_max_size[0]) |
                                          (RD_REG(ctrl_ptr->pkt_max_size[1]) << 8);
		break;
        case SET_PKT_MAX_SIZE:
                para= *(unsigned short*)param;
		WR_REG(ctrl_ptr->pkt_max_size[0], para );
		WR_REG(ctrl_ptr->pkt_max_size[1], (para >> 8));
		break;
        case GET_IPG_VAL:
	        *(unsigned short*)param = RD_REG(ctrl_ptr->ipg_val[0]) & IPG_MSK;
		break;
        case SET_IPG_VAL:
                para =  *(unsigned short*)param & IPG_MSK;
                WR_REG(ctrl_ptr->ipg_val[0], para);
		break;
        case GET_MAC_ADDR:
		ch_ptr = (unsigned char *)param;
                for(para =0; para < 6 ; para++)
                  *(ch_ptr++)= RD_REG(ctrl_ptr->mac_add[para]);
		break;
        case SET_MAC_ADDR:
		ch_ptr = (unsigned char *)param;
                for(para =0; para < 6 ; para++)
                  WR_REG(ctrl_ptr->mac_add[para], *(ch_ptr++));
		break;
        case GET_VLAN_TAG:
	        *(unsigned short*)param = RD_REG(ctrl_ptr->vlan_tag[0]) |
                                          (RD_REG(ctrl_ptr->vlan_tag[1]) << 8);
		break;
        case SET_VLAN_TAG:
                para= *(unsigned short*)param;
		WR_REG(ctrl_ptr->vlan_tag[0], para );
		WR_REG(ctrl_ptr->vlan_tag[1], (para >> 8));
		break;
        case GET_TX_OV_MASK:
		*(unsigned long *)param = (RD_REG(ctrl_ptr->tx_ov_msk[0]) & TX_OV_MSK0)|
                            ((RD_REG(ctrl_ptr->tx_ov_msk[1]) & TX_OV_MSK1) << 8) |
			    ((RD_REG(ctrl_ptr->tx_ov_msk[2]) & TX_OV_MSK2) << 16); 
		break;
        case SET_TX_OV_MASK:
		ch_ptr = (unsigned char *)param;
		WR_REG(ctrl_ptr->tx_ov_msk[0], *(ch_ptr) & TX_OV_MSK0);
                WR_REG(ctrl_ptr->tx_ov_msk[1], *(ch_ptr+1) & TX_OV_MSK1);
		WR_REG(ctrl_ptr->tx_ov_msk[2], *(ch_ptr+2) & TX_OV_MSK2); 
		break;
    	case GET_RX_OV_MASK:
		*(unsigned long *)param = (RD_REG(ctrl_ptr->rx_ov_msk[0]) & RX_OV_MSK0)|
                            ((RD_REG(ctrl_ptr->rx_ov_msk[1]) & RX_OV_MSK1) << 8) |
			    ((RD_REG(ctrl_ptr->rx_ov_msk[2]) & RX_OV_MSK2) << 16); 
		break;
    	case SET_RX_OV_MASK:
		ch_ptr = (unsigned char *)param;
		WR_REG(ctrl_ptr->rx_ov_msk[0], *(ch_ptr) & RX_OV_MSK0);
                WR_REG(ctrl_ptr->rx_ov_msk[1], *(ch_ptr+1) & RX_OV_MSK1);
		WR_REG(ctrl_ptr->rx_ov_msk[2], *(ch_ptr+2) & RX_OV_MSK2); 
		break;
    	case GET_GMII_MNG_ACC:
	        *(unsigned short*)param = RD_REG(ctrl_ptr->gmii_mng_acc[0]) |
                                          (RD_REG(ctrl_ptr->gmii_mng_acc[1]) << 8);
		break;
    	case SET_GMII_MNG_ACC:
                para= *(unsigned short*)param;
		WR_REG(ctrl_ptr->gmii_mng_acc[0], para );
		WR_REG(ctrl_ptr->gmii_mng_acc[1], (para >> 8));
		break;
    	case GET_GMII_MNG_DAT: /*only for port 0*/
                if(port_ptr->port_id != 0)
		  {
                    printk(" Nng_dat for port %d \n", port_ptr->port_id);
		    break;
		  }
	        *(unsigned short*)param = RD_REG(ctrl_ptr->gmii_mng_dat[0]) |
                                          (RD_REG(ctrl_ptr->gmii_mng_dat[1]) << 8);
		break;
    	case SET_GMII_MNG_DAT: /*only for port 0*/
                if(port_ptr->port_id != 0)
		  {
                    printk(" can not set Nng_dat for port %d \n", port_ptr->port_id);
		    break;
		  }
                para= *(unsigned short*)param;
		WR_REG(ctrl_ptr->gmii_mng_dat[0], para );
		WR_REG(ctrl_ptr->gmii_mng_dat[1], (para >> 8));
		break;
    	case GET_GMII_CTL:
	        *(unsigned short*)param = (RD_REG(ctrl_ptr->gmii_ctl[0]) & GMII_CTL_RMSK0)
					 | (RD_REG(ctrl_ptr->gmii_ctl[1]) << 8);
		break;
    	case SET_GMII_CTL:
                para= *(unsigned short*)param;
		WR_REG(ctrl_ptr->gmii_ctl[0], (para & GMII_CTL_WMSK0));
		WR_REG(ctrl_ptr->gmii_ctl[1], (para >> 8) & GMII_CTL_WMSK1);
		break;
    	case GET_GMII_STATUS:
	        *(unsigned short*)param = (RD_REG(ctrl_ptr->gmii_stt[0]) & GMII_STT_MSK0)
					 | (RD_REG(ctrl_ptr->gmii_stt[1]) << 8);
		break;
    	case GET_AN_ADV:
	        *(unsigned short*)param = (RD_REG(ctrl_ptr->an_adv[0]) & AN_ADV_MSK0)
				 | ((RD_REG(ctrl_ptr->an_adv[1]) << 8) & AN_ADV_MSK1);
		break;
    	case SET_AN_ADV:
                para= *(unsigned short*)param;
		WR_REG(ctrl_ptr->an_adv[0], (para & AN_ADV_MSK0));
		WR_REG(ctrl_ptr->an_adv[1], (para >> 8) & AN_ADV_MSK1);
		break;
    	case GET_AN_PTR_ABL:
	        *(unsigned short*)param = (RD_REG(ctrl_ptr->an_prt_abl[0]) & AN_PRT_ABL_MSK0)
				 | ((RD_REG(ctrl_ptr->an_prt_abl[1]) << 8) & AN_PRT_ABL_MSK1);
		break;
    	case GET_AN_EXP:
	        *(unsigned short*)param = (RD_REG(ctrl_ptr->an_exp[0]) & AN_EXP_MSK0)
				 | ((RD_REG(ctrl_ptr->an_exp[1]) << 8) & AN_EXP_MSK1);
		break;
    	case GET_AN_NP_TR:
	        *(unsigned short*)param = (RD_REG(ctrl_ptr->an_np_tr[0]) & AN_NP_TR_MSK0)
				 | ((RD_REG(ctrl_ptr->an_np_tr[1]) << 8) & AN_NP_TR_MSK1);
		break;
    	case SET_AN_NP_TR:
                para= *(unsigned short*)param;
		WR_REG(ctrl_ptr->an_np_tr[0], (para & AN_NP_TR_MSK0));
		WR_REG(ctrl_ptr->an_np_tr[1], (para >> 8) & AN_NP_TR_MSK1);
		break;
    	case GET_AN_PRT_NP: 
	        *(unsigned short*)param = (RD_REG(ctrl_ptr->an_prt_np[0]) & AN_PRT_NP_MSK0)
				 | ((RD_REG(ctrl_ptr->an_prt_np[1]) << 8) & AN_PRT_NP_MSK1);
		break;
    	case GET_GMII_EXT_STT: 
	        *(unsigned short*)param = (RD_REG(ctrl_ptr->gmii_ext_stt[1]) & GMII_EXT_STT_MSK1);
		break;
    	case GET_GPCS_STT:
	        *(unsigned short*)param = (RD_REG(ctrl_ptr->gpcs_stt[0]) & GPCS_STT_MSK0);
		break;
    	case GET_GIGA_STAT:
                get_giga_stat((IXF1002_STAT *)param, stat_ptr);
		break;
    	case GET_SNMP_STAT:
		get_giga_stat(st_ptr, stat_ptr);
		get_snmp_stat((SNMP_STAT *)param, st_ptr);
		break;
    	case GET_RMON_STAT:
		get_giga_stat(st_ptr, stat_ptr);
		get_rmon_stat((RMON_STAT *)param, st_ptr);
		break;
    	case GET_HOST_RMON_STAT:
		get_giga_stat(st_ptr, stat_ptr);
		get_host_rmon_stat((RMON_HST_STAT *)param, st_ptr);
		break;
    	case GET_GIGA_CSR:
                get_giga_csr((IXF1002_CSR *)param, ctrl_ptr);
		break;
    	case RECONFIG_PORT:
                port_config(port_ptr);
		break;
	default:
		break;
	    printk("An invalid command \n");
		break;
     }

} 

void get_giga_stat( IXF1002_STAT * st_ptr, IXF1002_STAT_REG * stat_ptr) 
{
    st_ptr->tx_uni_ok = (unsigned long) get_stat_value(stat_ptr->tx_uni_ok_cnt,4);
    st_ptr->tx_mlt_ok = (unsigned long) get_stat_value(stat_ptr->tx_mlt_ok_cnt,4);
    st_ptr->tx_brd_ok = (unsigned long) get_stat_value(stat_ptr->tx_brd_ok_cnt,4);
    st_ptr->tx_pkt_64 = (unsigned long) get_stat_value(stat_ptr->tx_pkt_64_cnt,4);
    st_ptr->tx_pkt_65 = (unsigned long) get_stat_value(stat_ptr->tx_pkt_65_cnt,4);
    st_ptr->tx_pkt_128 = (unsigned long) get_stat_value(stat_ptr->tx_pkt_128_cnt,4);
    st_ptr->tx_pkt_256 = (unsigned long) get_stat_value(stat_ptr->tx_pkt_256_cnt,4);
    st_ptr->tx_pkt_512 = (unsigned long) get_stat_value(stat_ptr->tx_pkt_512_cnt,4);
    st_ptr->tx_pkt_1024 = (unsigned long) get_stat_value(stat_ptr->tx_pkt_1024_cnt,4);
    st_ptr->tx_pkt_1519 = (unsigned long) get_stat_value(stat_ptr->tx_pkt_1519_cnt,4);
    st_ptr->tx_pause = (unsigned long) get_stat_value(stat_ptr->tx_pause_cnt,4);
    st_ptr->tx_err = (unsigned long) get_stat_value(stat_ptr->tx_err_cnt,4);
    st_ptr->tx_oct_ok =  get_stat_value(stat_ptr->tx_oct_ok_cnt,6);
    st_ptr->tx_oct_bad =  get_stat_value(stat_ptr->tx_oct_bad_cnt,6);
    st_ptr->rx_oct_ok =	  get_stat_value(stat_ptr->rx_oct_ok_cnt,6);
    st_ptr->rx_oct_bad =  get_stat_value(stat_ptr->rx_oct_bad_cnt,6);
    st_ptr->rx_ovf = (unsigned long) get_stat_value(stat_ptr->rx_ovf_cnt,4);
    st_ptr->rx_short_ok = (unsigned long) get_stat_value(stat_ptr->rx_short_ok_cnt,4);
    st_ptr->rx_short_crc = (unsigned long) get_stat_value(stat_ptr->rx_short_crc_cnt,4);
    st_ptr->rx_uni_ok = (unsigned long) get_stat_value(stat_ptr->rx_uni_ok_cnt,4);
    st_ptr->rx_mlt_ok = (unsigned long) get_stat_value(stat_ptr->rx_mlt_ok_cnt,4);
    st_ptr->rx_brd_ok = (unsigned long) get_stat_value(stat_ptr->rx_brd_ok_cnt,4);
    st_ptr->rx_norm_crc = (unsigned long) get_stat_value(stat_ptr->rx_norm_crc_cnt,4);
    st_ptr->rx_long_ok = (unsigned long) get_stat_value(stat_ptr->rx_long_ok_cnt,4);
    st_ptr->rx_long_crc = (unsigned long) get_stat_value(stat_ptr->rx_long_crc_cnt,4);
    st_ptr->rx_pkt_64 = (unsigned long) get_stat_value(stat_ptr->rx_pkt_64_cnt,4);
    st_ptr->rx_pkt_65 = (unsigned long) get_stat_value(stat_ptr->rx_pkt_65_cnt,4);
    st_ptr->rx_pkt_128 = (unsigned long) get_stat_value(stat_ptr->rx_pkt_128_cnt, 4);
    st_ptr->rx_pkt_256 = (unsigned long) get_stat_value(stat_ptr->rx_pkt_256_cnt, 4);
    st_ptr->rx_pkt_512 = (unsigned long) get_stat_value(stat_ptr->rx_pkt_512_cnt, 4);
    st_ptr->rx_pkt_1024 = (unsigned long)get_stat_value(stat_ptr->rx_pkt_1024_cnt, 4);
    st_ptr->rx_pkt_1519 = (unsigned long) get_stat_value(stat_ptr->rx_pkt_1519_cnt, 4);
    st_ptr->rx_pause =	(unsigned long) get_stat_value(stat_ptr->rx_pause_cnt, 4);
    st_ptr->rx_fals_crs = (unsigned long) get_stat_value(stat_ptr->rx_fals_crs_cnt, 4);
    st_ptr->rx_gpcs_err = (unsigned long) get_stat_value(stat_ptr->rx_gpcs_err_cnt,4);
}

void get_snmp_stat(SNMP_STAT * snmp_ptr, IXF1002_STAT * st_ptr)
{
    snmp_ptr->ft_ok = st_ptr->tx_uni_ok + st_ptr->tx_mlt_ok + st_ptr->tx_brd_ok;
    snmp_ptr->fr_ok = st_ptr->rx_uni_ok + st_ptr->rx_mlt_ok + st_ptr->rx_brd_ok;
    snmp_ptr->fcs_err = st_ptr->rx_norm_crc;
    snmp_ptr->oct_tx_ok= st_ptr->tx_oct_ok;
    snmp_ptr->oct_rx_ok = st_ptr->rx_oct_ok;
    snmp_ptr->ftl_err = st_ptr->rx_long_ok + st_ptr->rx_long_crc;
    snmp_ptr->mlt_ftx_ok = st_ptr->tx_mlt_ok;
    snmp_ptr->brd_frx_ok = st_ptr->rx_brd_ok;
    snmp_ptr->mlt_frx_ok = st_ptr->rx_mlt_ok;
    snmp_ptr->brd_ftx_ok = st_ptr->tx_brd_ok;
    snmp_ptr->pause_ftx = st_ptr->tx_pause;
    snmp_ptr->pause_frx = st_ptr->rx_pause;
}
 
void get_rmon_stat(RMON_STAT * r_ptr, IXF1002_STAT * st_ptr)
{
    r_ptr->eth_st_drp_evt = st_ptr->rx_ovf;
    r_ptr->eth_st_oct = st_ptr->tx_oct_ok + st_ptr->tx_oct_bad + st_ptr->rx_oct_ok
                        + st_ptr->rx_oct_bad;
    r_ptr->eth_st_brd_pkt = st_ptr->tx_brd_ok + st_ptr->rx_brd_ok;
    r_ptr->eth_st_mlt_pkt = st_ptr->tx_mlt_ok + st_ptr->rx_mlt_ok;
    r_ptr->eth_st_crc_alg_err = st_ptr->rx_norm_crc + st_ptr->tx_err;
    r_ptr->eth_st_unds_pkt = st_ptr->rx_short_ok;
    r_ptr->eth_st_ovs_pkt = st_ptr->rx_long_ok;
    r_ptr->eth_st_frm = st_ptr->rx_short_crc;
    r_ptr->eth_st_jbr = st_ptr->rx_long_crc;
    r_ptr->eth_st_64_oct = st_ptr->tx_pkt_64 + st_ptr->rx_pkt_64;
    r_ptr->eth_st_65_127_oct = st_ptr->tx_pkt_65 + st_ptr->rx_pkt_65;;
    r_ptr->eth_st_128_255_oct = st_ptr->tx_pkt_128 + st_ptr->rx_pkt_128;
    r_ptr->eth_st_256_511_oct = st_ptr->tx_pkt_256 + st_ptr->rx_pkt_256;
    r_ptr->eth_st_512_1023_oct = st_ptr->tx_pkt_512 + st_ptr->rx_pkt_512;
    r_ptr->eth_st_1024_1518_oct = st_ptr->tx_pkt_1024 + st_ptr->rx_pkt_1024;
    r_ptr->eth_st_pkt = st_ptr->tx_uni_ok + st_ptr->rx_uni_ok + r_ptr->eth_st_brd_pkt +
    			r_ptr->eth_st_mlt_pkt + r_ptr->eth_st_crc_alg_err +
    			r_ptr->eth_st_unds_pkt +  r_ptr->eth_st_ovs_pkt +
    			r_ptr->eth_st_frm + r_ptr->eth_st_jbr;
}

void get_host_rmon_stat(RMON_HST_STAT * h_ptr, IXF1002_STAT * st_ptr)
{
    h_ptr->hst_in_pkt = st_ptr->tx_uni_ok + st_ptr->tx_mlt_ok + st_ptr->tx_brd_ok;
    h_ptr->hst_out_pkt = st_ptr->rx_uni_ok + st_ptr->rx_mlt_ok + st_ptr->rx_brd_ok +
 			 st_ptr->rx_norm_crc + st_ptr->rx_short_ok + st_ptr->rx_short_crc
			 + st_ptr->rx_long_ok + st_ptr->rx_long_crc;
    h_ptr->hst_in_oct = st_ptr->tx_oct_ok;
    h_ptr->hst_out_oct = st_ptr->rx_oct_ok + st_ptr->rx_oct_bad;
    h_ptr->hst_out_err = st_ptr->rx_norm_crc + st_ptr->rx_short_ok + st_ptr->rx_short_crc
 			 +st_ptr->rx_long_ok + st_ptr->rx_long_crc;
    h_ptr->hst_out_brd_pkt = st_ptr->rx_brd_ok;
    h_ptr->hst_out_mlt_pkt = st_ptr->rx_mlt_ok;
} 

unsigned long long int get_stat_value(unsigned int src[], unsigned short length)
{ 
    unsigned long long int val=0;
    unsigned char i;
    for(i=0; i < length; i++)
    {
//       printk(KERN_INFO "GSV: i=%d, src[i]=%8.8X, RED_REG=%8.8X\n", i, 
//          src[i], RD_REG(src[i]));
       val |= (RD_REG(src[i]) << (i*8));
    }
    return(val);
}


void get_giga_csr(IXF1002_CSR * csr_ptr, IXF1002_CTRL_REG * ctrl_ptr) 
{
    csr_ptr->int_stt = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->int_stt,2);
    csr_ptr->int_en = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->int_en,2);
    csr_ptr->port_ctr = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->port_ctr,2);
    csr_ptr->id_rev = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->id_rev,2);
    csr_ptr->tx_rx_stt = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->tx_rx_stt,2);
    csr_ptr->tx_ov_stt = (unsigned int)get_csr_value((unsigned int *)ctrl_ptr->tx_ov_stt,4);
    csr_ptr->rx_ov_stt = (unsigned int)get_csr_value((unsigned int *)ctrl_ptr->rx_ov_stt,4);
    csr_ptr->tx_rx_err = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->tx_rx_err,2);
    csr_ptr->ffo_tshd = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->ffo_tshd,2);
    csr_ptr->port_mode = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->port_mode,2);
    csr_ptr->tx_rx_param = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->tx_rx_param,2);
    csr_ptr->tx_tshd = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->tx_tshd,2);
    csr_ptr->pause_time = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->pause_time,2);
    csr_ptr->pkt_max_size = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->pkt_max_size,2);
    csr_ptr->ipg_val = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->ipg_val,2);
    csr_ptr->mac_add = (unsigned long)get_csr_value((unsigned int *)ctrl_ptr->mac_add,6);
    csr_ptr->vlan_tag = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->vlan_tag,2);
    csr_ptr->tx_ov_msk = (unsigned int)get_csr_value((unsigned int *)ctrl_ptr->tx_ov_msk,4);
    csr_ptr->rx_ov_msk = (unsigned int)get_csr_value((unsigned int *)ctrl_ptr->rx_ov_msk,4);
    csr_ptr->gmii_mng_acc = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->gmii_mng_acc,2);
    csr_ptr->gmii_mng_dat = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->gmii_mng_dat,2);
    csr_ptr->gmii_ctl = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->gmii_ctl,2);
    csr_ptr->gmii_stt = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->gmii_stt,2);
    csr_ptr->an_adv = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->an_adv,2);
    csr_ptr->an_prt_abl = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->an_prt_abl,2);
    csr_ptr->an_exp = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->an_exp,2);
    csr_ptr->an_np_tr = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->an_np_tr,2);
    csr_ptr->an_prt_np = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->an_prt_np,2);
    csr_ptr->gmii_ext_stt = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->gmii_ext_stt,2);
    csr_ptr->gpcs_stt = (unsigned short)get_csr_value((unsigned int *)ctrl_ptr->gpcs_stt,2);
}

unsigned long long int get_csr_value(unsigned int src[], unsigned short length)
{ 
    unsigned long long int val=0;
    unsigned char i;
    for(i=0; i < length; i++)
    {
//       printk(KERN_INFO "GCV: i=%d, src[i]=%8.8X, RED_REG=%8.8X\n", i, 
//          src[i], RD_REG(src[i]));
       val |= (RD_REG(src[i]) << (i*8));
    }
    return(val);
}

