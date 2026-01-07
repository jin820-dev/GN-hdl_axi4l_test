// ------------------------------------------------------------
// File    : sample_test.sv
// Author  : jin820
// Created : 2026-01-01
// Updated :
// History:
// 2026-01-01  Initial version
// ------------------------------------------------------------

`timescale 1ns/1ps
`default_nettype none

module test_scenario ();

    // show testname
    string TEST_NAME;
    initial begin
        if (!$value$plusargs("SCENARIO=%s", TEST_NAME)) begin
            TEST_NAME = "scn_basic"; // default
        end
        $display("INFO: SCENARIO = %s", TEST_NAME);
    end

    // include signal assign
    `include "tb_ref.svh"

    localparam logic [31:0] ADDR_REG_RW0     = 32'h0000_0000;
    localparam logic [31:0] ADDR_REG_RO0     = 32'h0000_0004;
    localparam logic [31:0] ADDR_REG_WO0     = 32'h0000_0008;
    localparam logic [31:0] ADDR_REG_W1C0    = 32'h0000_000C;

    logic [31:0] rd;
    logic [1:0]  resp;

    // test start
    initial begin

        $display("=== START %s", TEST_NAME);

        read(ADDR_REG_RW0, rd, resp, 0);
        $display("# RD RW0 = 0x%08x resp=%0b", rd, resp);

        // write
        write(ADDR_REG_RW0, 32'hA5A5_0001, 4'hF, 0);

        // readback
        read(ADDR_REG_RW0, rd, resp, 0);
        if (rd !== 32'hA5A5_0001) begin
            $error("[TEST] RESULT=FAIL RW0 readback mismatch exp=0x%08x act=0x%08x", 32'hA5A5_0001, rd);
        end else begin
            $display("[TEST] RESULT=PASS");
        end

        $display("=== DONE %s", TEST_NAME);
        $finish;
    end

endmodule

`default_nettype wire
