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

#ifndef _SLOWEGRESSHELPER_H_
#define _SLOWEGRESSHELPER_H_

#include "EgressHelper.h"

#define SLOW_EGRESS_CTL_BLOCK_SIZE   32 // In SRAM words

typedef enum {
    SLOW_EGRESS_MODE_8_TFIFO = 1,  // Use 8 TFIFO elements
    SLOW_EGRESS_MODE_16_TFIFO = 2  // Use 16 TFIFO elements
} SLOW_EGRESS_MODE;

//////////////////////////////////////////////////////////////////////////////
// Class: SlowEgressHelper
//
// Description:
//    This class encapsulates the format of the SlowEgress control block.
//    Changes to the static portion of the control block (as signified by 
//    the comments in each method) will only change the list of necessary
//    linker variables.  It is the responsiblity of the user of the
//    instances of this class to properly import these linker variables
//    into the microcode.
//
//    This class is not thread-safe
class SlowEgressHelper : public EgressHelper {
public:

    //////////////////////////////////////////////////////////////////////////
    // Name:  SlowEgressHelper
    //
    // Description:
    //     Creates an unintialized instance of this class.  The Init method
    //     must be called before any other operations are performed on the
    //     class.  This design choice is due to the lack of exception support
    //     in the runtime.
    SlowEgressHelper();
    
    //////////////////////////////////////////////////////////////////////////
    // Name:  Init 
    //
    // Description:
    //     Initializes the instance of this class.  This routine will 
    //     allocate resources needed by the instance.  This call will
    //     change the static portions of the control block.
    ix_error Init( uint8_t meNumber, SLOW_EGRESS_MODE mode, 
                   SRAM_ADDR cntlBlock, uint8_t startTfifo, 
                   uint8_t startPortNum );

protected:
};

#endif // _SLOWEGRESSHELPER_H_
