`include "apb_agent.sv"
`include "apb_scoreboard.sv"
`include "apb_subscriber.sv"

class my_env extends uvm_env;
  my_agent agnt;
  my_scoreboard sb;
  func_cov fc;
  `uvm_component_utils(my_env)
  
  function new(string name = "my_env", uvm_component parent = null);
    super.new(name,parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    agnt = my_agent :: type_id :: create("agnt",this);
    sb = my_scoreboard :: type_id :: create("sb",this);
    fc = func_cov::type_id::create("fc", this);
  endfunction
  
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agnt.mon.item_collect_port.connect(sb.item_collected_export);
    agnt.mon.item_collect_port.connect(fc.analysis_export);
  endfunction
  
endclass

  
