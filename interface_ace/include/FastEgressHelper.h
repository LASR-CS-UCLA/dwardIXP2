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

#ifndef _FASTEGRESSHELPER_H_
#define _FASTEGRESSHELPER_H_

#include "EgressHelper.h"

typedef enum {
    FAST_EGRESS_MODE_8_TFIFO = 1,  // Use 8 TFIFO elements
    FAST_EGRESS_MODE_16_TFIFO = 2  // Use 16 TFIFO elements
} FAST_EGRESS_MODE;

//////////////////////////////////////////////////////////////////////////////
// Class: FastEgressHelper
//
// Description:
//    This class encapsulates the format of the FastEgress control block.
//    Changes to the static portion of the control block (as signified by 
//    the comments in each method) will only change the list of necessary
//    linker variables.  It is the responsiblity of the user of the
//    instances of this class to properly import these linker variables
//    into the microcode.
//
//    This class is not thread-safe
class FastEgressHelper : public EgressHelper {
public:

    //////////////////////////////////////////////////////////////////////////
    // Name:  FastEgressHelper
    //
    // Description:
    //     Creates an unintialized instance of this class.  The Init method
    //     must be called before any other operations are performed on the
    //     class.  This design choice is due to the lack of exception support
    //     in the runtime.
    FastEgressHelper();
    
    //////////////////////////////////////////////////////////////////////////
    // Name:  Init 
    //
    // Description:
    //     Initializes the instance of this class.  This routine will 
    //     allocate resources needed by the instance.  This call will
    //     change the static portions of the control block.
    ix_error Init( uint8_t meNumber, FAST_EGRESS_MODE mode, 
                   uint8_t startTfifo, uint8_t portNum );
protected:
};

#endif // _FASTEGRESSHELPER_H_
