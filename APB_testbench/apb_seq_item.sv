class seq_item extends uvm_sequence_item;
 
  logic PENABLE;
  logic PSEL;
  rand logic PWRITE;
  rand logic [15:0]PADDR;
  rand logic [15:0]PWDATA;
  logic [15:0] PRDATA;
  logic PERROR;
  logic PREADY;
  bit PRESET;
  
  
  `uvm_object_utils_begin(seq_item)
  `uvm_field_int(PENABLE,UVM_ALL_ON)
  `uvm_field_int(PSEL,UVM_ALL_ON)
  `uvm_field_int(PWRITE,UVM_ALL_ON)
  `uvm_field_int(PADDR,UVM_ALL_ON)
  `uvm_field_int(PWDATA,UVM_ALL_ON)
  `uvm_object_utils_end
  
  
  function new(string name = "seq_item");
    super.new(name);
  endfunction
  
  constraint c1{PADDR inside {[2:128]};
//                 if(PREADY == 1)
//                   PRDATA == 1;
// //                 PWDATA inside {[1:50]};
  }
  
endclass