//-----------------------------------------------------------------------------
// testbench - top module: clock, reset, interface, DUT and UVM start
//-----------------------------------------------------------------------------
import uvm_pkg::*;
`include "uvm_macros.svh"

`include "calc_pkg.sv"
`include "calc_if.sv"
`include "calc_seq_item.sv"
`include "calc_sequencer.sv"
`include "calc_sequence.sv"
`include "calc_driver.sv"
`include "calc_monitor.sv"
`include "calc_agent.sv"
`include "calc_scoreboard.sv"
`include "calc_coverage.sv"
`include "calc_env.sv"
`include "calc_base_test.sv"
`include "calc_test.sv"

module testbench;

  bit clk;
  bit rst;

  always #5 clk = ~clk;

  calc_if vif (clk, rst);

  Calculator dut (
    .clk      (vif.clk),
    .rst      (vif.rst),
    .valid    (vif.valid),
    .operand1 (vif.operand1),
    .operand2 (vif.operand2),
    .operator (oper_e'(vif.operator)),
    .result   (vif.result)
  );

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, dut);   // waveforms of the DUT ports and internals

    rst = 1;
    uvm_config_db#(virtual calc_if)::set(null, "*", "vif", vif);

    fork
      #20 rst = 0;
      run_test("calc_test");
    join
  end

endmodule
