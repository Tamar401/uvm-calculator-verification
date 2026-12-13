//-----------------------------------------------------------------------------
// calc_if - calculator interface + protocol assertions (SVA)
//-----------------------------------------------------------------------------
interface calc_if (input logic clk, input logic rst);

  logic        valid;     // a new operation is presented
  logic [31:0] operand1;
  logic [31:0] operand2;
  logic [1:0]  operator;  // see calc_pkg::oper_e
  logic [31:0] result;    // updated by the DUT on the falling clock edge

  //---------------------------------------------------------------------------
  // Assertions
  //---------------------------------------------------------------------------
  // A1: valid must always be known out of reset
  a_valid_known: assert property (@(posedge clk) disable iff (rst) !$isunknown(valid))
    else $error("[SVA] valid is X/Z");

  // A2: operands and operator must be known whenever valid is high
  a_inputs_known: assert property (@(posedge clk) disable iff (rst)
      valid |-> !$isunknown({operand1, operand2, operator}))
    else $error("[SVA] X/Z on inputs while valid is high");

  // A3: result must never be X/Z out of reset
  a_result_known: assert property (@(posedge clk) disable iff (rst) !$isunknown(result))
    else $error("[SVA] result is X/Z");

  // A4: division by zero must return 0 (spec)
  a_div_by_zero: assert property (@(posedge clk) disable iff (rst)
      (valid && operator == 2'b11 && operand2 == 0) |-> (result == 0))
    else $error("[SVA] division by zero did not return 0");

  // Cover: make sure the division-by-zero scenario was actually exercised
  c_div_by_zero: cover property (@(posedge clk) disable iff (rst)
      valid && operator == 2'b11 && operand2 == 0);

endinterface
