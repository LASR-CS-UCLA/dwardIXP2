# -*-Makefile-*-
#		INTEL CORPORATION PROPRIETARY INFORMATION
# This software is supplied under the terms of a license agreement or
# nondisclosure agreement with Intel Corporation and may not be copied
# or disclosed except in accordance with the terms of that agreement.
#	Copyright (C) 2000 Intel Corporation. All Rights Reserved.


#LOG        =      DEBUG_ME DEBUG_INTF DEBUG_INTF_IDL
LOG         =  	   
ERROR       =      ERROR_INTF
#ERROR      = 


# MORE_DEFS: extra -D defines
MORE_DEFS =     IOSTYLE=HARDWARE LINUX  $(LOG) $(ERROR) 


# ISRCD: where to find includes
ISRCD     =     . 

IMORE     =     .\
		$(IXROOT)/include \
		$(IXROOT)/src/microace/common/resource_manager/include  \
		$(IXROOT)/src/microace/common/wbench/Include \
		$(IXROOT)/src/microace/common/wbench/osApi \
		$(IXROOT)/src/microace/common/wbench/Utils \
		$(IXROOT)/src/microace/include \
		$(IXROOT)/src/microace/include/IXPblocks \
                $(IXROOT)/src/microace/aces/interface_ace/microblock   \
		$(IXROOT)/src/microace/aces/interface_ace/include \
		$(IXROOT)/src/microace/aces/interface_ace/source/driver/octdrv \
		$(IXROOT)/src/microace/aces/interface_ace/source/driver/gigadrv \
		$(IXROOT)/src/microace/aces/interface_ace/source/ingress/idl 


# XSCRD : where to find source for library
XSRCD	  =	.
LSRCD     =     .
DSCRD     =     .

#LDLIB1=   ix mebctrl ue pthread
XLIB2     =    rm ix ue
XLIB3     =    pthread

# XCSRC: basenames for "C" modules
XCSRC     =	

# XPSRC: basenames for "C++" modules
XPSRC     =	ingress_ace \
	        ../../../../common/BlockHelper   \
        	../common/IngressHelper    \
	        ../octal/SlowIngressHelper \
        	../gigabit/FastIngressHelper

XIDIR	  =     $(IXROOT)/include/idl
XISRC	  =     ingress_ace ievent l3

# where to put the generated IDL C source 
IDLXSRCD  =     idl

# where to put the generated IDL header files 
IDLISRCD  =     idl


XNAME	  =     ingressAce 

include ${IXROOT}/src/Makefile.rules

WARN=		${WARN_${WARNLEVEL}} -Wno-cast-qual
