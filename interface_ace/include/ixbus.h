/*
**                      INTEL CORPORATION PROPRIETARY INFORMATION
**      This software is supplied under the terms of a license agreement or
**      nondisclosure agreement with Intel Corporation and may not be copied
**      or disclosed except in accordance with the terms of that agreement.
**              Copyright (C) 2000 Intel Corporation. All rights Reserved.
*/

#ifndef	INCLUDE_IXBUS_H
#define	INCLUDE_IXBUS_H

#include "asm/arch/hardware.h"


/* following IXP1200 PRM Order */
#define	FBI_CSR_BASE		MICROENGINE_FBI_BASE + 0x40000
#define THREAD_DONE_REG0        (FBI_CSR_BASE + 0x0008)
#define THREAD_DONE_REG1        (FBI_CSR_BASE + 0x000C)
#define RCV_RDY_CNT             (FBI_CSR_BASE + 0x00C0)
#define RCV_RDY_CTL             (FBI_CSR_BASE + 0x00F8)
#define FLOWCTL_MASK            (FBI_CSR_BASE + 0x0194)
#define RDYBUS_TEMPLATE_CTL     (FBI_CSR_BASE + 0x0180)
#define RDYBUS_TEMPLATE_PROG_3  (FBI_CSR_BASE + 0x018C)
#define RDYBUS_TEMPLATE_PROG_2  (FBI_CSR_BASE + 0x0188)
#define RDYBUS_TEMPLATE_PROG_1  (FBI_CSR_BASE + 0x0184)
#define RDYBUS_SYNCH_COUNT_DEFAULT       (FBI_CSR_BASE + 0x0190)
#define HASH_MULTIPLIER_64_HI   (FBI_CSR_BASE + 0x0144)
#define HASH_MULTIPLIER_64_LO   (FBI_CSR_BASE + 0x0140)
#define HASH_MULTIPLIER_48_HI   (FBI_CSR_BASE + 0x014C)
#define HASH_MULTIPLIER_48_LO   (FBI_CSR_BASE + 0x0148)
#define XMIT_RDY_CTL            (FBI_CSR_BASE + 0x00FC)

#define SDRAM_CSR               (SDRAM_CSR_BASE + 0x0000)


/* Bug #368 : Use the following values. */
#define RDYBUS_TEMPLATE_PROG_1_VALUE  0x00db00d7
#define RDYBUS_TEMPLATE_PROG_2_VALUE  0x0
#define RDYBUS_TEMPLATE_PROG_3_VALUE  0x0
#define RDYBUS_SYNCH_COUNT_VALUE      0
#define RCV_RDY_CTL_VALUE             0x4000
#define XMIT_RDY_CTL_VALUE            0
#define RDYBUS_TEMPLATE_CTL_VALUE     0x0f00
#define FLOWCTL_MASK_VALUE            0x700
#define HASH_MULTIPLIER_64_LO_VALUE   17
#define HASH_MULTIPLIER_64_HI_VALUE   0
#define HASH_MULTIPLIER_48_LO_VALUE   17
#define HASH_MULTIPLIER_48_HI_VALUE   0
#define THREAD_DONE_REG0_VALUE        0xffffffff
#define THREAD_DONE_REG1_VALUE        0xffffffff


#endif
