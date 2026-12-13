//-----------------------------------------------------------------------------
// calc_agent - driver + sequencer (active) and input/output monitors
//-----------------------------------------------------------------------------
class calc_agent extends uvm_agent;

  `uvm_component_utils(calc_agent)

  calc_driver      drv;
  calc_sequencer   sqr;
  calc_in_monitor  in_mon;
  calc_out_monitor out_mon;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    in_mon  = calc_in_monitor ::type_id::create("in_mon",  this);
    out_mon = calc_out_monitor::type_id::create("out_mon", this);
    if (get_is_active() == UVM_ACTIVE) begin
      drv = calc_driver   ::type_id::create("drv", this);
      sqr = calc_sequencer::type_id::create("sqr", this);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (get_is_active() == UVM_ACTIVE)
      drv.seq_item_port.connect(sqr.seq_item_export);
  endfunction

endclass
