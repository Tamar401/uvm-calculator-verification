//-----------------------------------------------------------------------------
// calc_driver - drives one operation per transaction onto the interface
//-----------------------------------------------------------------------------
class calc_driver extends uvm_driver #(calc_seq_item);

  `uvm_component_utils(calc_driver)

  virtual calc_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual calc_if)::get(this, "", "vif", vif))
      `uvm_fatal("NO_VIF", {"virtual interface must be set for: ", get_full_name(), ".vif"})
  endfunction

  virtual task run_phase(uvm_phase phase);
    // Idle values, then wait for reset release
    vif.valid    <= 1'b0;
    vif.operand1 <= '0;
    vif.operand2 <= '0;
    vif.operator <= '0;
    wait (vif.rst === 1'b0);

    forever begin
      seq_item_port.get_next_item(req);
      drive_item(req);
      seq_item_port.item_done();
    end
  endtask

  // valid is high for exactly one clock cycle per operation
  virtual task drive_item(calc_seq_item item);
    @(posedge vif.clk);
    vif.valid    <= 1'b1;
    vif.operand1 <= item.operand1;
    vif.operand2 <= item.operand2;
    vif.operator <= item.operator;
    `uvm_info("DRV", {"Driving ", item.convert2string()}, UVM_HIGH)
    @(posedge vif.clk);
    vif.valid    <= 1'b0;
  endtask

endclass
