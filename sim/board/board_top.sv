// ------------------------------------------------------------
// File    : board_top.sv
// Author  : jin820
// Created : 2026-01-06
// Updated :
// History:
// 2026-01-06  Initial version
// ------------------------------------------------------------

`timescale 1ns/1ps
`default_nettype none

module board_top();

    // parameter
    parameter integer AXI_ADDR_W = 32;
    parameter integer AXI_DATA_W = 32;

    // common signal
    logic                       clk    ;
    logic                       reset_n;
    // axi4-lite signal
    logic [AXI_ADDR_W-1:0]      w_s_axi_awaddr    ;
    logic                       w_s_axi_awvalid   ;
    logic                       w_s_axi_awready   ;
    logic [AXI_DATA_W-1:0]      w_s_axi_wdata     ;
    logic [AXI_DATA_W/8-1:0]    w_s_axi_wstrb     ;
    logic                       w_s_axi_wvalid    ;
    logic                       w_s_axi_wready    ;
    logic [1:0]                 w_s_axi_bresp     ;
    logic                       w_s_axi_bvalid    ;
    logic                       w_s_axi_bready    ;
    logic [AXI_ADDR_W-1:0]      w_s_axi_araddr    ;
    logic                       w_s_axi_arvalid   ;
    logic                       w_s_axi_arready   ;
    logic [AXI_DATA_W-1:0]      w_s_axi_rdata     ;
    logic [1:0]                 w_s_axi_rresp     ;
    logic                       w_s_axi_rvalid    ;
    logic                       w_s_axi_rready    ;
    logic [AXI_DATA_W-1:0]      w_REG_RW0_o       ;
    logic [AXI_DATA_W-1:0]      w_REG_RO0_o       ;
    logic [AXI_DATA_W-1:0]      w_REG_WO0_o       ;
    logic [AXI_DATA_W-1:0]      w_REG_W1C0_o      ;

    // clock & reset
    gn_mdl_clock #(
       .P_FREQ_MHZ ( 125.0 )
    ) i_clock (
       .clk ( clk )
    );

    gn_mdl_reset #(
       .P_RELS_TIME ( 100 )
    ) i_reset (
       .reset_n ( reset_n )
    );

    // DUT instance
    gn_axi4l_test_reg_wrap #(
        .AXI_ADDR_W            ( AXI_ADDR_W        )
       ,.AXI_DATA_W            ( AXI_DATA_W        )
    ) i_axi4l_test_reg_wrap(
        .clk                   ( clk               )
       ,.reset_n               ( reset_n           )
       ,.s_axi_awaddr          ( w_s_axi_awaddr    )
       ,.s_axi_awvalid         ( w_s_axi_awvalid   )
       ,.s_axi_awready         ( w_s_axi_awready   )
       ,.s_axi_wdata           ( w_s_axi_wdata     )
       ,.s_axi_wstrb           ( w_s_axi_wstrb     )
       ,.s_axi_wvalid          ( w_s_axi_wvalid    )
       ,.s_axi_wready          ( w_s_axi_wready    )
       ,.s_axi_bresp           ( w_s_axi_bresp     )
       ,.s_axi_bvalid          ( w_s_axi_bvalid    )
       ,.s_axi_bready          ( w_s_axi_bready    )
       ,.s_axi_araddr          ( w_s_axi_araddr    )
       ,.s_axi_arvalid         ( w_s_axi_arvalid   )
       ,.s_axi_arready         ( w_s_axi_arready   )
       ,.s_axi_rdata           ( w_s_axi_rdata     )
       ,.s_axi_rresp           ( w_s_axi_rresp     )
       ,.s_axi_rvalid          ( w_s_axi_rvalid    )
       ,.s_axi_rready          ( w_s_axi_rready    )
       ,.w_REG_RW0_o           ( w_REG_RW0_o       )
       ,.w_REG_RO0_o           ( w_REG_RO0_o       )
       ,.w_REG_WO0_o           ( w_REG_WO0_o       )
       ,.w_REG_W1C0_o          ( w_REG_W1C0_o      )
    );

    // Model instance
    gn_mdl_axi4l_mst #(
        .AXI_ADDR_W            ( AXI_ADDR_W        )
       ,.AXI_DATA_W            ( AXI_DATA_W        )
    ) i_mdl_axi4l_mst(
        .clk                   ( clk               )
       ,.reset_n               ( reset_n           )
       ,.m_axi_awaddr          ( w_s_axi_awaddr    )
       ,.m_axi_awvalid         ( w_s_axi_awvalid   )
       ,.m_axi_awready         ( w_s_axi_awready   )
       ,.m_axi_wdata           ( w_s_axi_wdata     )
       ,.m_axi_wstrb           ( w_s_axi_wstrb     )
       ,.m_axi_wvalid          ( w_s_axi_wvalid    )
       ,.m_axi_wready          ( w_s_axi_wready    )
       ,.m_axi_bresp           ( w_s_axi_bresp     )
       ,.m_axi_bvalid          ( w_s_axi_bvalid    )
       ,.m_axi_bready          ( w_s_axi_bready    )
       ,.m_axi_araddr          ( w_s_axi_araddr    )
       ,.m_axi_arvalid         ( w_s_axi_arvalid   )
       ,.m_axi_arready         ( w_s_axi_arready   )
       ,.m_axi_rdata           ( w_s_axi_rdata     )
       ,.m_axi_rresp           ( w_s_axi_rresp     )
       ,.m_axi_rvalid          ( w_s_axi_rvalid    )
       ,.m_axi_rready          ( w_s_axi_rready    )
    );

    // SVA module instance
    ast_axi4l #(
        .NAME                      ( "M_AXI4L"     )
       ,.AXI_ADDR_W                ( AXI_ADDR_W    )
       ,.AXI_DATA_W                ( AXI_DATA_W    )
       ,.MAX_WAIT_CYCLES           ( 64            )
       ,.EN_CONCURRENT_RD_WR_CHECK ( 1             )
    ) i_ast_axi4l(
        .clk                   ( clk               )
       ,.reset_n               ( reset_n           )
       ,.m_axi_awaddr          ( w_s_axi_awaddr    )
       ,.m_axi_awvalid         ( w_s_axi_awvalid   )
       ,.m_axi_awready         ( w_s_axi_awready   )
       ,.m_axi_wdata           ( w_s_axi_wdata     )
       ,.m_axi_wstrb           ( w_s_axi_wstrb     )
       ,.m_axi_wvalid          ( w_s_axi_wvalid    )
       ,.m_axi_wready          ( w_s_axi_wready    )
       ,.m_axi_bresp           ( w_s_axi_bresp     )
       ,.m_axi_bvalid          ( w_s_axi_bvalid    )
       ,.m_axi_bready          ( w_s_axi_bready    )
       ,.m_axi_araddr          ( w_s_axi_araddr    )
       ,.m_axi_arvalid         ( w_s_axi_arvalid   )
       ,.m_axi_arready         ( w_s_axi_arready   )
       ,.m_axi_rdata           ( w_s_axi_rdata     )
       ,.m_axi_rresp           ( w_s_axi_rresp     )
       ,.m_axi_rvalid          ( w_s_axi_rvalid    )
       ,.m_axi_rready          ( w_s_axi_rready    )
    );

    // test start
    test_scenario i_test_scenario();

    // include task


endmodule

`default_nettype wire