//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// SlowEgressHelper
//
// Description:
//    This file contains the definition of the SlowEgressHelper class.
//    This class helps to maintain the control block associated with the
//    SlowEgress sink building block.  
//
// Contents:
//    SlowEgressHelper      - Construct an uninitialized instance.
//    Init                  - Initializes the instance of this class.
//

#include "SlowEgressHelper.h"

#ifdef DEBUG_ME
#include <stdio.h>
#define DBG_MSG(args...) printf(##args)
#else
#define DBG_MSG(args...)
#endif

#define SLOWEGRESS_MAX_PORT 32

//////////////////////////////////////////////////////////////////////////
// Name:  SlowEgressHelper
//
// Description:
//     Creates an unintialized instance of this class.  The Init method
//     must be called before any other operations are performed on the
//     class.  This design choice is due to the lack of exception support
//     in the runtime.
SlowEgressHelper::SlowEgressHelper() {
}

//////////////////////////////////////////////////////////////////////////
// Name:  Init 
//
// Description:
//     Initializes the instance of this class.  This routine will 
//     allocate resources needed by the instance.  This call will
//     change the static portions of the control block.
ix_error SlowEgressHelper::Init( uint8_t meNumber, SLOW_EGRESS_MODE mode, 
               SRAM_ADDR cntlBlock, uint8_t startTfifo, 
               uint8_t startPortNum ) {
    DBG_MSG("SlowEgressHelper::Init(\n"
            "\tmeNumber = %d,\n"
            "\tmode = %d,\n"
            "\tcntlBlock = %d,\n"
            "\tstartTfifo = %d,\n"
            "\tstartPortNum = %d)...\n", 
            meNumber, mode, cntlBlock, startTfifo, startPortNum);

    // Initialize the base class
    ix_error e;
    if ((e = BlockHelper::Init(7))) {
        return e;
    }

    if ( meNumber > 5 ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, 0, 0,
                            "SlowEgressHelper::Init "
                            "invalid microengine number %d",
                            meNumber);
    }
    if ( mode != SLOW_EGRESS_MODE_8_TFIFO 
         && mode != SLOW_EGRESS_MODE_16_TFIFO ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, 0, 0,
                            "SlowEgressHelper::Init "
                            "invalid mode %d",
                            mode);
    }
    if ( mode == SLOW_EGRESS_MODE_8_TFIFO && 
         (startTfifo != 0 && startTfifo != 1) ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, 0, 0,
                            "SlowEgressHelper::Init "
                            "invalid starting TFIFO %d",
                            startTfifo);
    }
    if ( startPortNum > SLOWEGRESS_MAX_PORT ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, 0, 0,
                            "SlowEgressHelper::Init "
                            "invalid port number %d",
                            startPortNum);
    }

    // Initialize the linker variables
    if ((e = this->AddLinkerVar(meNumber, "ME_NUMBER", meNumber))) {
        return e; 
    }
    if ((e = this->AddLinkerVar(meNumber, "EGRESS_START_PORT", 
                                startPortNum))) {
        return e; 
    }
    if ((e = this->AddLinkerVar(meNumber, "EGRESS_CONTROL_BLOCK", cntlBlock))) {
        return e; 
    }
#if 0
    if ((e = this->AddLinkerVar(meNumber, "SLOW_EGRESS_MODE", mode))) {
        return e; 
    }
#endif

    if (mode == SLOW_EGRESS_MODE_8_TFIFO) {
        if ((e = this->AddLinkerVar(meNumber, "EGRESS_FIFO_INCREMENT", 
             2))) {
            return e; 
        }
        if ((e = this->AddLinkerVar(meNumber, "EGRESS_FIFO_DIFF", 
             16))) {
            return e; 
        }
        if ((e = this->AddLinkerVar(meNumber, "EGRESS_F2P_SHIFT", 
             1))) {
            return e; 
        }
        if ((e = this->AddLinkerVar(meNumber, "EGRESS_START_FIFO", 
             startTfifo))) {
            return e; 
        }
    }
    else {
        if ((e = this->AddLinkerVar(meNumber, "EGRESS_FIFO_INCREMENT", 
             1))) {
            return e; 
        }
        if ((e = this->AddLinkerVar(meNumber, "EGRESS_FIFO_DIFF", 
             8))) {
            return e; 
        }
        if ((e = this->AddLinkerVar(meNumber, "EGRESS_F2P_SHIFT", 
             0))) {
            return e; 
        }
        if ((e = this->AddLinkerVar(meNumber, "EGRESS_START_FIFO", 0))) {
            return e; 
        }
    }

    // Set up the bitmask of used TFIFOs for the Verify method to use
    if (mode == SLOW_EGRESS_MODE_16_TFIFO) {
        for (int i = 0; i < 16; i++) {
            m_usingTfifo[i] = true;
        }
    }
    else {
        for (int i = startTfifo; i < 16; i = i + 2) {
            m_usingTfifo[i] = true;
        }
    }
        
    return 0;
}
