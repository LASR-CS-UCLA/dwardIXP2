//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// IngressHelper
//
// Description:
//    This file contains the definition of the IngressHelper class.
//    This is a base class containing the common code for both the
//    Slow and Fast Ingress helpers.
//
// Contents:
//    IngressHelper         - Construct an uninitialized instance.
//    Init                  - Initializes this instance of the class
//    AddMacAddrFilter      - Adds a MAC address to a filter table.
//    RemoveMacAddrFilter   - Removes an existing MAC address from a filter
//                            table 
//    LookupMacAddr         - Performs a lookup of the given MAC address
//                            in the filter table 
//

#ifndef _INGRESSHELPER_H_
#define _INGRESSHELPER_H_

#include "Common.h"
#include "ix/asl/error.h"
#include "IngressControlBlockCommon.h"
#include "ix/microace/rm.h"
#include "BlockHelper.h"


//////////////////////////////////////////////////////////////////////////////
// Class: IngressHelper
//
// Description:
//    This class is a base class for specific ingress helpers (e.g., 
//    SlowIngressHelper and FastIngressHelper) which aid in the setup
//    of ingress control blocks.  Since the MAC address filtering and
//    the generic aspects of maintaining the list of linker variables
//    is common amoungst these specific helpers, this base class provides
//    a single point of implementation for these routines.
//    
//    This class is not thread-safe, and should not be used directly
class IngressHelper : public BlockHelper {
public:

    //////////////////////////////////////////////////////////////////////////
    // Name: IngressHelper 
    //
    // Description:
    //     Creates an uninitialized instance of this class.  The Init
    //     method must be called before any other operations are performed
    //     on the instance of the class.  This design choice is due to the
    //     lack of exception support in the runtime.
    IngressHelper();
    
    //////////////////////////////////////////////////////////////////////////
    // Name: ~IngressHelper 
    //
    // Description:
    //     Frees up any allocated memory associated with this instance.
    //     Specifically, it deallocates the linker variable list
    virtual ~IngressHelper();

#ifndef INGRESS_TEST 
protected:
#endif
    
    //////////////////////////////////////////////////////////////////////////
    // Name: Init
    //
    // Description:
    //     Initializes this instance of the class
    virtual ix_error Init(uint8_t numLinkerVars);

    //////////////////////////////////////////////////////////////////////////
    // Name: AddMacAddrFilter
    //
    // Description:
    //    Adds a MAC address to the filter table.
    virtual ix_error AddMacAddrFilter(bool &duplicate,
                                      mac_addr_filter_node_t *filterTable,
                                      uint8_t macAddr[6], uint32_t port);

    //////////////////////////////////////////////////////////////////////////
    // Name: RemoveMacAddrFilter
    //
    // Description:
    //     Removes an existing MAC address from a filter table 
    virtual ix_error RemoveMacAddrFilter(mac_addr_filter_node_t *filterTable,
                                         uint8_t macAddr[6],
                                         uint32_t port);

    //////////////////////////////////////////////////////////////////////////
    // Name: LookupMacAddr 
    //
    // Description:
    //     Performs a lookup in the given filter table for the given
    //     MAC address
    bool LookupMacAddr(mac_addr_filter_node_t **node,
                       uint16_t &pos,
                       uint16_t &prevPos,
                       mac_addr_filter_node_t *filterTable,
                       uint8_t macAddr[6], uint32_t port);
    
private:
    //////////////////////////////////////////////////////////////////////////
    // Name: HashMACAddr
    //
    // Description:
    //     Computes the Hash value for the given MAC address
    uint16_t HashMacAddr(uint8_t macAddr[6]);
    
};

#endif //_INGRESSHELPER_H_
