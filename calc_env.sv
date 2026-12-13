//-----------------------------------------------------------------------------
// calc_env - agent, scoreboard and coverage
//-----------------------------------------------------------------------------
class calc_env extends uvm_env;

  `uvm_component_utils(calc_env)

  calc_agent      agt;
  calc_scoreboard sb;
  calc_coverage   cov;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agt = calc_agent     ::type_id::create("agt", this);
    sb  = calc_scoreboard::type_id::create("sb",  this);
    cov = calc_coverage  ::type_id::create("cov", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agt.in_mon.ap.connect(sb.in_imp);          // expected path
    agt.out_mon.ap.connect(sb.out_imp);        // actual path
    agt.in_mon.ap.connect(cov.analysis_export); // coverage on stimulus
  endfunction

endclass
