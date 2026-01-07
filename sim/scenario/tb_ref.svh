// ------------------------------------------------------------
// File    : tb_ref.svh
// Author  : jin820
// Created : 2026-01-06
// Updated :
// History:
// 2026-01-06  Initial version
// ------------------------------------------------------------

// -------------------------------
// board_top reference signals
// -------------------------------
// parameter
parameter integer AXI_ADDR_W = 32;
parameter integer AXI_DATA_W = 32;
localparam int AXI_STRB_W = AXI_DATA_W/8;

// common signal
logic                       clk    ;
logic                       reset_n;
// axi4-lite signal
logic [AXI_ADDR_W-1:0]      m_axi_awaddr    ;
logic                       m_axi_awvalid   ;
logic                       m_axi_awready   ;
logic [AXI_DATA_W-1:0]      m_axi_wdata     ;
logic [AXI_DATA_W/8-1:0]    m_axi_wstrb     ;
logic                       m_axi_wvalid    ;
logic                       m_axi_wready    ;
logic [1:0]                 m_axi_bresp     ;
logic                       m_axi_bvalid    ;
logic                       m_axi_bready    ;
logic [AXI_ADDR_W-1:0]      m_axi_araddr    ;
logic                       m_axi_arvalid   ;
logic                       m_axi_arready   ;
logic [AXI_DATA_W-1:0]      m_axi_rdata     ;
logic [1:0]                 m_axi_rresp     ;
logic                       m_axi_rvalid    ;
logic                       m_axi_rready    ;
logic [AXI_DATA_W-1:0]      w_REG_CTRL_o    ;
logic [AXI_DATA_W-1:0]      w_REG_STATUS_o  ;


// -------------------------------
// board_top alias
// -------------------------------
assign clk      = board_top.clk;
assign reset_n  = board_top.reset_n;

// Model
assign m_axi_awready  = board_top.i_mdl_axi4l_mst.m_axi_awready   ;
assign m_axi_wready   = board_top.i_mdl_axi4l_mst.m_axi_wready    ;
assign m_axi_bresp    = board_top.i_mdl_axi4l_mst.m_axi_bresp     ;
assign m_axi_bvalid   = board_top.i_mdl_axi4l_mst.m_axi_bvalid    ;
assign m_axi_arready  = board_top.i_mdl_axi4l_mst.m_axi_arready   ;
assign m_axi_rdata    = board_top.i_mdl_axi4l_mst.m_axi_rdata     ;
assign m_axi_rresp    = board_top.i_mdl_axi4l_mst.m_axi_rresp     ;
assign m_axi_rvalid   = board_top.i_mdl_axi4l_mst.m_axi_rvalid    ;

// -------------------------------
// Model task wrapper
// -------------------------------

task automatic write(
    input logic [AXI_ADDR_W-1:0]  addr,
    input logic [AXI_DATA_W-1:0]  data,
    input logic [AXI_STRB_W-1:0]  strb,
    input int unsigned            max_wait = 0
);
    board_top.i_mdl_axi4l_mst.axi4l_write(addr, data, strb, 0);
endtask

task automatic read(
    input  logic [AXI_ADDR_W-1:0] addr,
    output logic [AXI_DATA_W-1:0] data,
    output logic [1:0]            resp,
    input  int unsigned           max_wait = 0
);
    board_top.i_mdl_axi4l_mst.axi4l_read(addr, data, resp, 0);
endtask
