//////////////////////////////////////////////////////////////////////////////
//           INTEL CORPORATION PROPRIETARY INFORMATION
//  This software is supplied under the terms of a license agreement or
//  nondisclosure agreement with Intel Corporation and may not be copied
//  or disclosed except in accordance with the terms of that agreement.
//      Copyright (c) 1999-2000 Intel Corporation.  All Rights Reserved.
//////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////
// IngressMEB_h - macros used with the Slow and Fast Ingress MEBs 
//
// Description:
//    This file contains macros used with the Slow and Fast Ingress MEBs
//
// Contents:
//    Ingress_IssueRcvReq       - Forms and issues a receive request on the 
//                              IX-bus
//    Ingress_WaitForRcvReq     - Waits for the results of the previous 
//                              receive request and returns the corresponding 
//                              receive control
//    Ingress_TransferData      - This routine initiates a data transfer from 
//                              the given rfifo slot into the given sdram 
//                              address.
//    Ingress_InternalGetDataPtr
//                              - This routine computes the actual sdram buffer 
//                              data pointer.
//    Ingress_AnalyzeFirstMpkt  - This macro will read the dmac and ethernet 
//                              type from the rfifo slot and then classify the 
//                              type and filter on the MAC address

#ifndef _INGRESS_H_
#define _INGRESS_H_

#include "Utils_h.uc"
#include "RegisterMap_h.uc"
#include "field.uc"
#include "xbuf.uc"

// Move to some appropriate place
#define INGRESS_RET_UNKNOWN     1
#define INGRESS_RET_IP          2
#define INGRESS_RET_ARP         3

#define IX_HTYPE_ETHER          1
#define IX_IFTYPE_ETHER         1
#define IX_RXSTAT_UCAST         1
#define IX_RXSTAT_BCAST         2
#define IX_RXSTAT_MCAST         4
#define IX_RXSTAT_PROMISC       8

#macro INGRESS_ADV_SEQ_NUM(in_sop_seq)
    DL_SetSeqNum(in_sop_seq)
    DL_WaitAndIncrSeqNum()
#endm

//////////////////////////////////////////////////////////////////////////////
// PUBLIC INTERFACE
//////////////////////////////////////////////////////////////////////////////


//////////////////////////////////////////////////////////////////////////////
// Function: Ingress_IssueRcvReq
//
// Parameters:
//    in_port           - (IN) The port number on which to perform the receive
//                          (including the MAC), i.e., 6 bits
//    in_tid            - (IN) The thread ID of this thread
//    in_rfifo          - (IN) The rfifo slot to use in the receive
//    in_fast_sel       - (IN) The fast select fields of the receive request
//                            00 = slow
//                            01 = fast with seq. number 1
//                            10 = fast with seq. number 2
//
// Description:
//    This routine issues a receive request for the given
//    port and into the given rfifo slot.  
//
// Returns:
//    Nothing
//
// Context:
//
// Comments:
//    No bounds checking is done of the given fields, they should
//    all conform to the appropriate sizes
#macro Ingress_IssueRcvReq(in_port, in_tid, in_rfifo, in_fast_sel)
; macro Ingress_IssueRcvReq(
;               in_port, 
;               in_tid, 
;               in_rfifo, 
;               in_fast_sel)
.local temp $rcv
    ; Fill in the receive request
    move(temp, in_port) ; port (and mac) first
    alu_shf[temp, temp, OR, in_tid, <<RCV_REQ_TID_SHIFT] ; tid next
    alu_shf[temp, temp, OR, in_fast_sel, <<RCV_REQ_FASTSEL_SHIFT] ; fastsel next
    alu_shf[$rcv, temp, OR, in_rfifo, <<RCV_REQ_RFIFO1_SHIFT] ; rfifo last
    csr[write,  $rcv, rcv_req], ctx_swap
.endlocal
#endm


