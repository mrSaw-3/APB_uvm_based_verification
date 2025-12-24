`include "apb_env.sv"

class my_test extends uvm_test;
  my_env env;
  write_seq wr_seq;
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
    
    wr_seq = write_seq :: type_id :: create("wr_seq");
    
    phase.raise_objection(this,"objection is raised");
    wr_seq.start(env.agnt.seqr);
    phase.drop_objection(this,"objection is dropped");
  endtask
endclass
