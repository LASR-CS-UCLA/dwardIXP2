//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// EgressHelper
//
// Description:
//    This file contains the definition of the EgressHelper class.  This class
//    has one static method, Verify, that verifies that the configuration of
//    all of the EgressHelpers in the system are configured such that the
//    system will transmit packets.  This class is the base class for the
//    FastEgressHelper and SlowEgressHelper classes.
//
// Contents:
//    EgressHelper          - Construct an uninitialized instance.
//    Verify                - Verifies the current configuration with respect
//                            to all of the other EgressHelpers in the same
//                            address space
//

#ifndef _EGRESSHELPER_H_
#define _EGRESSHELPER_H_

#include "BlockHelper.h"

//////////////////////////////////////////////////////////////////////////////
// Class: EgressHelperManager
//
// Description:
//    This class manages multiple instances of the EgressHelper class.  It 
//    helps these instances implement the Verify static method.
class EgressHelperManager {
public:

    //////////////////////////////////////////////////////////////////////////
    // Name:  EgressHelperManager
    //
    // Description:
    //     Creates an instance of this class.  
    EgressHelperManager();

    //////////////////////////////////////////////////////////////////////////
    // Name:  AddEgressHelper
    //
    // Description:
    //     Adds an EgressHelper to the list.
    bool AddEgressHelper(class EgressHelper* pHelper);
    //////////////////////////////////////////////////////////////////////////
    // Name:  RemoveEgressHelper
    //
    // Description:
    //     Removes an EgressHelper from the list.
    bool RemoveEgressHelper(class EgressHelper* pHelper);

    //////////////////////////////////////////////////////////////////////////
    // Name:  StartEnumEgressHelper
    //
    // Description:
    //     Starts or restarts the enumeration of EgressHelpers in the list.
    //     The next call to GetNextEgressHelper will return the first
    //     EgressHelper if there is one.
    void StartEnumEgressHelper();
    //////////////////////////////////////////////////////////////////////////
    // Name:  GetNextEgressHelper
    //
    // Description:
    //     Gets the next EgressHelper in the enumeration if there is one.
    //     Returns true if the returned EgressHelper is valid, false if there
    //     are no more EgressHelpers.
    bool GetNextEgressHelper(class EgressHelper*& pHelper);

protected:
    class EgressHelper* m_egressHelpers[16];
    int m_enumIndex;

};

//////////////////////////////////////////////////////////////////////////////
// Class: EgressHelper
//
// Description:
//    This class is the base class for FastEgressHelper and SlowEgressHelper.
//    It implements the Verify method.  This static method verifies the
//    configuration of all of the EgressHelpers in the current address space.
//
//    This class is not thread-safe
class EgressHelper : public BlockHelper {
public:

    //////////////////////////////////////////////////////////////////////////
    // Name:  EgressHelper
    //
    // Description:
    //     Creates an instance of this class.  
    EgressHelper();
    
    //////////////////////////////////////////////////////////////////////////
    // Name:  ~EgressHelper
    //
    // Description:
    //     Destroys an instance of this class.  
    ~EgressHelper();
    
    //////////////////////////////////////////////////////////////////////////
    // Name: Verify 
    //
    // Description:
    //     Verifies the current configuration with respect to all of the other 
    //     EgressHelpers in the same address space
    static ix_error Verify();
    
protected:

    bool m_usingTfifo[16];
    static EgressHelperManager s_manager;
};

#endif // _EGRESSHELPER_H_