//////////////////////////////////////////////////////////////////////////////
// Function: Ingress_WaitForRcvReq
//
// Parameters:
//    out_rcv_cntrl      - (OUT) The value of the receive control register after
//                          the receive request has been processed
//
// Description:
//    This routine waits for an IX-bus transfer to complete (presumably
//    from a previous call to Ingress_IssueRcvReq) and when it does, reads 
//    and returns the resulting receive control register
//
// Returns:
//    The receive control register associated with the previous receive 
//    request
//
// Context:
//
// Comments:
//  
#macro Ingress_WaitForRcvReq(out_rcv_cntrl)
; macro Ingress_WaitForRcvReq(
;               out_rcv_cntrl)
.local $rcv
    // Start receive is a signal sent from the FBI indicating that
    // the rcv_cntl register can be read.  It is sent in response to
    // a previous receive request, likely issued in Ingress_IssueRcvReq
    ctx_arb[start_receive]
    csr[read, $rcv, rcv_cntl], ctx_swap
    move(out_rcv_cntrl, $rcv) ; copy the rcv control into the output
.endlocal
#endm


//////////////////////////////////////////////////////////////////////////////
// Function: Ingress_TransferData
//
// Parameters:
//    in_ptr            - (IN) The sdram data pointer where to transfer the data
//    in_rfifo          - (IN) The rfifo slot of the data
//    in_optional_token - (IN) The memory token to pass to the rfifo transfer
//
// Description:
//    This routine initiates a data transfer from the given rfifo slot
//    into the given sdram address.
//
// Returns:
//    N/A
//
// Context:
//
// Comments:
#macro Ingress_TransferData(in_ptr, in_rfifo, in_optional_token)
; macro Ingress_TransferData(
;               in_ptr, 
;               in_rfifo,
;               in_optional_token)
.local rfifo_qwd_addr
    ; The sdram[r_fifo_rd] command wants rfifo addr, not slot
    ; so convert the slot to addr by multiplying by 8
    alu[rfifo_qwd_addr, --, B, in_rfifo, <<3]
    dram_rfifo_read(in_ptr, 0, rfifo_qwd_addr, 0, 8, in_optional_token)
.endlocal
#endm


//////////////////////////////////////////////////////////////////////////////
// Function: Ingress_InternalGetDataPtr
//
// Parameters:
//    out_ptr           - (OUT) The sdram data pointer for the data in the 
//                      buffer
//    in_buf_handle     - (IN) The buffer handle
//
// Description:
//    This routine computes the actual sdram buffer data pointer.
//    Why not just use the public routine from Buf_h (Buf_GetDataPtr)?
//    Because that requires an SRAM read that is superfluous in the
//    ingress code because it knows the header pad.  This routine
//    adds in the header pad that is knows is in the buffer meta
//    data rather than re-reading it.
//
// Returns:
//    N/A
//
// Context:
//
// Comments:
#macro Ingress_InternalGetDataPtr(out_ptr, in_buf_handle)
; #macro Ingress_InternalGetDataPtr(
;               out_ptr, 
;               in_buf_handle)
    Buf_GetData(out_ptr, in_buf_handle)
    .local header_pad
        immed32(header_pad, BUF_HEADER_PAD)
        alu[out_ptr, out_ptr, +, header_pad, >>3] // 3 is bit-to-byte conv.
    .endlocal
#endm

//////////////////////////////////////////////////////////////////////////////
// Function: Ingress_AnalyzeFirstMpkt
//
// Parameters:
//    out_rx_flags          - (OUT) The receive flags associated with this MAC
//                          (e.g., IX_RXSTAT_UCAST, IX_RXSTAT_MCAST, 
//                          IX_RXSTAT_BCAST)
//    out_cls_results       - (OUT) The results of the classification of the
//                          ethernet type of the packet.  One of
//                           INGRESS_RET_UNKNOWN,
//                           INGRESS_RET_IP,
//                           INGRESS_RET_ARP, ...
//    in_rfifo              - (IN) The rfifo slot holding the first mpacket of
//                          to packet to filter
//    in_mac_filters_addr   - (IN) The address of the head of the MAC
//                          address filter list
//    in_flags              - (IN) The ingress flags
//    in_port               - (IN) The ingress port
//
// Description:
//    This macro will read the dmac and ethernet type from the rfifo 
//    slot and then classify the type and filter on the MAC address
//
// Returns:
//    Will set the zero condition code if the packet is to be discarded
//
// Context:
//
// Comments:
//  
#macro Ingress_AnalyzeFirstMpkt(out_rx_flags, out_cls_results, in_rfifo, in_mac_filters_addr, in_flags, in_port)
;#macro Ingress_AnalyzeFirstMpkt(
;               out_rx_flags, 
;               out_cls_results, 
;               in_rfifo, 
;               in_mac_filters_addr, 
;               in_flags)
.local rfifo_qwd_addr eth_type dmac_hi dmac_lo
    ; Read in the dmac from the RFIFO
    alu[rfifo_qwd_addr, --, B, in_rfifo, <<3]
    xbuf_alloc($eth_hdr, 4)
    r_fifo_rd[$eth_hdr[0], rfifo_qwd_addr, 0, 2], ctx_swap
    move(dmac_hi, $eth_hdr[0])
    alu_shf[dmac_lo, --, B, $eth_hdr[1], >>16]
    alu_shf[eth_type, --, B, $eth_hdr[3], >>16]
    xbuf_free($eth_hdr)
    _Ingress_Classify(out_cls_results, eth_type)
    _Ingress_FilterMAC(out_rx_flags, dmac_hi, dmac_lo, in_mac_filters_addr, in_flags, in_port)
