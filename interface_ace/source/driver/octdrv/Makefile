# -*-Makefile-*-
#		INTEL CORPORATION PROPRIETARY INFORMATION
# This software is supplied under the terms of a license agreement or
# nondisclosure agreement with Intel Corporation and may not be copied
# or disclosed except in accordance with the terms of that agreement.
#	Copyright (C) 2000 Intel Corporation. All Rights Reserved.

#LOG    =  DRV_DEBUG
LOG    =  

# Module name 
MNAME = octmac

# name of C files 
MCSRC = octmac 

# name of C++ files 
MPSRC =

# other defs
MORE_DEFS= __KERNEL__ MODULE \
	   DEBUG $(LOG) \
	   IOSTYLE=HARDWARE LINUX OS=UNIX \
	   __linux__ 

# where to find include files

ISRCD = .	\
	$(IXROOT)/include ../include/ix 

# where to find sources
MSRCD = .

# This is the new way to do..
#XLIB2 = ix
#XLIB3 = pthread

# Test stuff
#TCSRC = sad
#TLIB2 = ix
#TLIB3 = pthread

include ${IXROOT}/src/Makefile.rules

# bug in the makefile.rules so we redefine what we want 
MODFLAGS= -Wall -Wno-unused -O -Wstrict-prototypes \
          ${MORE_DEFS:%=-D%} -O -Wall ${MODINC:%=-I%} ${CEF} 


