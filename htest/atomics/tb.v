// Testbench for picorv32a: a memory, and the bus side of exclusive accesses (a reservation, and the
// means to refuse one exclusive write as another master's write in between would). LOCAL is the
// core's LOCAL_RESERVATION. The program is htest/atomics/test.S; see it for the three registers.
`timescale 1ns / 1ps
module tb;
  parameter LOCAL = 1;

  reg clk = 0, resetn = 0;
  always #5 clk = ~clk;

  wire        mem_valid, mem_instr, mem_excl, trap;
  wire [31:0] mem_addr, mem_wdata;
  wire [ 3:0] mem_wstrb;
  reg         mem_ready = 0;
  reg  [31:0] mem_rdata;
  reg         mem_exokay = 0;

  picorv32a #(
      .LOCAL_RESERVATION(LOCAL),
      .COMPRESSED_ISA   (1),
      .ENABLE_MUL       (1),
      .ENABLE_DIV       (1)
  ) dut (
      .clk       (clk),
      .resetn    (resetn),
      .trap      (trap),
      .mem_valid (mem_valid),
      .mem_instr (mem_instr),
      .mem_ready (mem_ready),
      .mem_addr  (mem_addr),
      .mem_wdata (mem_wdata),
      .mem_wstrb (mem_wstrb),
      .mem_rdata (mem_rdata),
      .mem_excl  (mem_excl),
      .mem_exokay(mem_exokay),
      .pcpi_valid(),
      .pcpi_insn (),
      .pcpi_rs1  (),
      .pcpi_rs2  (),
      .pcpi_wr   (1'b0),
      .pcpi_rd   (32'h0),
      .pcpi_wait (1'b0),
      .pcpi_ready(1'b0),
      .irq       (32'h0),
      .eoi       ()
  );

  reg [31:0] ram[0:4095];
  reg [1023:0] hex;
  initial begin
    if (!$value$plusargs("hex=%s", hex)) begin
      $display("FAIL no +hex=");
      $finish;
    end
    $readmemh(hex, ram);
    repeat (4) @(posedge clk);
    resetn <= 1;
  end

  reg        rsv_v = 0, spoil = 0;
  reg [29:0] rsv_a;
  reg [31:0] refused = 0, result = 0;
  wire       io = mem_addr[31:28] == 4'h1;
  wire       wr = |mem_wstrb;
  // an exclusive write goes through if the reservation stands and nobody spoils it
  wire       grant = !mem_excl || !wr || LOCAL != 0 || (rsv_v && rsv_a == mem_addr[31:2] && !spoil);
  integer    k;

  always @(posedge clk) begin
    mem_ready  <= 0;
    mem_exokay <= 0;
    if (mem_valid && !mem_ready) begin
      mem_ready <= 1;
      if (io) begin
        mem_rdata <= mem_addr[3:2] == 2'd2 ? refused : mem_addr[3:2] == 2'd3 ? (LOCAL == 0) : 32'h0;
        if (wr && mem_addr[3:2] == 2'd0) result <= mem_wdata;
        if (wr && mem_addr[3:2] == 2'd1) spoil <= 1;
      end else begin
        mem_rdata <= ram[mem_addr[13:2]];
        if (wr && grant) begin
          for (k = 0; k < 4; k = k + 1) if (mem_wstrb[k]) ram[mem_addr[13:2]][k*8+:8] <= mem_wdata[k*8+:8];
          if (rsv_a == mem_addr[31:2]) rsv_v <= 0;
        end
        if (mem_excl && wr) begin
          mem_exokay <= grant;
          if (!grant) begin
            refused <= refused + 1;
            spoil   <= 0;
            rsv_v   <= 0;
          end
        end
        if (mem_excl && !wr) begin
          rsv_v <= 1;
          rsv_a <= mem_addr[31:2];
        end
      end
    end
  end

  // pass: the program reports 1, then the misaligned AMO traps
  integer n = 0;
  always @(posedge clk) begin
    n <= n + 1;
    if (trap) begin
      if (result == 1) $display("PASS %0d cycles", n);
      else $display("FAIL result %0d: check %0d", result, result >> 1);
      $finish;
    end
    if (result > 1) begin
      $display("FAIL check %0d", result >> 1);
      $finish;
    end
    if (n > 200000) begin
      $display("FAIL timeout, result %0d", result);
      $finish;
    end
  end
endmodule
