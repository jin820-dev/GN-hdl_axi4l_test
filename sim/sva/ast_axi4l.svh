// ------------------------------------------------------------
// File    : ast_axi4l.svh
// Author  : jin820
// Created : 2026-01-06
// Updated :
// History:
// 2026-01-06  Initial version
// ------------------------------------------------------------

`ifndef AST_AXI4L_SVH
`define AST_AXI4L_SVH

//============================================================
// AXI4-Lite protocol properties (definitions only)
// - Observes m_axi_* signals (MASTER-side naming)
// - No assert/cover here. Those are in ast_axi4l.sv.
//============================================================

// -----------------------------
// Common helpers
// -----------------------------
localparam int AXI_STRB_W = AXI_DATA_W/8;

// Reset is considered "inactive" only when reset_n is exactly 1'b1.
// (When reset_n is 0 or X/Z, properties are disabled on the assertion side.)
`define AST_DIS_RST (reset_n !== 1'b1)

`define HS(V,R) ((V) && (R))

// -----------------------------
// 1) VALID must stay high until READY
// -----------------------------
property p_awvalid_hold;
  disable iff (`AST_DIS_RST)
  (m_axi_awvalid && !m_axi_awready) |=> m_axi_awvalid;
endproperty

property p_wvalid_hold;
  disable iff (`AST_DIS_RST)
  (m_axi_wvalid && !m_axi_wready) |=> m_axi_wvalid;
endproperty

property p_arvalid_hold;
  disable iff (`AST_DIS_RST)
  (m_axi_arvalid && !m_axi_arready) |=> m_axi_arvalid;
endproperty

property p_bvalid_hold;
  disable iff (`AST_DIS_RST)
  (m_axi_bvalid && !m_axi_bready) |=> m_axi_bvalid;
endproperty

property p_rvalid_hold;
  disable iff (`AST_DIS_RST)
  (m_axi_rvalid && !m_axi_rready) |=> m_axi_rvalid;
endproperty

// -----------------------------
// 2) Stable while waiting (VALID && !READY)
// -----------------------------
property p_awaddr_stable_while_wait;
  disable iff (`AST_DIS_RST)
  (m_axi_awvalid && !m_axi_awready) |=> $stable(m_axi_awaddr);
endproperty

property p_araddr_stable_while_wait;
  disable iff (`AST_DIS_RST)
  (m_axi_arvalid && !m_axi_arready) |=> $stable(m_axi_araddr);
endproperty

property p_wdata_wstrb_stable_while_wait;
  disable iff (`AST_DIS_RST)
  (m_axi_wvalid && !m_axi_wready) |=> ($stable(m_axi_wdata) && $stable(m_axi_wstrb));
endproperty

property p_bresp_stable_while_wait;
  disable iff (`AST_DIS_RST)
  (m_axi_bvalid && !m_axi_bready) |=> $stable(m_axi_bresp);
endproperty

property p_rresp_rdata_stable_while_wait;
  disable iff (`AST_DIS_RST)
  (m_axi_rvalid && !m_axi_rready) |=> ($stable(m_axi_rresp) && $stable(m_axi_rdata));
endproperty

// -----------------------------
// 3) X/Z checks (protocol hygiene)
// -----------------------------
property p_awvalid_not_x;
  disable iff (`AST_DIS_RST)
  !$isunknown(m_axi_awvalid);
endproperty

property p_wvalid_not_x;
  disable iff (`AST_DIS_RST)
  !$isunknown(m_axi_wvalid);
endproperty

property p_arvalid_not_x;
  disable iff (`AST_DIS_RST)
  !$isunknown(m_axi_arvalid);
endproperty

property p_bvalid_not_x;
  disable iff (`AST_DIS_RST)
  !$isunknown(m_axi_bvalid);
endproperty

property p_rvalid_not_x;
  disable iff (`AST_DIS_RST)
  !$isunknown(m_axi_rvalid);
endproperty

property p_awaddr_not_x_when_awvalid;
  disable iff (`AST_DIS_RST)
  m_axi_awvalid |-> !$isunknown(m_axi_awaddr);
endproperty

property p_araddr_not_x_when_arvalid;
  disable iff (`AST_DIS_RST)
  m_axi_arvalid |-> !$isunknown(m_axi_araddr);
endproperty

property p_wpayload_not_x_when_wvalid;
  disable iff (`AST_DIS_RST)
  m_axi_wvalid |-> (!$isunknown(m_axi_wdata) && !$isunknown(m_axi_wstrb));
endproperty

property p_bresp_not_x_when_bvalid;
  disable iff (`AST_DIS_RST)
  m_axi_bvalid |-> !$isunknown(m_axi_bresp);
endproperty

property p_rresp_not_x_when_rvalid;
  disable iff (`AST_DIS_RST)
  m_axi_rvalid |-> !$isunknown(m_axi_rresp);
endproperty

// -----------------------------
// 4) Optional bounded wait (parameter MAX_WAIT_CYCLES in .sv)
// -----------------------------
property p_aw_handshake_within_n(int n);
  disable iff (`AST_DIS_RST)
  m_axi_awvalid |-> ##[0:n] `HS(m_axi_awvalid, m_axi_awready);
endproperty

property p_w_handshake_within_n(int n);
  disable iff (`AST_DIS_RST)
  m_axi_wvalid |-> ##[0:n] `HS(m_axi_wvalid, m_axi_wready);
endproperty

property p_ar_handshake_within_n(int n);
  disable iff (`AST_DIS_RST)
  m_axi_arvalid |-> ##[0:n] `HS(m_axi_arvalid, m_axi_arready);
endproperty

property p_b_handshake_within_n(int n);
  disable iff (`AST_DIS_RST)
  m_axi_bvalid |-> ##[0:n] `HS(m_axi_bvalid, m_axi_bready);
endproperty

property p_r_handshake_within_n(int n);
  disable iff (`AST_DIS_RST)
  m_axi_rvalid |-> ##[0:n] `HS(m_axi_rvalid, m_axi_rready);
endproperty

// -----------------------------
// 5) Optional policy: forbid concurrent read/write address phases
// -----------------------------
property p_no_concurrent_ar_aw;
  disable iff (`AST_DIS_RST)
  !(m_axi_awvalid && m_axi_arvalid);
endproperty

// -----------------------------
// 6) Covers (optional to use in .sv)
// -----------------------------
property p_cov_aw_hs;
  disable iff (`AST_DIS_RST)
  `HS(m_axi_awvalid, m_axi_awready);
endproperty

property p_cov_w_hs;
  disable iff (`AST_DIS_RST)
  `HS(m_axi_wvalid, m_axi_wready);
endproperty

property p_cov_ar_hs;
  disable iff (`AST_DIS_RST)
  `HS(m_axi_arvalid, m_axi_arready);
endproperty

property p_cov_b_hs;
  disable iff (`AST_DIS_RST)
  `HS(m_axi_bvalid, m_axi_bready);
endproperty

property p_cov_r_hs;
  disable iff (`AST_DIS_RST)
  `HS(m_axi_rvalid, m_axi_rready);
endproperty

// -------------------------------
// assertion fail test for debug
// -------------------------------
property p_force_fail(clk);
    @(posedge clk) 1'b0;
endproperty

`undef HS
`undef AST_DIS_RST

`endif // AST_AXI4L_SVH



