// ------------------------------------------------------------
// File    : axi4l_reg_access_test.sv
// Author  : jin820
// Created : 2026-01-01
// Updated :
// History:
// 2026-01-01  Initial version
// ------------------------------------------------------------

`timescale 1ns/1ps
`default_nettype none

// axi4l_reg_access_test.sv
// - AXI4-Lite register block functional tests
// - Uses task-based AXI4-Lite master model
//
// Required:
// - axi4l_write(addr, data, strb, max_wait)
// - axi4l_read(addr, data, resp, max_wait)
// - reset_n available in this scope (or via tb_ref.svh)
//
// Result tag:
// - [TEST] RESULT=PASS / FAIL

module test_scenario;

    // ------------------------------------------------------------
    // Include your common references / tasks
    // ------------------------------------------------------------
    `include "tb_ref.svh"                   // adjust if your env uses different name/path
    `include "gn_mdl_axi4l_mst_tasks.svh"   // if tasks are included this way in your env

    // ------------------------------------------------------------
    // User settings (EDIT THESE)
    // ------------------------------------------------------------
    localparam logic [31:0] ADDR_REG_RW0   = 32'h0000_0000;
    localparam logic [31:0] ADDR_REG_RO0   = 32'h0000_0004;
    localparam logic [31:0] ADDR_REG_WO0   = 32'h0000_0008;
    localparam logic [31:0] ADDR_REG_W1C0  = 32'h0000_000C;

    // Optional: define expected reset values (EDIT if needed)
    localparam logic [31:0] RESET_REG_RW0  = 32'h0000_0000;
    localparam logic [31:0] RESET_REG_RO0  = 32'h0000_0001;
    localparam logic [31:0] RESET_REG_WO0  = 32'h0000_0000;
    localparam logic [31:0] RESET_REG_W1C0 = 32'hFFFF_FFFF; // example; adjust

    // Undefined address for SLVERR test (choose an unmapped offset)
    localparam logic [31:0] ADDR_UNDEF     = 32'h0000_0FFC;

    // ------------------------------------------------------------
    // Constants
    // ------------------------------------------------------------
    localparam logic [3:0] STRB_ALL  = 4'hF;
    localparam logic [3:0] STRB_LSB  = 4'h1;  // lower byte only

    localparam logic [1:0] OKAY   = 2'b00;
    localparam logic [1:0] SLVERR = 2'b10;

    // ------------------------------------------------------------
    // Small helpers
    // ------------------------------------------------------------
    int err_count;

    task automatic check_okay(input logic [1:0] resp, input string what);
        begin
            if (resp !== OKAY) begin
                $error("[TEST] RESULT=FAIL %s resp=%0b (expected OKAY)", what, resp);
                err_count++;
            end
        end
    endtask

    task automatic check_slverr(input logic [1:0] resp, input string what);
        begin
            if (resp !== SLVERR) begin
                $error("[TEST] RESULT=FAIL %s resp=%0b (expected SLVERR)", what, resp);
                err_count++;
            end
        end
    endtask

    task automatic check_eq32(input logic [31:0] exp, input logic [31:0] act, input string what);
        begin
            if (act !== exp) begin
                $error("[TEST] RESULT=FAIL %s exp=0x%08h act=0x%08h", what, exp, act);
                err_count++;
            end
        end
    endtask

    // ------------------------------------------------------------
    // Main test
    // ------------------------------------------------------------
    logic [31:0] rd;
    logic [1:0]  resp;
    logic [31:0] ro_before;
    logic [31:0] w1c_before;
    logic [31:0] w1c_after;
    logic [31:0] w1c_mask;
    logic [31:0] w1c_exp;
    logic [31:0] exp_w1c;

    initial begin
        err_count = 0;

        $display("# === START axi4l_reg_access_test");

        // Ensure reset released (you already fixed task-side wait, but keep scenario stable too)
        wait (reset_n === 1'b1);
        @(posedge clk);

        // ============================================================
        // 0) Reset value read (smoke)
        // ============================================================
        read(ADDR_REG_RW0, rd, resp, 0);
        log_rd("RW0 reset", ADDR_REG_RW0, rd, resp);
        check_okay(resp, "RD RESET RW0");
        log_chk("RW0 reset value", RESET_REG_RW0, rd);
        check_eq32(RESET_REG_RW0, rd, "RW0 reset value");

        read(ADDR_REG_RO0, rd, resp, 0);
        log_rd("RO0 reset", ADDR_REG_RO0, rd, resp);
        check_okay(resp, "RD RESET RO0");
        log_chk("RO0 reset value", RESET_REG_RO0, rd);
        check_eq32(RESET_REG_RO0, rd, "RO0 reset value");

        // ============================================================
        // 1) RW: write -> readback
        // ============================================================
        log_wr("RW0 write", ADDR_REG_RW0, 32'hA5A5_0001, STRB_ALL);
        write(ADDR_REG_RW0, 32'hA5A5_0001, STRB_ALL, 0);
        // BRESP check is inside mst task or do separate if your task returns resp
        read(ADDR_REG_RW0, rd, resp, 0);
        log_rd("RW0 readback", ADDR_REG_RW0, rd, resp);
        check_okay(resp, "RD RW0 readback");
        log_chk("RW0 readback", 32'hA5A5_0001, rd);
        check_eq32(32'hA5A5_0001, rd, "RW0 write/readback");

        // ============================================================
        // 2) WSTRB partial write (lower byte only)
        //    - Start from known value
        //    - Update only [7:0]
        // ============================================================
        log_wr("RW0 init", ADDR_REG_RW0, 32'h1122_3344, STRB_ALL);
        write(ADDR_REG_RW0, 32'h1122_3344, STRB_ALL, 0);
        log_wr("RW0 WSTRB LSB", ADDR_REG_RW0, 32'h0000_00EE, STRB_LSB);
        write(ADDR_REG_RW0, 32'h0000_00EE, STRB_LSB, 0);

        read(ADDR_REG_RW0, rd, resp, 0);
        log_rd("RW0 after WSTRB", ADDR_REG_RW0, rd, resp);
        check_okay(resp, "RD RW0 after WSTRB");
        // Expected: upper bytes stay 11 22 33, LSB becomes EE
        log_chk("RW0 WSTRB", 32'h1122_33EE, rd);
        check_eq32(32'h1122_33EE, rd, "RW0 WSTRB lower-byte update");

        // ============================================================
        // 3) RO: write ignored
        // ============================================================
        read(ADDR_REG_RO0, rd, resp, 0);
        log_rd("RO0 before", ADDR_REG_RO0, rd, resp);
        check_okay(resp, "RD RO0 before write");
        ro_before = rd;

        log_wr("RO0 write attempt", ADDR_REG_RO0, 32'hDEAD_BEEF, STRB_ALL);
        write(ADDR_REG_RO0, 32'hDEAD_BEEF, STRB_ALL, 0);

        read(ADDR_REG_RO0, rd, resp, 0);
        log_rd("RO0 after", ADDR_REG_RO0, rd, resp);
        check_okay(resp, "RD RO0 after write");
        log_chk("RO0 ignored", ro_before, rd);
        check_eq32(ro_before, rd, "RO0 write ignored");

        // ============================================================
        // 4) WO: read returns 0 (core spec)
        // ============================================================
        log_wr("WO0 write", ADDR_REG_WO0, 32'hCAFEBABE, STRB_ALL);
        write(ADDR_REG_WO0, 32'hCAFEBABE, STRB_ALL, 0);
        read(ADDR_REG_WO0, rd, resp, 0);
        log_rd("WO0 read", ADDR_REG_WO0, rd, resp);
        check_okay(resp, "RD WO0");
        log_chk("WO0 read=0", 32'h0000_0000, rd);
        check_eq32(32'h0000_0000, rd, "WO0 read must be 0");

        // ============================================================
        // 5) W1C: writing 1 clears corresponding bits
        // ============================================================

        w1c_mask = 32'h8000_00FF;

        // read initial
        read(ADDR_REG_W1C0, rd, resp, 0);
        log_rd("W1C0 initial", ADDR_REG_W1C0, rd, resp);
        check_okay(resp, "RD W1C0 initial");
        w1c_before = rd;
        
        // write-one-to-clear mask
        log_wr("W1C0 clear mask", ADDR_REG_W1C0, w1c_mask, STRB_ALL);
        write(ADDR_REG_W1C0, 32'h8000_00FF, STRB_ALL, 0);
        
        // read back
        read(ADDR_REG_W1C0, rd, resp, 0);
        log_rd("W1C0 after", ADDR_REG_W1C0, rd, resp);
        check_okay(resp, "RD W1C0 after clear");
        w1c_after = rd;
        

        // expected: cleared bits forced to 0, others unchanged
        w1c_exp = w1c_before & ~w1c_mask;
        $display("[DBG] W1C before=0x%08h mask=0x%08h exp=0x%08h act=0x%08h",
                  w1c_before, w1c_mask, w1c_exp, w1c_after);
        log_chk("W1C0 clear", w1c_exp, w1c_after);
        check_eq32(w1c_exp, w1c_after, "W1C0 clear (initial-based)");

        // ============================================================
        // 6) Undefined address -> SLVERR
        // ============================================================
        read(ADDR_UNDEF, rd, resp, 0);
        log_rd("UNDEF read", ADDR_UNDEF, rd, resp);
        check_slverr(resp, "RD undefined addr");

        write(ADDR_UNDEF, 32'h1234_5678, STRB_ALL, 0);
        // BRESP is not returned by this mst task version; if you want strict,
        // extend axi4l_write to output bresp and check SLVERR here.

        // ------------------------------------------------------------
        // Final result
        // ------------------------------------------------------------
        if (err_count == 0) begin
            $display("[TEST] RESULT=PASS");
        end else begin
            $display("[TEST] RESULT=FAIL (errors=%0d)", err_count);
        end

        $display("# === DONE axi4l_reg_access_test");
        $finish;
    end

endmodule