.endlocal
#endm


//////////////////////////////////////////////////////////////////////////////
// Function: _Ingress_Classify
//
// Parameters:
//    out_cls_results       - (OUT) The results of the classification
//    in_eth_type           - (IN) The ethernet type of the packet
//
// Description:
//    This macro will classify the given ethernet type and return the 
//    appropriate result.
//
// Returns:
//    A the classification of the ethernet packet
//
// Context:
//
// Comments:
//  
#macro _Ingress_Classify(out_cls_results, in_eth_type)
;#macro _Ingress_Classify(
;               out_cls_results, 
;               in_eth_type)
.local tmp_type
    ; .if (in_eth_type == ETH_TYPE_IP)
    ;       return INGRESS_RET_IP
    immed32(tmp_type, 0x800)
    alu[--, in_eth_type, -, tmp_type]
    br=0[end#], defer[1], guess_branch
    immed[out_cls_results, INGRESS_RET_IP]

    ; .if (in_eth_type == ETH_TYPE_ARP)
    ;       return INGRESS_RET_ARP
    immed32(tmp_type, 0x806)
    immed32(out_cls_results, INGRESS_RET_ARP)
    alu[--, in_eth_type, -, tmp_type]
    br=0[end#]
    
    ; Unknown
    immed32(out_cls_results, INGRESS_RET_UNKNOWN)

end#:
.endlocal
#endm


//////////////////////////////////////////////////////////////////////////////
// Function: _Ingress_FilterMAC
//
// Parameters:
//    out_rx_flags          - (OUT) The receive flags associated with this MAC
//                          (e.g., IX_RXSTAT_UCAST, IX_RXSTAT_MCAST, 
//                          IX_RXSTAT_BCAST)
//    in_dmac_hi            - (IN) The most significant 32 bits of the DMAC
//    in_dmac_lo            - (IN) The least significant 16 bits of the 
//                          DMAC
//    in_mac_filters_addr   - (IN) The address of the MAC address hash table
//    in_flags              - (IN) The ingress flags
//    in_port               - (IN) The ingress port number
//
// Description:
//    This macro will check the given DMAC address against the given list
//    of MAC addresses (hash table).  In addition, it will also check if the 
//    DMAC is broadcast, multicast, or unicast and if the flags will permit
//    the packet (e.g., PROMISC will allow all packets, ALLMULTI will
//    allow all multicast packets, broadcast is always allowed).
//
// Returns:
//    A the zero condition code will be set of the packet is to be discarded
//
// Context:
//
// Comments:
//  
#define INGRESS_BROADCAST_MAC_LO    0xffff
#define INGRESS_BROADCAST_MAC_HI    0xffffffff
#define INGRESS_MULTICAST_BIT       24
#macro _Ingress_FilterMAC(out_rx_flags, in_dmac_hi, in_dmac_lo, in_mac_filters_addr, in_flags, in_port)
; #macro _Ingress_FilterMAC(
;               out_rx_flags, 
;               in_dmac_hi, 
;               in_dmac_lo, 
;               in_mac_filters_addr, 
;               in_flags,
;               in_port)
    ; Check for broadcast/multicast
    br_bclr[dmac_hi, INGRESS_MULTICAST_BIT, not_multicast#], guess_branch
    
    ; Check for broadcast, a special case of multicast
    .if (in_dmac_lo == INGRESS_BROADCAST_MAC_LO)
        .if (in_dmac_hi == INGRESS_BROADCAST_MAC_HI)
            immed32(out_rx_flags, IX_RXSTAT_BCAST)
            br[pass#]
        .endif
    .endif

    ; So it is simply multicast, not broadcast
    immed32(out_rx_flags, IX_RXSTAT_MCAST)
    .if (in_flags & INGRESS_FLAGS_ALLMULTI)
        br[pass#]
    .endif
    br[check_promisc#]

    not_multicast#:
    immed32(out_rx_flags, IX_RXSTAT_UCAST)

    check_promisc#:
    ; Check for promiscuous mode, assume we are in promisc mode, and back
    ; out later if this turns out not to be the case
    alu[--, in_flags, AND, INGRESS_FLAGS_PROMISC]
    br=0[not_promisc#], guess_branch
    alu[out_rx_flags, out_rx_flags, OR, IX_RXSTAT_PROMISC]
    br[pass#]

    not_promisc#:
    ; Search the MAC addr hash table
    .local index index_mask cur_port port_mask next_index
        xbuf_alloc($cur_entry, 2)
        _Ingress_HashMAC(next_index, in_dmac_hi, in_dmac_lo)  // Get  Hash Index
        immed[index_mask, 0x3ff]
        immed[port_mask, 0x3f]
        alu[next_index, next_index, AND, index_mask, >>1]
        br!=0[loop#], guess_branch
        ; A hash of zero is invalid, set it to 1
        immed[next_index, 1]
loop#:
        alu_shf[index, --, b, next_index, <<1] // Each entry is 8 bytes wide
        sram[read, $cur_entry[0], in_mac_filters_addr, index, 2], priority, ctx_swap    //Read the entry
        alu_shf[next_index, $cur_entry[1], AND, index_mask] //Extract the next index field
        br=0[not_found#] //If next_index == 0 then there is no hash entry
        
        alu_shf[--, next_index, -, index, >>1] // If Index == NextIndex we got the right pointer
        br!=0[next#], defer[2]
        alu_shf[cur_port, port_mask, AND, $cur_entry[1], >>10] // Compare the port
        alu[--, cur_port, -, in_port]
        br!=0[not_found#]
        // No collision so compare the MAC address to see if we have a match
        alu[--, in_dmac_hi, -, $cur_entry[0]]
        br!=0 [not_found#]
        alu[--, in_dmac_lo, -, $cur_entry[1], >>16]
        br=0[end#], defer[1], guess_branch
        alu[--, --, B, 1]
        br[not_found#]

next#:
        br!=0[loop#] // Port comparison
        alu[--, in_dmac_hi, -, $cur_entry[0]]
        br!=0 [loop#]
        alu[--, in_dmac_lo, -, $cur_entry[1], >>16]
        br=0[end#], defer[1], guess_branch
        alu[--, --, B, 1]
        br[loop#]

not_found#:
        ; we didn't find the address, so discard the packet
        alu[--, --, B, 0]
        br[end#]
        xbuf_free($cur_entry)
    .endlocal

pass#:
    ; Clear the zero condition code since we will keep this packet
    alu[--, --, B, 1]
end#:
#endm

//////////////////////////////////////////////////////////////////////////////
// Function: _Ingress_HashMAC
//
// Parameters:
//    out_index             - (OUT) The hash of the given mac address
//    in_mac_hi             - (IN) The most significant 32 bits of the MAC
//    in_mac_lo             - (IN) The least significant 16 bits of the 
//                          MAC
//
// Description:
//    L2 Address Soft hash function. Takes a 6 byte L2 address as argument and returns
//    a single byte Index
//
// Returns:
//    The software hash of the given MAC address
//
// Context:
//
// Comments:
//  
#macro _Ingress_HashMAC(out_index, in_mac_hi, in_mac_lo)
    alu_shf[out_index, --, B, in_mac_hi, <<16]
    alu_shf[out_index, in_mac_lo, XOR, out_index, >>16]
    alu_shf[out_index, out_index, XOR, in_mac_hi, >>16]
#endm

#endif //_INGRESS_H_
