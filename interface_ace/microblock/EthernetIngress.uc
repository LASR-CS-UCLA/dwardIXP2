//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// EthernetIngress
//
// Description:
//    This file contains the EthernetIngress microblock macros.  These
//    macros are a wrap around SlowIngress and FastIngress macros.
//    The assembler flags SLOW_PORT and FAST_PORT control what macro is
//    called.
//
//    This should be included in any of the Ingress side dispatch loops.
//
// Contents:
//    EthernetIngress_Init()  - A wrapper around SlowIngres_Init or FastIngress_init
//    EthernetIngress()       - A wrapper around FastIngress or SlowIngress
//
// Assumptions:

#ifdef SLOWPORT
#include "SlowIngress_h.uc"

//////////////////////////////////////////////////////////////////////////////
// Define the mapping from the generic names to the SlowIngress code

#macro EthernetIngress_Init()
    SlowIngress_Init()
#endm

#macro EthernetIngress()
    SlowIngress()
	immed[dl_next_block, 1]
#endm
#endif  // SLOW_PORT


#ifdef FASTPORT
#include "FastIngress_h.uc"

//////////////////////////////////////////////////////////////////////////////
// Define the mapping from the generic names to the FastIngress code

#macro EthernetIngress_Init()
    FastIngress_Init()
#endm

#macro EthernetIngress()
    FastIngress()
	immed[dl_next_block, 1]
#endm
#endif  // FAST_PORT
