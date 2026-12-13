//-----------------------------------------------------------------------------
// calc_scoreboard
//   Expected: computed by a reference model from the INPUT transaction
//             (the values that were randomized and driven into the DUT).
//   Actual:   the result sampled by the OUTPUT monitor.
//   The two streams are matched in order and compared.
//-----------------------------------------------------------------------------
`uvm_analysis_imp_decl(_in)
`uvm_analysis_imp_decl(_out)

class calc_scoreboard extends uvm_scoreboard;

  `uvm_component_utils(calc_scoreboard)

  uvm_analysis_imp_in  #(calc_seq_item, calc_scoreboard) in_imp;
  uvm_analysis_imp_out #(calc_seq_item, calc_scoreboard) out_imp;

  calc_seq_item exp_q[$];   // expected transactions (with predicted result)
  calc_seq_item act_q[$];   // actual transactions from the DUT
  int unsigned  n_pass, n_fail;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    in_imp  = new("in_imp",  this);
    out_imp = new("out_imp", this);
  endfunction

  // Reference model - follows the calculator specification
  function bit [31:0] predict(calc_seq_item t);
    case (t.operator)
      OP_PLUS:  predict = t.operand1 + t.operand2;
      OP_MINUS: predict = (t.operand2 > t.operand1) ? 32'd0 : t.operand1 - t.operand2;
      OP_MULT:  predict = t.operand1 * t.operand2;
      OP_DIV:   predict = (t.operand2 == 0) ? 32'd0 : t.operand1 / t.operand2;
      default:  predict = 32'd0;
    endcase
  endfunction

  // Input monitor -> build the expected transaction
  function void write_in(calc_seq_item t);
    calc_seq_item exp;
    $cast(exp, t.clone());
    exp.result = predict(t);
    exp_q.push_back(exp);
    check_pairs();
  endfunction

  // Output monitor -> actual transaction
  function void write_out(calc_seq_item t);
    act_q.push_back(t);
    check_pairs();
  endfunction

  // Compare expected vs. actual, in order
  function void check_pairs();
    calc_seq_item exp, act;
    while (exp_q.size() > 0 && act_q.size() > 0) begin
      exp = exp_q.pop_front();
      act = act_q.pop_front();
      if (act.result == exp.result) begin
        n_pass++;
        `uvm_info("SCBD", $sformatf("PASS %s | expected=%0d actual=%0d",
                  exp.convert2string(), exp.result, act.result), UVM_HIGH)
      end
      else begin
        n_fail++;
        `uvm_error("SCBD", $sformatf("MISMATCH %s | expected=%0d actual=%0d",
                   exp.convert2string(), exp.result, act.result))
      end
    end
  endfunction

  function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (exp_q.size() != 0 || act_q.size() != 0)
      `uvm_error("SCBD", $sformatf("Unmatched transactions: expected=%0d actual=%0d",
                 exp_q.size(), act_q.size()))
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("SCBD", $sformatf("Compared %0d transactions: %0d passed, %0d failed",
              n_pass + n_fail, n_pass, n_fail), UVM_NONE)
    if (n_fail == 0 && n_pass > 0)
      `uvm_info("SCBD", "*** TEST PASSED ***", UVM_NONE)
    else
      `uvm_error("SCBD", "*** TEST FAILED ***")
  endfunction

endclass
