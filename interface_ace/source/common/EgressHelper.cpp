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

#include "EgressHelper.h"

#ifdef DEBUG_ME
#include <stdio.h>
#define DBG_MSG(args...) printf(##args)
#else
#define DBG_MSG(args...)
#endif

//////////////////////////////////////////////////////////////////////////
// Name:  EgressHelperManager
//
// Description:
//     Creates an instance of this class.  
EgressHelperManager::EgressHelperManager() : m_enumIndex(0) {
    DBG_MSG("EgressHelperManager::EgressHelperManager\n");
    for (int i = 0; i < 16; i++) {
        m_egressHelpers[i] = NULL;
    }
}


//////////////////////////////////////////////////////////////////////////
// Name:  AddEgressHelper
//
// Description:
//     Adds an EgressHelper to the list.
bool EgressHelperManager::AddEgressHelper(class EgressHelper* pHelper) {
    DBG_MSG("EgressHelperManager::AddEgressHelper\n");
    bool res = false;

    for (int i = 0; i < 16; i++) {
        if (m_egressHelpers[i] == NULL) {
            DBG_MSG("EgressHelperManager::AddEgressHelper found a slot\n");
            m_egressHelpers[i] = pHelper;
            res = true;
            break;
        }
    }

    return res;
}

//////////////////////////////////////////////////////////////////////////
// Name:  RemoveEgressHelper
//
// Description:
//     Removes an EgressHelper from the list.
bool EgressHelperManager::RemoveEgressHelper(class EgressHelper* pHelper) {
    bool res = false;

    for (int i = 0; i < 16; i++) {
        if (m_egressHelpers[i] == pHelper) {
            m_egressHelpers[i] = NULL;
            res = true;
            break;
        }
    }

    return res;
}

//////////////////////////////////////////////////////////////////////////
// Name:  StartEnumEgressHelper
//
// Description:
//     Starts or restarts the enumeration of EgressHelpers in the list.
//     The next call to GetNextEgressHelper will return the first
//     EgressHelper if there is one.
void EgressHelperManager::StartEnumEgressHelper() {
    m_enumIndex = 0;
}

//////////////////////////////////////////////////////////////////////////
// Name:  GetNextEgressHelper
//
// Description:
//     Gets the next EgressHelper in the enumeration if there is one.
//     Returns true if the returned EgressHelper is valid, false if there
//     are no more EgressHelpers.
bool EgressHelperManager::GetNextEgressHelper(class EgressHelper*& pHelper) {
    bool res = false;

    for ( ; m_enumIndex < 16; m_enumIndex++) {
        if (m_egressHelpers[m_enumIndex] != NULL) {
            pHelper = m_egressHelpers[m_enumIndex];
            res = true;
            break;
        }
    }

    m_enumIndex++;

    return res;
}

EgressHelperManager EgressHelper::s_manager;

//////////////////////////////////////////////////////////////////////////
// Name:  EgressHelper
//
// Description:
//     Creates an unintialized instance of this class.  
EgressHelper::EgressHelper() {
    s_manager.AddEgressHelper(this);
    for (int j = 0; j < 16; ++j) {
        m_usingTfifo[j] = false;
    }
}

//////////////////////////////////////////////////////////////////////////
// Name:  ~EgressHelper
//
// Description:
//     Destroys an instance of this class.  
EgressHelper::~EgressHelper() {
    s_manager.RemoveEgressHelper(this);
}
    
//////////////////////////////////////////////////////////////////////////
// Name: Verify 
//
// Description:
//     Verifies the current configuration with respect to all of the other 
//     EgressHelpers in the same address space
ix_error EgressHelper::Verify() {
    bool tfifoUsed[16] = { false };
    ix_error res = 0;
    bool moreEgressHelpers = true;

    s_manager.StartEnumEgressHelper();
    while (moreEgressHelpers) {
        DBG_MSG("Checking next EgressHelper...\n");
        EgressHelper* pHelper = NULL;
        moreEgressHelpers = s_manager.GetNextEgressHelper(pHelper);
        if (!moreEgressHelpers) {
            break;
        }

        for (int i = 0; i < 16; i++) {
            if (pHelper->m_usingTfifo[i] && tfifoUsed[i]) {
                return ix_error_new(IX_ERROR_LEVEL_LOCAL, 0, 0,
                      "EgressHelper::Verify TFIFO (%d) used multiple times!",
                      i);
            }
            if (pHelper->m_usingTfifo[i]) {
                tfifoUsed[i] = true;
            }
        }
    }

    for (int j = 0; j < 16; j++) {
        if (!tfifoUsed[j]) {
            return ix_error_new(IX_ERROR_LEVEL_LOCAL, 0, 0,
                        "EgressHelper::Verify TFIFO not used!");
        }
    }
                
    return res;
}
    
