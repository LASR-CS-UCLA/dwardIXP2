# -*-Makefile-*-
#		INTEL CORPORATION PROPRIETARY INFORMATION
# This software is supplied under the terms of a license agreement or
# nondisclosure agreement with Intel Corporation and may not be copied
# or disclosed except in accordance with the terms of that agreement.
#	Copyright (C) 2000 Intel Corporation. All Rights Reserved.
#

SUBDIRS= source

# export the idl files
AHDR  = ievent ingress_ace
HDRS  = ${AHDR:%=idl/%.idl}

include ${IXROOT}/src/Makefile.rules

instclean distclean::
	-${QUIET}${RM} lib common


