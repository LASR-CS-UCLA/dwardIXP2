//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// IngressControlBlockCommon.h
//
// Description:
//    This file contains offsets (defines) and structures that are 
//    common across all of the ingress control blocks.  Don't change
//    the structure without also changing the defines, and vice-versa
//

#ifndef _INGRESSCONTROLBLOCKCOMMON_H_
#define _INGRESSCONTROLBLOCKCOMMON_H_

#include "ix/asl/constants.h"
#include "ix/asl/internal/internal-constants.h"
#ifndef MICROCODE
#include <stdint.h>
#include "mem_types.h"
#endif

//////////////////////////////////////////////////////////////////////////////
// Constants
#define INGRESS_CNTLBLK_HEADERPAD_DEFAULT   256
#define INGRESS_CNTLBLK_FLAGS_DEFAULT       0 
#define INGRESS_INVALID_EMPTY_STATE         0x00000000
#define INGRESS_VALID_EMPTY_STATE           0x80000000
#define INGRESS_INVALID_RFIFO               -1

// Some sizing constants
#define INGRESS_MIN_PORT                    0
#define INGRESS_MAX_PORT                    63
#define INGRESS_MIN_PAD                     0
#define INGRESS_MAX_PAD                     256
#define INGRESS_MAX_NUM_PORTS               (INGRESS_MAX_PORT - INGRESS_MIN_PORT + 1)

// Interface flags
#define INGRESS_FLAGS_PROMISC               1
#define INGRESS_FLAGS_ALLMULTI              2
#define INGRESS_FLAGS_UP                    4
#define INGRESS_FLAGS_LAST_VALID            8


// The MAC Addr filter list structure and defines
#define INGRESS_MAC_ADDR_TABLE_INDEX_BITS   10
#define INGRESS_MAC_ADDR_TABLE_NUM_ENTRIES  1024
#define INGRESS_MAC_ADDR_TABLE_INDEX_MASK   (INGRESS_MAC_ADDR_TABLE_NUM_ENTRIES-1)
#define INGRESS_MAC_ADDR_TABLE_HASH_MASK    ((INGRESS_MAC_ADDR_TABLE_NUM_ENTRIES-1)>>1)
#ifndef MICROCODE

typedef struct _mac_addr_filter_node {
    uint8_t     mac_addr[6];             // The address at this hash
    uint16_t    port : 6;                // The port number for the filter
    uint16_t    nextIndex : 10;          // The next index, for collisons
} mac_addr_filter_node_t;

#else

#define INGRESS_MAC_ADDR_TABLE_MAC_ADDR_HI          0, 0, 4
#define INGRESS_MAC_ADDR_TABLE_MAC_ADDR_LO          4, 0, 2

#endif

#ifndef MICROCODE

// The ingress rcv state
typedef struct _ingress_rcv_state {
    uint32_t    valid       : 1;  // Set if the state is valid
    uint32_t    discard     : 1;  // Set if this buffer is to be discarded
    uint32_t    sop_seq     : 4;  // SOP sequence number
    uint32_t    rxstat      : 8;  // RX flags
    uint32_t    critsect    : 1;  // A bit to implement a critical section
    uint32_t    clsResult   : 8;  // Classification results
    uint32_t    reserved    : 3;
    uint32_t    mpkt_count  : 6;  // How many pieces rcv'd so far
    uint32_t    buf_handle;       // The buffer handle
} ingress_rcv_state_t;

#else

#define INGRESS_RCV_STATE_WSIZE                 2
#define INGRESS_RCV_STATE_WSIZE_SHIFT           1
#define INGRESS_RCV_STATE_BUF_HANDLE_WOFFSET    1
#define INGRESS_RCV_STATE_VALID_BOFFSET         31
#define INGRESS_RCV_STATE_DISCARD_BOFFSET       30
#define INGRESS_RCV_STATE_SOP_SEQ_BOFFSET       26
#define INGRESS_RCV_STATE_SOP_SEQ_MASK          0xf
#define INGRESS_RCV_STATE_RXSTAT_BOFFSET        18
#define INGRESS_RCV_STATE_RXSTAT_MASK           0xff
#define INGRESS_RCV_STATE_CRITSECT_BOFFSET      17
#define INGRESS_RCV_STATE_CLSRESULT_BOFFSET     9 
#define INGRESS_RCV_STATE_CLSRESULT_MASK        0xff
#define INGRESS_RCV_STATE_MPKT_COUNT_BOFFSET    0
#define INGRESS_RCV_STATE_MPKT_COUNT_BMASK      0x3f

#endif

#endif //_INGRESSCONTROLBLOCKCOMMON_H_
