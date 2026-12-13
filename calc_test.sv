//-----------------------------------------------------------------------------
// calc_test - constrained-random traffic followed by directed corner cases
//-----------------------------------------------------------------------------
class calc_test extends calc_base_test;

  `uvm_component_utils(calc_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    calc_rand_seq   rand_seq   = calc_rand_seq  ::type_id::create("rand_seq");
    calc_corner_seq corner_seq = calc_corner_seq::type_id::create("corner_seq");

    phase.raise_objection(this);
    rand_seq.num_items = 200;
    rand_seq.start(env.agt.sqr);
    corner_seq.start(env.agt.sqr);
    #50;   // let the last result reach the scoreboard
    phase.drop_objection(this);
  endtask

endclass
