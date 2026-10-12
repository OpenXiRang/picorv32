// A coprocessor that gives PicoRV32 the A extension (Zalrsc and Zaamo) through its PCPI port.
//
// PCPI carries the instruction and the two source registers but no memory port, so this module has
// one of its own; the wrapper (picorv32a.v) selects between it and the core's. While the core waits
// on PCPI its own memory port is idle, except for the prefetch of the next instruction: the
// coprocessor waits for that to finish (core_mem_valid low) before it starts.
//
//   lr.w   read, and take the reservation
//   sc.w   write if the reservation still stands; rd is 0 on success, 1 otherwise
//   amo*   read, compute, write; rd is the value read
//
// Where the reservation lives is a parameter:
//   LOCAL_RESERVATION = 1  in this module, for a system where this core is the only master
//   LOCAL_RESERVATION = 0  on the bus, for memory shared with other masters: the accesses go out
//                          marked exclusive (mem_excl), and mem_exokay with mem_ready says whether
//                          an exclusive write was performed. An AMO whose write was refused,
//                          because another master wrote the word in between, starts over from the read
//
// A misaligned address is not answered, so the core raises its illegal-instruction trap.
// A local reservation survives an interrupt; a handler that has to break it executes an sc.w.
`default_nettype none
module picorv32_pcpi_atomics #(
    parameter [0:0] LOCAL_RESERVATION = 1
) (
    input  wire        clk,
    input  wire        resetn,

    input  wire        pcpi_valid,
    input  wire [31:0] pcpi_insn,
    input  wire [31:0] pcpi_rs1,
    input  wire [31:0] pcpi_rs2,
    output wire        pcpi_wr,
    output wire [31:0] pcpi_rd,
    output wire        pcpi_wait,
    output wire        pcpi_ready,

    input  wire        core_mem_valid,

    output wire        mem_valid,
    output wire [31:0] mem_addr,
    output wire [31:0] mem_wdata,
    output wire [ 3:0] mem_wstrb,
    output wire        mem_excl,
    input  wire        mem_ready,
    input  wire [31:0] mem_rdata,
    input  wire        mem_exokay
);
  wire [4:0] f5 = pcpi_insn[31:27];
  wire is_lr = f5 == 5'b00010 && pcpi_insn[24:20] == 5'd0;
  wire is_sc = f5 == 5'b00011;
  wire is_amo = f5 == 5'b00001 || f5 == 5'b00000 || f5 == 5'b00100 || f5 == 5'b01100 || f5 == 5'b01000 ||
                f5 == 5'b10000 || f5 == 5'b10100 || f5 == 5'b11000 || f5 == 5'b11100;
  wire hit = pcpi_valid && pcpi_insn[6:0] == 7'b0101111 && pcpi_insn[14:12] == 3'b010 &&
             (is_lr || is_sc || is_amo) && pcpi_rs1[1:0] == 2'b00;

  localparam [2:0] IDLE = 3'd0, RD = 3'd1, GAP = 3'd2, WR = 3'd3, DONE = 3'd4;
  reg [ 2:0] st;
  reg [31:0] old, res;
  reg        rsv_v;
  reg [29:0] rsv_a;

  reg [31:0] calc;
  always @(*) begin
    case (f5)
      5'b00001: calc = pcpi_rs2;
      5'b00000: calc = old + pcpi_rs2;
      5'b00100: calc = old ^ pcpi_rs2;
      5'b01100: calc = old & pcpi_rs2;
      5'b01000: calc = old | pcpi_rs2;
      5'b10000: calc = $signed(old) < $signed(pcpi_rs2) ? old : pcpi_rs2;
      5'b10100: calc = $signed(old) > $signed(pcpi_rs2) ? old : pcpi_rs2;
      5'b11000: calc = old < pcpi_rs2 ? old : pcpi_rs2;
      default:  calc = old > pcpi_rs2 ? old : pcpi_rs2;
    endcase
  end

  wire held = rsv_v && rsv_a == pcpi_rs1[31:2];

  always @(posedge clk) begin
    if (!resetn) begin
      st    <= IDLE;
      rsv_v <= 1'b0;
    end else begin
      case (st)
        IDLE:
        if (hit && !core_mem_valid) begin
          if (is_sc) begin
            // a local reservation that is gone fails the sc.w here, without touching the bus
            res   <= 32'd1;
            rsv_v <= 1'b0;
            st    <= (LOCAL_RESERVATION && !held) ? DONE : WR;
          end else st <= RD;
        end
        RD:
        if (mem_ready) begin
          old <= mem_rdata;
          res <= mem_rdata;
          if (is_lr) begin
            rsv_v <= 1'b1;
            rsv_a <= pcpi_rs1[31:2];
          end
          st <= is_lr ? DONE : GAP;
        end
        GAP: st <= WR;
        WR:
        if (mem_ready) begin
          if (is_sc) begin
            res <= {31'h0, !(LOCAL_RESERVATION || mem_exokay)};
            st  <= DONE;
          end else st <= (LOCAL_RESERVATION || mem_exokay) ? DONE : IDLE;
        end
        default: st <= IDLE;
      endcase
    end
  end

  wire bus = st == RD || st == WR;
  assign mem_valid  = bus;
  assign mem_addr   = pcpi_rs1;
  assign mem_wdata  = is_sc ? pcpi_rs2 : calc;
  assign mem_wstrb  = st == WR ? 4'hf : 4'h0;
  assign mem_excl   = bus;

  assign pcpi_wait  = hit && st != DONE;
  assign pcpi_ready = st == DONE;
  assign pcpi_wr    = st == DONE;
  assign pcpi_rd    = is_amo ? old : res;
endmodule
`default_nettype wire
