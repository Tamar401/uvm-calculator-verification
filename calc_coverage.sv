//-----------------------------------------------------------------------------
// calc_coverage - functional coverage of the stimulus seen by the input monitor
//-----------------------------------------------------------------------------
class calc_coverage extends uvm_subscriber #(calc_seq_item);

  `uvm_component_utils(calc_coverage)

  calc_seq_item tr;

  covergroup calc_cg;
    option.per_instance = 1;

    cp_op: coverpoint tr.operator;

    cp_a: coverpoint tr.operand1 {
      bins zero  = {0};
      bins one   = {1};
      bins small_vals = {[2:100]};
      bins large_vals = {[101:32'hFFFF_FFFE]};
      bins max   = {32'hFFFF_FFFF};
    }

    cp_b: coverpoint tr.operand2 {
      bins zero  = {0};
      bins one   = {1};
      bins small_vals = {[2:100]};
      bins large_vals = {[101:32'hFFFF_FFFE]};
      bins max   = {32'hFFFF_FFFF};
    }

    // Every operation with every class of second operand (incl. divide by zero)
    cx_op_b: cross cp_op, cp_b;

    // Spec corner cases
    cp_minus_underflow: coverpoint (tr.operator == OP_MINUS && tr.operand2 > tr.operand1) {
      bins hit = {1};
    }
    cp_div_by_zero: coverpoint (tr.operator == OP_DIV && tr.operand2 == 0) {
      bins hit = {1};
    }
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    calc_cg = new();
  endfunction

  function void write(calc_seq_item t);
    tr = t;
    calc_cg.sample();
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("COV", $sformatf("Functional coverage: %0.2f%%", calc_cg.get_inst_coverage()), UVM_NONE)
    `uvm_info("COV", $sformatf("op %0.1f | a %0.1f | b %0.1f | op x b %0.1f | underflow %0.1f | div0 %0.1f", calc_cg.cp_op.get_inst_coverage(), calc_cg.cp_a.get_inst_coverage(), calc_cg.cp_b.get_inst_coverage(), calc_cg.cx_op_b.get_inst_coverage(), calc_cg.cp_minus_underflow.get_inst_coverage(), calc_cg.cp_div_by_zero.get_inst_coverage()), UVM_NONE)
  endfunction

endclass
