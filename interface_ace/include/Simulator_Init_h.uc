//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// Simulator_Init_h - Contains macros that are used when debugging in the
//                    simulator
//
// Description:
//    This file contains helper macros that are relevant to running on the
//    simulator 

#ifdef SIMULATION

#include "stdmac.uc"
#include "Buf_h.uc"

//////////////////////////////////////////////////////////////////////////////
// SimulatorIngress_Init
//
// Description:
//    Builds the freelist 
#macro SimulatorIngress_Init()
#ifdef BUILDFREELIST
#define IX_SRAM_CONTROL_LIMIT 0xc0000

    ; Build the freelist if we are in the simulator
    br=ctx[1, done_freelist#]
    br=ctx[2, done_freelist#]
    br=ctx[3, done_freelist#]

    .local  buf_addr ii count $xfer
        ; Write the receive ready control to indicated we are using
        ; a fast port
        immed32[$xfer, 0x4000]
        csr[write, $xfer, rcv_rdy_ctl], ctx_swap

        immed32[buf_addr, IX_SRAM_STACK_SENTINAL]
        alu[buf_addr, --, B, buf_addr, >>2]
        sram[push, --, buf_addr, 0, IX_STACK_BUFFERS]
        sram[push, --, buf_addr, 0, IX_STACK_BUFFERS]
        immed32[buf_addr, IX_SRAM_CONTROL_LIMIT>>2]          ; base address for memory region
        immed[ii, 0]
        immed[count, 50]                    ; num entries

    freelist_loop#:

        sram[push, --, buf_addr, ii, IX_STACK_BUFFERS]     ; push to freelist
        alu[ii, ii, +, 1, <<5]              ; add stride
        alu[count, count, -, 1]
        br>0[freelist_loop#]

    .endlocal
    nop
    nop
    nop
    freelist_built#:
    .local tid
        immed32(tid, 0)
        .repeat
            _Signal(tid)
            alu[tid, tid, +, 1]
        .until (tid > 15)
    .endlocal
    nop
    done_freelist#:
#endif BUILDFREELIST
    ctx_arb[inter_thread]
#endm


#endif SIMULATION
