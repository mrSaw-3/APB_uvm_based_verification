`include "apb_env.sv"

class my_test extends uvm_test;
  my_env env;
  read_seq rd_seq;
  `uvm_component_utils(my_test)
  
  function new(string name  = "my_test", uvm_component parent = null);
    super.new(name,parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    env = my_env :: type_id :: create("env",this);
  endfunction
  
  
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    
    rd_seq = read_seq :: type_id :: create("rd_seq");
    
    phase.raise_objection(this,"objection is raised");
    rd_seq.start(env.agnt.seqr);
    phase.drop_objection(this,"objection is dropped");
  endtask
endclass
