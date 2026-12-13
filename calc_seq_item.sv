//-----------------------------------------------------------------------------
// calc_seq_item - one calculator operation
//-----------------------------------------------------------------------------
import uvm_pkg::*;
import calc_pkg::*;

class calc_seq_item extends uvm_sequence_item;

  rand bit [31:0] operand1;
  rand bit [31:0] operand2;
  rand oper_e     operator;
  bit      [31:0] result;   // actual DUT result (filled by the output monitor)

  `uvm_object_utils_begin(calc_seq_item)
    `uvm_field_int (operand1,         UVM_ALL_ON)
    `uvm_field_int (operand2,         UVM_ALL_ON)
    `uvm_field_enum(oper_e, operator, UVM_ALL_ON)
    `uvm_field_int (result,           UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "calc_seq_item");
    super.new(name);
  endfunction

  // Operand distribution: hit zero, one, small, large and max values
  constraint operand1_dist_c {
    operand1 dist { 0 := 5, 1 := 5, [2:100] := 40, [101:32'hFFFF_FFFE] := 40, 32'hFFFF_FFFF := 10 };
  }
  constraint operand2_dist_c {
    operand2 dist { 0 := 5, 1 := 5, [2:100] := 40, [101:32'hFFFF_FFFE] := 40, 32'hFFFF_FFFF := 10 };
  }

  // Legal-traffic defaults (soft): the corner-case sequence overrides them
  constraint div_zero_c { soft !(operator == OP_DIV   && operand2 == 0); }
  constraint no_neg_c   { soft !(operator == OP_MINUS && operand2 > operand1); }

  virtual function string convert2string();
    return $sformatf("%s A=%0d B=%0d", operator.name(), operand1, operand2);
  endfunction

endclass
