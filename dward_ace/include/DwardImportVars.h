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

#ifndef _DWARDIMPORTVARS_H_
#define _DWARDIMPORTVARS_H_

// First, the core symbols
#ifndef MICROCODE
// **********************************************************************

#define COUNT_STATS_BLOCK_STR        "_COUNT_STATS_BLOCK"

// Greg's additions
// We need to keep track of the flow table.  We will let the
//  strong arm allocate this for the microengines

// The starting location of the table in memory. This is a memory address
#define FLOW_TABLE_STARTING_LOCATION_STR "_FLOW_TABLE_STARTING_LOCATION"

// The starting location of the flow table entries in memory
//  This is in scratch and stores the corresponding structure
//  listed in DwardControlBlock.h
#define _FLOW_TABLE_ENTRIES_LOCATION_STR "_FLOW_TABLE_ENTRIES_LOCATION"

// The starting location of the flow_table_memory_info structure
#define _SCRATCH_STORAGE_AREA_LOCATION_STR "_SCRATCH_STORAGE_AREA_LOCATION"

// the starting location of the connection hash table
#define _CONN_TABLE_LOCATION_STR "_CONN_TABLE_LOCATION"

#else
// **********************************************************************

// Now the microcode

// this ifndef is here because the workbench doesn't go through the
//  main program when loading code.  When doing this from the core,
//  the variables are patched before this is dynamically loaded.
//  The workbench doesn't use this.  Instead, you must patch these
//  manually.  The workbench then loads this code right onto the
//  engines and the engines know where the values are.
//
// put another way, the workbench has no idea what these variables
//  should be because it only deals with microcode.  It allows you
//  to patch them because, if it didn't, the microengines would never
//  be able to talk to the core.
//
// so, if you are using the workbench you don't want the assembler
//  to put these symbols into the file.  If you aren't then you are
//  using the windows specific bash compiler, which means that the 
//  symbols have to be patched at run time, and then you need these
//  symbols.
#ifndef USING_WORKBENCH
.import_var _COUNT_STATS_BLOCK
.import_var COUNT_TAG

.import_var _FLOW_TABLE_ENTRIES_LOCATION
.import_var _SCRATCH_STORAGE_AREA_LOCATION

.import_var _FLOW_TABLE_STARTING_LOCATION

.import_var _CONN_TABLE_LOCATION

//.import_var _FLOW_TABLE_MEMORY_INFO_LOCATION


#endif

#endif


#endif //_COUNTIMPORTVARS_H_
