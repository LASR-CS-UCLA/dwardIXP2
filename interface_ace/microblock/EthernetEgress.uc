//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// EthernetEgress.uc - The microblock for transmitting packets on Ethernet ports.
// 
//
// Description:
//    This file is the top-level file for the transmit microblocks.  It provides
//    a wrapper around SlowEgress and FastEgress microblocks.  Defining 
//    compile time flags FAST_PORT or SLOW_PORT cause appropriate microblocks
//    to be included.  This file should be included in the egress side
//    dispatch loop.

#include "Egress_h.uc"

// The following microcode file defines the scheduling algorithm used to 
// schedule packets from incoming queues.  It implements round-robin scheduling
// among the ports served by this egress dispatch loop.  It also performs the dequeueing 
// itself. 
#ifdef FASTPORT
#include "FifoSource_h.uc"
#include "FastEgress_h.uc"
#endif

#ifdef SLOWPORT
#include "RoundRobinSource_h.uc"
#include "SlowEgress_h.uc"
#endif
