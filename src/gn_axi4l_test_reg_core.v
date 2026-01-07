// Auto-generated: register core (from CSV)
// Module: gn_axi4l_test_reg_core
// Rules:
// - Register names in CSV are expected like 'REG_*'
// - Internal registers: r_REG_*
// - External reference outputs: w_REG_*_o
// - WRITE logic: one always block per register (no case)
// - READ logic: case allowed (combinational)
// - Verilog-2001

module gn_axi4l_test_reg_core #(
    parameter integer AXI_ADDR_W = 32,
    parameter integer AXI_DATA_W = 32
)(
    input  wire                     clk,
    input  wire                     reset_n,
    input  wire                     wr_en,
    input  wire [AXI_ADDR_W-1:0]    wr_addr,
    input  wire [AXI_DATA_W-1:0]    wr_data,
    input  wire [AXI_DATA_W-1:0]    wr_mask,
    output reg                      wr_hit,
    input  wire                     rd_en,
    input  wire [AXI_ADDR_W-1:0]    rd_addr,
    output reg  [AXI_DATA_W-1:0]    rd_data,
    output reg                      rd_hit,
    output wire [AXI_DATA_W-1:0]    w_REG_RW0_o,
    output wire [AXI_DATA_W-1:0]    w_REG_RO0_o,
    output wire [AXI_DATA_W-1:0]    w_REG_WO0_o,
    output wire [AXI_DATA_W-1:0]    w_REG_W1C0_o
);

    // REG_RW0 @0x0000 [RW] reset=32'h00000000
    //   - ENABLE[0]: Enable block
    //   - RSVD[31:1]: Reserved
    // REG_RO0 @0x0004 [RO] reset=32'h00000001
    //   - READY[0]: Ready status
    //   - BUSY[1]: Busy status
    //   - RSVD[31:2]: Reserved
    // REG_WO0 @0x0008 [WO] reset=32'h00000000
    //   - DATA[31:0]: Write-only TX data
    // REG_W1C0 @0x000C [W1C] reset=32'h00000000
    //   - IRQ_CLR[7:0]: Write-1-to-clear interrupt bits
    //   - RSVD[31:8]: Reserved

    localparam [AXI_ADDR_W-1:0] ADDR_REG_RW0 = 0;
    localparam [AXI_ADDR_W-1:0] ADDR_REG_RO0 = 4;
    localparam [AXI_ADDR_W-1:0] ADDR_REG_WO0 = 8;
    localparam [AXI_ADDR_W-1:0] ADDR_REG_W1C0 = 12;

    // Registers
    reg [AXI_DATA_W-1:0] r_REG_RW0;
    reg [AXI_DATA_W-1:0] r_REG_RO0;
    reg [AXI_DATA_W-1:0] r_REG_WO0;
    reg [AXI_DATA_W-1:0] r_REG_W1C0;

    // Reference outputs
    assign w_REG_RW0_o = r_REG_RW0;
    assign w_REG_RO0_o = r_REG_RO0;
    assign w_REG_WO0_o = r_REG_WO0;
    assign w_REG_W1C0_o = r_REG_W1C0;

    // REG_RW0 (RW)
    always @(posedge clk) begin
        if (!reset_n) begin
            r_REG_RW0 <= 32'h00000000;
        end else begin
            if (wr_en && (wr_addr == ADDR_REG_RW0)) begin
                r_REG_RW0 <= (r_REG_RW0 & ~wr_mask) | (wr_data & wr_mask);
            end
        end
    end

    // REG_RO0 (RO)
    always @(posedge clk) begin
        if (!reset_n) begin
            r_REG_RO0 <= 32'h00000001;
        end else begin
            // RO: no write update
        end
    end

    // REG_WO0 (WO)
    always @(posedge clk) begin
        if (!reset_n) begin
            r_REG_WO0 <= 32'h00000000;
        end else begin
            if (wr_en && (wr_addr == ADDR_REG_WO0)) begin
                r_REG_WO0 <= (r_REG_WO0 & ~wr_mask) | (wr_data & wr_mask);
            end
        end
    end

    // REG_W1C0 (W1C)
    always @(posedge clk) begin
        if (!reset_n) begin
            r_REG_W1C0 <= 32'h00000000;
        end else begin
            if (wr_en && (wr_addr == ADDR_REG_W1C0)) begin
                r_REG_W1C0 <= r_REG_W1C0 & ~(wr_data & wr_mask);
            end
        end
    end


    // Read mux (combinational)
    always @(*) begin
        rd_data = {AXI_DATA_W{1'b0}};
        case (rd_addr)
            ADDR_REG_RW0: rd_data = r_REG_RW0;
            ADDR_REG_RO0: rd_data = r_REG_RO0;
            ADDR_REG_WO0: rd_data = {AXI_DATA_W{1'b0}};
            ADDR_REG_W1C0: rd_data = r_REG_W1C0;
            default: rd_data = {AXI_DATA_W{1'b0}};
        endcase
    end

    // Hit decode (combinational)
    always @(*) begin
        wr_hit = 1'b0;
        case (wr_addr)
            ADDR_REG_RW0: wr_hit = 1'b1;
            ADDR_REG_RO0: wr_hit = 1'b1;
            ADDR_REG_WO0: wr_hit = 1'b1;
            ADDR_REG_W1C0: wr_hit = 1'b1;
            default: wr_hit = 1'b0;
        endcase
    end

    always @(*) begin
        rd_hit = 1'b0;
        case (rd_addr)
            ADDR_REG_RW0: rd_hit = 1'b1;
            ADDR_REG_RO0: rd_hit = 1'b1;
            ADDR_REG_WO0: rd_hit = 1'b1;
            ADDR_REG_W1C0: rd_hit = 1'b1;
            default: rd_hit = 1'b0;
        endcase
    end

endmodule
