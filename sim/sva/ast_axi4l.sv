// ------------------------------------------------------------
// File    : ast_axi4l.sv
// Author  : jin820
// Created : 2026-01-06
// Updated :
// History:
// 2026-01-06  Initial version
// ------------------------------------------------------------

module ast_axi4l #(
    parameter string NAME   = "M_AXI4L"
   ,parameter AXI_DATA_W    = 32
   ,parameter AXI_ADDR_W    = 32
    // Optional knobs (can be overridden from compile or instance)
   ,parameter bit    EN_CONCURRENT_RD_WR_CHECK = 0   // 1: forbid AR & AW overlap
   ,parameter int    MAX_WAIT_CYCLES           = 0   // 0: no limit, >0: bounded wait
)(
     input logic                    clk
    ,input logic                    reset_n
    ,input logic [AXI_ADDR_W-1:0]   m_axi_awaddr
    ,input logic                    m_axi_awvalid
    ,input logic                    m_axi_awready
    ,input logic [AXI_DATA_W-1:0]   m_axi_wdata
    ,input logic [AXI_DATA_W/8-1:0] m_axi_wstrb
    ,input logic                    m_axi_wvalid
    ,input logic                    m_axi_wready
    ,input logic [1:0]              m_axi_bresp
    ,input logic                    m_axi_bvalid
    ,input logic                    m_axi_bready
    ,input logic [AXI_ADDR_W-1:0]   m_axi_araddr
    ,input logic                    m_axi_arvalid
    ,input logic                    m_axi_arready
    ,input logic [AXI_DATA_W-1:0]   m_axi_rdata
    ,input logic [1:0]              m_axi_rresp
    ,input logic                    m_axi_rvalid
    ,input logic                    m_axi_rready
);

    initial begin
        $display("[%0t][%s] AXI4-Lite assertions active", $time, NAME);
        $display("[%0t][%s] MAX_WAIT_CYCLES=%0d, EN_CONCURRENT_RD_WR_CHECK=%0d",
                 $time, NAME, MAX_WAIT_CYCLES, EN_CONCURRENT_RD_WR_CHECK);
    end

    // include property
    `include "ast_axi4l.svh"
    `include "ast_util.svh"

    // --------------------------------------------------------
    // Local message helper
    // --------------------------------------------------------
    function automatic string ast_tag(input string msg);
        return { "[", NAME, "][AXI4L] ", msg };
    endfunction
    `define AST_ERROR(MSG) $error("%s", ast_tag(MSG))
    `define AST_WARN(MSG)  $warning("%s", ast_tag(MSG))

    // --------------------------------------------------------
    // Assertions: VALID hold
    // --------------------------------------------------------
    ast_awvalid_hold: assert property (@(posedge clk) p_awvalid_hold)
        else `AST_ERROR("AWVALID deasserted before AWREADY");

    ast_wvalid_hold:  assert property (@(posedge clk) p_wvalid_hold)
        else `AST_ERROR("WVALID deasserted before WREADY");

    ast_arvalid_hold: assert property (@(posedge clk) p_arvalid_hold)
        else `AST_ERROR("ARVALID deasserted before ARREADY");

    ast_bvalid_hold:  assert property (@(posedge clk) p_bvalid_hold)
        else `AST_ERROR("BVALID deasserted before BREADY");

    ast_rvalid_hold:  assert property (@(posedge clk) p_rvalid_hold)
        else `AST_ERROR("RVALID deasserted before RREADY");

    // --------------------------------------------------------
    // Assertions: stability while waiting
    // --------------------------------------------------------
    ast_awaddr_stable: assert property (@(posedge clk) p_awaddr_stable_while_wait)
        else `AST_ERROR("AWADDR changed while AWVALID && !AWREADY");

    ast_araddr_stable: assert property (@(posedge clk) p_araddr_stable_while_wait)
        else `AST_ERROR("ARADDR changed while ARVALID && !ARREADY");

    ast_wpayload_stable: assert property (@(posedge clk) p_wdata_wstrb_stable_while_wait)
        else `AST_ERROR("WDATA/WSTRB changed while WVALID && !WREADY");

    ast_bresp_stable: assert property (@(posedge clk) p_bresp_stable_while_wait)
        else `AST_ERROR("BRESP changed while BVALID && !BREADY");

    ast_rpayload_stable: assert property (@(posedge clk) p_rresp_rdata_stable_while_wait)
        else `AST_ERROR("RRESP/RDATA changed while RVALID && !RREADY");

    // --------------------------------------------------------
    // Assertions: X/Z hygiene
    // --------------------------------------------------------
    ast_awvalid_not_x: assert property (@(posedge clk) p_awvalid_not_x)
        else `AST_ERROR("AWVALID is X/Z");
    ast_wvalid_not_x:  assert property (@(posedge clk) p_wvalid_not_x)
        else `AST_ERROR("WVALID is X/Z");
    ast_arvalid_not_x: assert property (@(posedge clk) p_arvalid_not_x)
        else `AST_ERROR("ARVALID is X/Z");
    ast_bvalid_not_x:  assert property (@(posedge clk) p_bvalid_not_x)
        else `AST_ERROR("BVALID is X/Z");
    ast_rvalid_not_x:  assert property (@(posedge clk) p_rvalid_not_x)
        else `AST_ERROR("RVALID is X/Z");

    // Payload X-checks are WARN by default (keep “loud” but not too fatal)
    ast_awaddr_not_x: assert property (@(posedge clk) p_awaddr_not_x_when_awvalid)
        else `AST_WARN("AWADDR contains X while AWVALID");

    ast_araddr_not_x: assert property (@(posedge clk) p_araddr_not_x_when_arvalid)
        else `AST_WARN("ARADDR contains X while ARVALID");

    ast_wpayload_not_x: assert property (@(posedge clk) p_wpayload_not_x_when_wvalid)
        else `AST_WARN("WDATA/WSTRB contains X while WVALID");

    ast_bresp_not_x: assert property (@(posedge clk) p_bresp_not_x_when_bvalid)
        else `AST_WARN("BRESP unknown while BVALID");

    ast_rresp_not_x: assert property (@(posedge clk) p_rresp_not_x_when_rvalid)
        else `AST_WARN("RRESP unknown while RVALID");

    // --------------------------------------------------------
    // Optional: bounded wait
    // --------------------------------------------------------
    generate
        if (MAX_WAIT_CYCLES > 0) begin : g_wait
            ast_aw_wait: assert property (@(posedge clk) p_aw_handshake_within_n(MAX_WAIT_CYCLES))
                else `AST_ERROR("AW channel stalled beyond MAX_WAIT_CYCLES");

            ast_w_wait:  assert property (@(posedge clk) p_w_handshake_within_n(MAX_WAIT_CYCLES))
                else `AST_ERROR("W channel stalled beyond MAX_WAIT_CYCLES");

            ast_ar_wait: assert property (@(posedge clk) p_ar_handshake_within_n(MAX_WAIT_CYCLES))
                else `AST_ERROR("AR channel stalled beyond MAX_WAIT_CYCLES");

            ast_b_wait:  assert property (@(posedge clk) p_b_handshake_within_n(MAX_WAIT_CYCLES))
                else `AST_ERROR("B channel stalled beyond MAX_WAIT_CYCLES");

            ast_r_wait:  assert property (@(posedge clk) p_r_handshake_within_n(MAX_WAIT_CYCLES))
                else `AST_ERROR("R channel stalled beyond MAX_WAIT_CYCLES");
        end
    endgenerate

    // --------------------------------------------------------
    // Optional policy: forbid concurrent AR/AW
    // --------------------------------------------------------
    generate
        if (EN_CONCURRENT_RD_WR_CHECK) begin : g_no_conc
            ast_no_conc: assert property (@(posedge clk) p_no_concurrent_ar_aw)
                else `AST_ERROR("Concurrent AWVALID and ARVALID (policy forbid)");
        end
    endgenerate

    ////assertion fail test for debug
    //ast_force_fail: assert property (
    //    p_force_fail ( clk )
    //)
    //else begin
    //    $error("FORCED FAIL");
    //    fail_next = 1'b1;
    //end

    // --------------------------------------------------------
    // Covers (handy to see TB actually hit channels)
    // --------------------------------------------------------
    cov_aw: cover property (@(posedge clk) p_cov_aw_hs);
    cov_w : cover property (@(posedge clk) p_cov_w_hs );
    cov_ar: cover property (@(posedge clk) p_cov_ar_hs);
    cov_b : cover property (@(posedge clk) p_cov_b_hs );
    cov_r : cover property (@(posedge clk) p_cov_r_hs );

    `undef AST_ERROR
    `undef AST_WARN

endmodule
