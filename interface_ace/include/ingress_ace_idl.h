/*
** INTEL CORPORATION PROPRIETARY INFORMATION
** This software is supplied under the terms of a license agreement or
** nondisclosure agreement with Intel Corporation and may not be copied
** or disclosed except in accordance with the terms of that agreement.
** Copyright (C) 2000 Intel Corporation. All rights Reserved.
*/


#ifndef INCLUDE_INGRESS_ACE_IDL_H
#define INCLUDE_INGRESS_ACE_IDL_H


#ifdef	__cplusplus
extern "C" {
#endif

extern ix_error	portGetPorts(ix_base_t *basep, tAPortConfig *pPorts);
extern ix_error	portGetConfig(ix_base_t *basep, long port,tPortConfig *pCfg);
extern ix_error	portSetConfig(ix_base_t *basep, long port,const tPortConfig *pCfg);
extern ix_error	portEnable(ix_base_t *basep, long port);
extern ix_error	portDisable(ix_base_t *basep, long port);
extern ix_error	portSetFlags(ix_base_t *basep, long port,unsigned long flags);
extern ix_error	portGetFlags(ix_base_t *basep, long port,unsigned long *pFlags);
extern ix_error portSetMacAddr(ix_base_t *basep, long port, const tMacAddr *pAddr);
extern ix_error portGetMacAddr(ix_base_t *basep, long port, tMacAddr *pAddr);
extern ix_error	portAddMacAddrFilter(ix_base_t *basep, long port,const tMacAddr *pAddr);
extern ix_error	portRemoveMacAddrFilter(ix_base_t *basep, long port,const tMacAddr  *pAddr);
extern ix_error	portSetPromiscMode(ix_base_t *basep, long port);
extern ix_error	portClearPromiscMode(ix_base_t *basep, long port);
extern ix_error	portClearStats(ix_base_t *basep, long port);
extern ix_error	portGetSnmpStats(ix_base_t *basep, long port,tPortSnmpStats *pStats);

extern ix_error	ifGetIfs(ix_base_t *basep, long port,tAIfConfig *pIf);
extern ix_error	ifGetConfig(ix_base_t *basep, long port,long ifNum,tIfConfig *pCfg);
extern ix_error	ifSetConfig(ix_base_t *basep, long port,long ifNum,const tIfConfig *pCfg);
extern ix_error	ifSetFlags(ix_base_t *basep, long port, long ifNum, unsigned long flags);
extern ix_error	ifGetFlags(ix_base_t *basep, long port, long ifNum, unsigned long *pFlags);
extern ix_error	ifAddIf(ix_base_t *basep, long port, long ifNum, const char *pName, 
			unsigned long ipv4Addr, 
			unsigned long ipv4Mask);
extern ix_error	ifRemoveIf(ix_base_t *basep, long port, long ifNum, unsigned long ipV4Addr, 
			unsigned long ipV4Mask);
extern ix_error	eventRegister(ix_base_t *basep, const char *pAceName);
extern ix_error	eventUnregister(ix_base_t *basep, const char *pAceName);

#ifdef __cplusplus
}
#endif


#endif
