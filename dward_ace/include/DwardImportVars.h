//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// CountImportVars.h 
//
// Description:
//    This file contains a list of the imported linker variables 
//    necessary for the Counter transform building block.  There
//    are two lists in the file that need to be kept in sync.
//    The first list is for the microcode and contains the actual
//    .import_var statements.  The second list is the strings
//    used by the core/linker to patch these symbols.  Don't change
//    one without the other.

// modified by Greg Prier
// I added the variables for the flow table

#ifndef _COUNTIMPORTVARS_H_
#define _COUNTIMPORTVARS_H_

// First, the core symbols
#ifndef MICROCODE
// **********************************************************************

#define COUNT_STATS_BLOCK_STR        "_COUNT_STATS_BLOCK"

// Greg's additions
// We need to keep track of the flow table.  We will let the
//  strong arm allocate this for the microengines

// The starting location of the table in memory. This is a memory address
#define FLOW_TABLE_STARTING_LOCATION_STR "_FLOW_TABLE_STARTING_LOCATION"

// The size of the table in buckets.  This is how much memory has been 
//  allocated
#define FLOW_TABLE_NUMBER_OF_BUCKETS_STR "_FLOW_TABLE_NUMBER_OF_BUCKETS_STR"


#else
// **********************************************************************

// Now the microcode
.import_var _COUNT_STATS_BLOCK

.import_var _FLOW_TABLE_STARTING_LOCATION
.import_var _FLOW_TABLE_NUMBER_OF_BUCKETS
#endif


#endif //_COUNTIMPORTVARS_H_
