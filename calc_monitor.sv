//-----------------------------------------------------------------------------
// Monitors
//   calc_in_monitor  - samples the operation that entered the DUT (stimulus)
//   calc_out_monitor - samples the result produced by the DUT (actual)
//
// Timing: the DUT latches the result on the falling edge while valid is high,
// so at the rising edge that closes the transaction both the inputs and the
// result are stable.
//-----------------------------------------------------------------------------
class calc_in_monitor extends uvm_monitor;

  `uvm_component_utils(calc_in_monitor)

  virtual calc_if vif;
  uvm_analysis_port #(calc_seq_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual calc_if)::get(this, "", "vif", vif))
      `uvm_fatal("NO_VIF", {"virtual interface must be set for: ", get_full_name(), ".vif"})
  endfunction

  virtual task run_phase(uvm_phase phase);
    forever begin
      @(posedge vif.clk);
      if (vif.rst === 1'b0 && vif.valid === 1'b1) begin
        calc_seq_item tr = calc_seq_item::type_id::create("in_tr");
        tr.operand1 = vif.operand1;
        tr.operand2 = vif.operand2;
        tr.operator = oper_e'(vif.operator);   // explicit cast: logic[1:0] -> enum
        `uvm_info("IN_MON", {"Input  ", tr.convert2string()}, UVM_HIGH)
        ap.write(tr);
      end
    end
  endtask

endclass

//-----------------------------------------------------------------------------
class calc_out_monitor extends uvm_monitor;

  `uvm_component_utils(calc_out_monitor)

  virtual calc_if vif;
  uvm_analysis_port #(calc_seq_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual calc_if)::get(this, "", "vif", vif))
      `uvm_fatal("NO_VIF", {"virtual interface must be set for: ", get_full_name(), ".vif"})
  endfunction

  virtual task run_phase(uvm_phase phase);
    forever begin
      @(posedge vif.clk);
      if (vif.rst === 1'b0 && vif.valid === 1'b1) begin
        calc_seq_item tr = calc_seq_item::type_id::create("out_tr");
        tr.result = vif.result;
        `uvm_info("OUT_MON", $sformatf("Output R=%0d", tr.result), UVM_HIGH)
        ap.write(tr);
      end
    end
  endtask

endclass
