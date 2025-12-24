class my_monitor extends uvm_monitor;
  virtual intf vif;
  uvm_analysis_port #(seq_item) item_collect_port;
  seq_item pkt;
  
  `uvm_component_utils(my_monitor)
  
  function new(string name = "my_monitor", uvm_component parent = null);
    super.new(name,parent);
    pkt = new();
    item_collect_port = new("item_collect_port",this);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    if(!uvm_config_db#(virtual intf) :: get(this,"*","vif",vif))begin
      `uvm_fatal(get_type_name(),"[monitor] vif is not set")
    end
  endfunction
  
  task run_phase(uvm_phase phase);
    forever begin
      @(posedge vif.PCLK);
//       wait(vif.monitor_cb.PWRITE || !vif.monitor_cb.PWRITE);
      
//         pkt.PSEL = vif.mon_cb.PSEL;
        pkt.PADDR = vif.mon_cb.PADDR;
      
      if(vif.mon_cb.PWRITE == 1)begin
     pkt.PWRITE = vif.mon_cb.PWRITE;
     pkt.PWDATA = vif.mon_cb.PWDATA;
      @(posedge vif.PCLK);
//     pkt.PENABLE = vif.mon_cb.PENABLE;
   
    
        @(posedge vif.PREADY);
//     pkt.PENABLE = vif.mon_cb.PENABLE;
    pkt.PERROR = vif.mon_cb.PERROR;
  end
        
    else if(vif.mon_cb.PWRITE == 0)begin
    pkt.PWRITE = vif.PWRITE;
      
    @(posedge vif.PCLK);
    pkt.PENABLE = vif.PENABLE ;
    
    
      @(posedge vif.PREADY);
    pkt.PENABLE = vif.PENABLE;
    pkt.PRDATA = vif.PRDATA;
    pkt.PERROR = vif.PERROR;
  end 
      item_collect_port.write(pkt);  
    end
      endtask
endclass
