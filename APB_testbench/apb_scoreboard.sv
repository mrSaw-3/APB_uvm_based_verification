class my_scoreboard  extends uvm_scoreboard;
  
  `uvm_component_utils(my_scoreboard);
  
  uvm_analysis_imp#(seq_item,my_scoreboard) item_collected_export;
  
  bit [15:0] memArray[256];
  
  function new(string name = "my_scoreboard",uvm_component parent = null);
    super.new(name,parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    item_collected_export = new("item_collected_export",this);
    
//     foreach(memArray[i])
//       memArray[i] = 16'h00;
  endfunction
  
   function void write(seq_item pkt);
//      $disp
    
     if(pkt.PWRITE == 1)begin
     
      memArray[pkt.PADDR] = pkt.PWDATA;
    end
    
     if(pkt.PWRITE == 0)begin
      if(memArray[pkt.PADDR] == pkt.PRDATA)begin  //compare
        
`uvm_info(get_type_name(),$sformatf("comparison matched : expected data=%0h actual_data=%0h,PADDR=%0h",memArray[pkt.PADDR],pkt.PRDATA,pkt.PADDR),UVM_LOW);
      end
        else 
          `uvm_error(get_type_name(),$sformatf("comparison mismatched : expected data=%0h actual_data=%0h,PADDR=%0h",memArray[pkt.PADDR],pkt.PRDATA,pkt.PADDR));
      end
      
   endfunction
  
endclass