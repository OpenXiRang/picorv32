// PicoRV32 with the A extension: the upstream core, unmodified, with picorv32_pcpi_atomics on its PCPI
// port and one memory port out. The port is the core's native one plus two signals for a bus that
// arbitrates exclusive accesses (mem_excl, mem_exokay); with LOCAL_RESERVATION = 1 tie mem_exokay off.
//
// The core's remaining parameters keep upstream's names and meaning. ENABLE_PCPI is on by construction;
// a further coprocessor can be chained on the pcpi_* ports of this module.
`default_nettype none
module picorv32a #(
    parameter [ 0:0] LOCAL_RESERVATION = 1,
    parameter [ 0:0] ENABLE_COUNTERS = 1,
    parameter [ 0:0] ENABLE_COUNTERS64 = 1,
    parameter [ 0:0] ENABLE_REGS_16_31 = 1,
    parameter [ 0:0] ENABLE_REGS_DUALPORT = 1,
    parameter [ 0:0] TWO_STAGE_SHIFT = 1,
    parameter [ 0:0] BARREL_SHIFTER = 0,
    parameter [ 0:0] TWO_CYCLE_COMPARE = 0,
    parameter [ 0:0] TWO_CYCLE_ALU = 0,
    parameter [ 0:0] COMPRESSED_ISA = 0,
    parameter [ 0:0] CATCH_MISALIGN = 1,
    parameter [ 0:0] CATCH_ILLINSN = 1,
    parameter [ 0:0] ENABLE_MUL = 0,
    parameter [ 0:0] ENABLE_FAST_MUL = 0,
    parameter [ 0:0] ENABLE_DIV = 0,
    parameter [ 0:0] ENABLE_IRQ = 0,
    parameter [ 0:0] ENABLE_IRQ_QREGS = 1,
    parameter [ 0:0] ENABLE_IRQ_TIMER = 1,
    parameter [31:0] MASKED_IRQ = 32'h0000_0000,
    parameter [31:0] LATCHED_IRQ = 32'hffff_ffff,
    parameter [31:0] PROGADDR_RESET = 32'h0000_0000,
    parameter [31:0] PROGADDR_IRQ = 32'h0000_0010,
    parameter [31:0] STACKADDR = 32'hffff_ffff
) (
    input  wire        clk,
    input  wire        resetn,
    output wire        trap,

    output wire        mem_valid,
    output wire        mem_instr,
    input  wire        mem_ready,
    output wire [31:0] mem_addr,
    output wire [31:0] mem_wdata,
    output wire [ 3:0] mem_wstrb,
    input  wire [31:0] mem_rdata,
    output wire        mem_excl,
    input  wire        mem_exokay,

    output wire        pcpi_valid,
    output wire [31:0] pcpi_insn,
    output wire [31:0] pcpi_rs1,
    output wire [31:0] pcpi_rs2,
    input  wire        pcpi_wr,
    input  wire [31:0] pcpi_rd,
    input  wire        pcpi_wait,
    input  wire        pcpi_ready,

    input  wire [31:0] irq,
    output wire [31:0] eoi
);
  wire        c_valid, c_instr;
  wire [31:0] c_addr, c_wdata;
  wire [ 3:0] c_wstrb;
  wire        a_valid, a_wr, a_wait, a_ready;
  wire [31:0] a_addr, a_wdata, a_rd;
  wire [ 3:0] a_wstrb;

  picorv32 #(
      .ENABLE_COUNTERS     (ENABLE_COUNTERS),
      .ENABLE_COUNTERS64   (ENABLE_COUNTERS64),
      .ENABLE_REGS_16_31   (ENABLE_REGS_16_31),
      .ENABLE_REGS_DUALPORT(ENABLE_REGS_DUALPORT),
      .TWO_STAGE_SHIFT     (TWO_STAGE_SHIFT),
      .BARREL_SHIFTER      (BARREL_SHIFTER),
      .TWO_CYCLE_COMPARE   (TWO_CYCLE_COMPARE),
      .TWO_CYCLE_ALU       (TWO_CYCLE_ALU),
      .COMPRESSED_ISA      (COMPRESSED_ISA),
      .CATCH_MISALIGN      (CATCH_MISALIGN),
      .CATCH_ILLINSN       (CATCH_ILLINSN),
      .ENABLE_PCPI         (1'b1),
      .ENABLE_MUL          (ENABLE_MUL),
      .ENABLE_FAST_MUL     (ENABLE_FAST_MUL),
      .ENABLE_DIV          (ENABLE_DIV),
      .ENABLE_IRQ          (ENABLE_IRQ),
      .ENABLE_IRQ_QREGS    (ENABLE_IRQ_QREGS),
      .ENABLE_IRQ_TIMER    (ENABLE_IRQ_TIMER),
      .MASKED_IRQ          (MASKED_IRQ),
      .LATCHED_IRQ         (LATCHED_IRQ),
      .PROGADDR_RESET      (PROGADDR_RESET),
      .PROGADDR_IRQ        (PROGADDR_IRQ),
      .STACKADDR           (STACKADDR)
  ) core (
      .clk         (clk),
      .resetn      (resetn),
      .trap        (trap),
      .mem_valid   (c_valid),
      .mem_instr   (c_instr),
      .mem_ready   (mem_ready && !a_valid),
      .mem_addr    (c_addr),
      .mem_wdata   (c_wdata),
      .mem_wstrb   (c_wstrb),
      .mem_rdata   (mem_rdata),
      .mem_la_read (),
      .mem_la_write(),
      .mem_la_addr (),
      .mem_la_wdata(),
      .mem_la_wstrb(),
      .pcpi_valid  (pcpi_valid),
      .pcpi_insn   (pcpi_insn),
      .pcpi_rs1    (pcpi_rs1),
      .pcpi_rs2    (pcpi_rs2),
      .pcpi_wr     (a_wr || pcpi_wr),
      .pcpi_rd     (a_ready ? a_rd : pcpi_rd),
      .pcpi_wait   (a_wait || pcpi_wait),
      .pcpi_ready  (a_ready || pcpi_ready),
      .irq         (irq),
      .eoi         (eoi),
      .trace_valid (),
      .trace_data  ()
  );

  picorv32_pcpi_atomics #(
      .LOCAL_RESERVATION(LOCAL_RESERVATION)
  ) atomics (
      .clk           (clk),
      .resetn        (resetn),
      .pcpi_valid    (pcpi_valid),
      .pcpi_insn     (pcpi_insn),
      .pcpi_rs1      (pcpi_rs1),
      .pcpi_rs2      (pcpi_rs2),
      .pcpi_wr       (a_wr),
      .pcpi_rd       (a_rd),
      .pcpi_wait     (a_wait),
      .pcpi_ready    (a_ready),
      .core_mem_valid(c_valid),
      .mem_valid     (a_valid),
      .mem_addr      (a_addr),
      .mem_wdata     (a_wdata),
      .mem_wstrb     (a_wstrb),
      .mem_excl      (mem_excl),
      .mem_ready     (mem_ready && a_valid),
      .mem_rdata     (mem_rdata),
      .mem_exokay    (mem_exokay)
  );

  assign mem_valid = a_valid || c_valid;
  assign mem_instr = !a_valid && c_instr;
  assign mem_addr  = a_valid ? a_addr : c_addr;
  assign mem_wdata = a_valid ? a_wdata : c_wdata;
  assign mem_wstrb = a_valid ? a_wstrb : c_wstrb;
endmodule
`default_nettype wire
