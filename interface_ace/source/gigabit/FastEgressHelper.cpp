//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// FastEgressHelper
//
// Description:
//    This file contains the definition of the FastEgressHelper class.
//    This class helps to maintain the control block associated with the
//    FastEgress sink building block.  
//
// Contents:
//    FastEgressHelper      - Construct an uninitialized instance.
//    Init                  - Initializes the instance of this class.
//

#include "FastEgressHelper.h"

#ifdef DEBUG_ME
#include <stdio.h>
#define DBG_MSG(args...) printf(##args)
#else
#define DBG_MSG(args...)
#endif

#define FASTEGRESS_MAX_PORT 31

//////////////////////////////////////////////////////////////////////////
// Name:  FastEgressHelper
//
// Description:
//     Creates an unintialized instance of this class.  The Init method
//     must be called before any other operations are performed on the
//     class.  This design choice is due to the lack of exception support
//     in the runtime.
FastEgressHelper::FastEgressHelper() {
}
    
//////////////////////////////////////////////////////////////////////////
// Name:  Init 
//
// Description:
//     Initializes the instance of this class.  This routine will 
//     allocate resources needed by the instance.  This call will
//     change the static portions of the control block.
ix_error FastEgressHelper::Init( uint8_t meNumber, FAST_EGRESS_MODE mode, 
                                 uint8_t startTfifo, uint8_t portNum ) {
    DBG_MSG("FastEgressHelper::Init(\n"
            "\tmeNumber = %d,\n"
            "\tmode = %d,\n"
            "\tstartTfifo = %d,\n"
            "\tportNum = %d)...\n", meNumber, mode, startTfifo, portNum);

    // Initialize the base class
    ix_error e;
    if ((e = BlockHelper::Init(5))) {
        return e;
    }

    if ( meNumber > 5 ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, 0, 0,
                            "FastEgressHelper::Init "
                            "invalid microengine number %d",
                            meNumber);
    }
    if ( mode != FAST_EGRESS_MODE_8_TFIFO 
         && mode != FAST_EGRESS_MODE_16_TFIFO ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, 0, 0,
                            "FastEgressHelper::Init "
                            "invalid mode %d",
                            mode);
    }
    if ( mode == FAST_EGRESS_MODE_8_TFIFO && 
         (startTfifo != 0 && startTfifo != 1) ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, 0, 0,
                            "FastEgressHelper::Init "
                            "invalid starting TFIFO %d",
                            startTfifo);
    }
    if ( portNum > FASTEGRESS_MAX_PORT ) {
        return ix_error_new(IX_ERROR_LEVEL_LOCAL, 0, 0,
                            "FastEgressHelper::Init "
                            "invalid port number %d",
                            portNum);
    }

    // Initialize the linker variables
    if ((e = this->AddLinkerVar(meNumber, "ME_NUMBER", meNumber))) {
        return e; 
    }
    if ((e = this->AddLinkerVar(meNumber, "EGRESS_PORT", portNum))) {
        return e; 
    }
    if (mode == FAST_EGRESS_MODE_8_TFIFO) {
        if ((e = this->AddLinkerVar(meNumber, "EGRESS_FIFO_INCREMENT", 
             2))) {
            return e; 
        }
        if ((e = this->AddLinkerVar(meNumber, "EGRESS_FIFO_DIFF", 
             2))) {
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
             1))) {
            return e; 
        }
        if ((e = this->AddLinkerVar(meNumber, "EGRESS_START_FIFO", 0))) {
            return e; 
        }
    }

    // Set up the bitmask of used TFIFOs for the Verify method to use
    if (mode == FAST_EGRESS_MODE_16_TFIFO) {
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
