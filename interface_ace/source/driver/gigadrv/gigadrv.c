/* gigadrv.c */
/*
** INTEL CORPORATION PROPRIETARY INFORMATION
** This software is supplied under the terms of a license agreement or
** nondisclosure agreement with Intel Corporation and may not be copied
** or disclosed except in accordance with the terms of that agreement.
** Copyright (C) 2000 Intel Corporation. All rights Reserved.
*/
#ifndef __KERNEL__
#define __KERNEL__
#endif
#ifndef MODULE
#define MODULE
#endif

#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/fs.h>
#include "gigadrv.h"
#include "ixf1002.h"
#include "ixf1002utl.h"

static struct file_operations fops_x = {
	open:		giga_open,
	release:	giga_close,
	read:		giga_read,
	write:		giga_write,
	ioctl:		giga_ioctl
	};

static GIGA_DEV_PORT	giga_port[IXF1002_DEV_PORT_MAX];

static IXF1002_BASE giga_reg_base[IXF1002_DEV_PORT_MAX] =
   {{IXF1002_CTRL_REG_PORT0, IXF1002_STATCL_REG_PORT0, IXF1002_STAT_REG_PORT0}, 	
    {IXF1002_CTRL_REG_PORT1, IXF1002_STATCL_REG_PORT1, IXF1002_STAT_REG_PORT1}
  }; 	

int init_module (void)
{
 int i;
 printk (" Start module gigadrv\n");

 /* pick 253 - This needs to be changed to misc device 
    Note that 254 is used by asl 
 */
 register_chrdev(253, "giganet", &fops_x);

 for( i=0; i< IXF1002_DEV_PORT_MAX; i++)
   {
     port_create(i);
     port_config(&giga_port[i]);
     port_start(&giga_port[i]);
/*---port_show_addr(&giga_port[i]);
     port_show(&giga_port[i]);
     port_start(&giga_port[i]);*/
   }
 return 0 ;
}

void cleanup_module(void)
{
 printk("Clean up module gigadrv \n");
 unregister_chrdev(253, "giganet");
}

int giga_open(struct inode *my_inode, struct file *my_file)
{
 
    unsigned int port_idx;
    MOD_INC_USE_COUNT;
    /*
     printk("Open device major=%d minor=%d i_rdev=0x%x\n", MAJOR(my_inode->i_rdev), MINOR(my_inode->i_rdev),my_inode->i_rdev);
    */
    port_idx = MINOR(my_inode->i_rdev);
    if(port_idx < IXF1002_DEV_PORT_MAX)
      {
        if((giga_port[port_idx].port_state == IDLE) || (giga_port[port_idx].port_state == CLOSED))
         {
           giga_port[port_idx].port_id = port_idx;
           giga_port[port_idx].port_state = OPENNED;
         }
	else
	   ;
          /*printk("The port %d is already open\n", port_idx);*/
      }
    else 
	printk("The port %d is not supported\n", port_idx);	
 return(0);
}

int giga_close(struct inode *my_inode, struct file * my_file)
{
    unsigned port_idx;
    MOD_DEC_USE_COUNT;
    
    /*
     printk("Module is in use = %d \n",MOD_IN_USE);
     printk("Module close count = %d \n", ++close_count);
     printk("Close device major=%d minor=%d \n", MAJOR(my_inode->i_rdev), MINOR(my_inode->i_rdev));
    */
    port_idx = MINOR(my_inode->i_rdev);
    if(port_idx < IXF1002_DEV_PORT_MAX)
      {
        if(giga_port[port_idx].port_state == OPENNED)
         {
           giga_port[port_idx].port_id = port_idx;
           giga_port[port_idx].port_state = CLOSED;
         }
	else
           ;
          /*printk("The port %d is already closed\n", port_idx);*/
      }
    else 
	printk("The port %d is not supported\n", port_idx);	
 return(0);
}

ssize_t giga_read(struct file *my_file, char * my_buffer, size_t my_sze, loff_t * my_loff)
{
 return(0);
}

ssize_t giga_write(struct file *my_file, const char * my_buffer, size_t my_size, loff_t *my_loff)
{
 return(0);
}

int giga_ioctl(struct inode* my_inode, struct file * para_ptr, unsigned int my_para, unsigned long my_long)
{
    unsigned port_idx;
    port_idx = MINOR(my_inode->i_rdev);
    if(port_idx < IXF1002_DEV_PORT_MAX)
      {
        if(giga_port[port_idx].port_state != OPENNED)
           printk("The device %d not open\n", port_idx);
        else
    	   ixf1002_cmd_handle( &giga_port[port_idx], my_para, (void *)my_long);
      }  
    else
	printk("Wrong device minor number\n");
    return(0);
}

ERR_CODE port_create(unsigned int port_idx)
{   
    giga_port[port_idx].port_id = port_idx;/*Initialy, port id is equal to port index*/
    giga_port[port_idx].port_state = IDLE;
    giga_port[port_idx].ctrl_reg_ptr = (IXF1002_CTRL_REG *) (giga_reg_base[port_idx].ctrl_reg_base);
    if((port_idx==0) && (verify_dev_id(giga_port[port_idx].ctrl_reg_ptr) != SUCC))
        {
          printk("Wrong device id \n");
          return FAIL;
	} 
    giga_port[port_idx].statcl_reg_ptr = (IXF1002_STAT_REG *) giga_reg_base[port_idx].statcl_reg_base;
    giga_port[port_idx].stat_reg_ptr = (IXF1002_STAT_REG *) giga_reg_base[port_idx].stat_reg_base;
    return SUCC;
}
