# -*-Makefile-*-
#		INTEL CORPORATION PROPRIETARY INFORMATION
# This software is supplied under the terms of a license agreement or
# nondisclosure agreement with Intel Corporation and may not be copied
# or disclosed except in accordance with the terms of that agreement.
#	Copyright (C) 2000 Intel Corporation. All Rights Reserved.
#
# 

include ${IXROOT}/src/Makefile.rules

driver:: \
	 ${MODDST}/dward.reg.config \
	 ${MODDST}/dward.debug.config


${MODDST}/%.sh: %.sh
	@[ -d ${dir $@} ] || mkdir -p ${dir $@}
	@[ ! -f $@ ] || rm -f $@
	install -m 0555 $< $@

${MODDST}/%.config: %.config
	@[ -d ${dir $@} ] || mkdir -p ${dir $@}
	@[ ! -f $@ ] || rm -f $@
	install -m 0555 $< $@


distclean:: clean

clean::
	rm -f 	 \
	 	${MODDST}/dward.reg.config \
		${MODDST}/dward.debug.config








