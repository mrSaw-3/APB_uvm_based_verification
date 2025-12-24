class my_driver extends uvm_driver#(seq_item);
  
  virtual intf vif;
  
  `uvm_component_utils(my_driver)
  
  function new(string name = "my_driver", uvm_component parent = null);
    super.new(name,parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    if(!uvm_config_db#(virtual intf):: get(this,"","vif",vif))begin
      `uvm_fatal(get_type_name(),"driver not set at the top level")
    end
  endfunction
  
  task run_phase(uvm_phase phase);
    reset_dut();
    @(posedge vif.PCLK);
  
  forever begin
    @(posedge vif.PCLK);
    seq_item_port.get_next_item(req);
    drive();
    seq_item_port.item_done();
  end
endtask
  
  task reset_dut();
  `uvm_info("reset_dut","reset_dut method started",UVM_LOW);
    
    vif.driv_cb.PENABLE <= 0;
    vif.driv_cb.PSEL <= 0;
    vif.driv_cb.PWRITE <= 0;
    vif.driv_cb.PADDR <= 0;
    vif.driv_cb.PWDATA <= 0;
   
    repeat(2) @(posedge vif.PCLK);
 `uvm_info("reset_dut","reset_dut method ended",UVM_LOW);
 endtask
   
task drive();
   // req.print();
    vif.PSEL <= 0;
    vif.PENABLE <= 0;
  @(posedge vif.PCLK);
        
    vif.PSEL <= 1'b1;
    vif.PADDR <= req.PADDR;

//write 
  if(req.PWRITE == 1'b1)begin
    vif.PWRITE <= 1'b1;
    vif.PWDATA <= req.PWDATA;
    @(posedge vif.PCLK);
    vif.PENABLE <= 1'b1;
    
  
    
    `uvm_info("DRV", $sformatf("WRITE: PADDR:%h, PWDATA:%h PRDATA=%h PERROR=%h", req.PADDR,req.PWDATA,vif.PRDATA,vif.PERROR), UVM_NONE);
   
    @(posedge vif.PREADY);
    vif.PENABLE <= 1'b0;
     req.PERROR = vif.PERROR;
    
      if(vif.PERROR)begin
      `uvm_error("WDRIVER",$sformatf("write operation UNSUCCESSFUL"));
      end 
    else begin
      `uvm_info("WDRIVER",$sformatf("write operation SUCCESSFUL"),UVM_LOW);
    end
    
   end
 
  //read
  else if(req.PWRITE == 1'b0)begin
    vif.PWRITE <= 1'b0;
    @(posedge vif.PCLK);
    vif.PENABLE <= 1'b1;
    

    @(posedge vif.PREADY);
    vif.PENABLE <= 1'b0;
    req.PRDATA = vif.PRDATA;
    req.PERROR = vif.PERROR;
    
    if(vif.PERROR)begin
      `uvm_error("WDRIVER",$sformatf("Read operation UNSUCCESSFUL"));
      end 
    else begin
      `uvm_info("WDRIVER",$sformatf("Read operation SUCCESSFUL"),UVM_LOW);
    end
   
    `uvm_info("DRV", $sformatf("READ: PADDR:%0h, PWDATA:%0h PRDATA=%0h PERROR=%0h", req.PADDR,req.PWDATA,
       vif.PRDATA,vif.PERROR), UVM_NONE);
  end
endtask
  
  
endclass
  
  
  
  
  
  
  
  
  
  
  
  
  
  
 /*task run_phase(uvm_phase phase);
    forever begin
      if(req.reset)begin
        req.PADDR <= 0;
        req.PWRITE <= 0;
        req.PSEL <= 0;
        req.PENABLE <= 0;
        req.PWDATA <= 0;
        @(posedge vif.PCLK)
        
      seq_item_port.get_next_item(req);
      req.PSEL = 1;
      req.PENABLE = 0;
        if(req.PWRITE == 1)begin
          vif.PWRITE = req.PWRITE;
          vif.PADDR = req.PADDR;
          vif.PSEL = req.PSEL;
          vif.PWDATA = req.PWDATA;
          vif.PENABLE = req.PENABLE;
        @(posedge vif.PCLK)
          vif.PENABLE = 1;
          
          if(!vif.PREADY)begin
            `uvm_info(get_type_name(),$sformatf("ready signal is low"),UVM_LOW)
          
            if(vif.PERROR)
              `uvm_info("WDRIVER",$sformatf("write operation UNSUCCESSFUL"),UVM_LOW)
            else
              `uvm_info("WDRIVER",$sformatf("write operation SUCCESSFUL"),UVM_LOW)
              end
            else begin
              @(posedge vif.PCLK);
              vif.PENABLE = 0;
              vif.PSEL = 0; 
            end
         if(req.PWRITE == 0)begin
        `uvm_info("WDRIVER",$sformatf("Driving Read Transaction: PRESET =%0d, PSEL =%0d, PWRITE =%0d, PENABLE =%0d, ADDR =%0d", req.PRESET,req.PSEL,req.PWRITE,req.PENABLE,req.PADDR),UVM_LOW)
        vif.PWRITE = req.PWRITE;
        vif.PSEL = req.PSEL;
        vif.PADDR = req.PADDR;
          
          @(posedge vif.PCLK)
        vif.PENABLE = req.PENABLE;
        
          //wait for ready signal
          while(!vif.PREADY) begin
            @(posedge vif.PCLK); 
            `uvm_info("WDRIVER",$sformatf("Ready signal is not high"),UVM_LOW)
            end
           
          if(vif.PERROR)
            `uvm_info("WDRIVER",$sformatf("read operation UNSUCCESSFUL"),UVM_LOW)
          else
            `uvm_info("WDRIVER",$sformatf("read operation SUCCESSFUL"),UVM_LOW)
          
           @(posedge vif.PCLK);
          vif.PENABLE = 0;
          vif.PSEL = 0;   
        end      
          
          
      
      seq_item_port.item_done();
    end
    
  
  
          endtask
          endclass
          */
  
  

     /* task run_phase(uvm_phase phase);
    
    seq_item req;
    req = seq_item :: type_id :: create("req");
    forever begin
    
     wait(vif.PRESET);
      
          
    //ideal
    req.PENABLE = 0;
    req.PSEL = 0;
      
    
     `uvm_info("WDRIVER",$sformatf("Driving Write Transaction: PRESET =%0d , PSEL =%0d, PWRITE =%0d, PENABLE =%0d, ADDR =%0d,PWDATA =%0d ",req.PRESET,req.PSEL,req.PWRITE,req.PENABLE,req.PADDR,req.PWDATA),UVM_LOW)
      
      @(posedge vif.PCLK);
    seq_item_port.get_next_item(req);
      
      if(req.PWRITE == 1)begin
        vif.PSEL = req.PSEL;
        vif.PADDR = req.PADDR;
        vif.PWDATA = req.PWDATA;
                
        @(posedge vif.PCLK);
        vif.PENABLE <= req.PENABLE;
        vif.PREADY = 1;
        while(!vif.PREADY)begin
          @(posedge vif.PCLK);
          `uvm_info("WDRIVER",$sformatf("Wating for ready signal"),UVM_LOW)
        end
        
         if(vif.PERROR)
            `uvm_info("WDRIVER",$sformatf("write operation UNSUCCESSFUL"),UVM_LOW)
          else
            `uvm_info("WDRIVER",$sformatf("write operation SUCCESSFUL"),UVM_LOW)
      
         @(posedge vif.PCLK);
         vif.PENABLE = 0;
         vif.PSEL = 0;
      end
      
      if(req.PWRITE == 0)begin
        `uvm_info("WDRIVER",$sformatf("Driving Read Transaction: PRESET =%0d, PSEL =%0d, PWRITE =%0d, PENABLE =%0d, ADDR =%0d", req.PRESET,req.PSEL,req.PWRITE,req.PENABLE,req.PADDR),UVM_LOW)
        vif.PWRITE = req.PWRITE;
        vif.PSEL = req.PSEL;
        vif.PADDR = req.PADDR;
          
          @(posedge vif.PCLK)
        vif.PENABLE = req.PENABLE;
        
          //wait for ready signal
          while(!vif.PREADY) begin
            @(posedge vif.PCLK); 
            `uvm_info("WDRIVER",$sformatf("Ready signal is not high"),UVM_LOW)
            end
           
          if(vif.PERROR)
            `uvm_info("WDRIVER",$sformatf("read operation UNSUCCESSFUL"),UVM_LOW)
          else
            `uvm_info("WDRIVER",$sformatf("read operation SUCCESSFUL"),UVM_LOW)
          
           @(posedge vif.PCLK);
          vif.PENABLE = 0;
          vif.PSEL = 0;   
        end
        
      seq_item_port.item_done();
      `uvm_info("WDRIVER",$sformatf("Transaction Done"),UVM_LOW)
    end
    endtask
    */
      
      
    
// endclass

      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      

//       if(vif.PREADY == 1)begin
//         req.PREADY = vif.PREADY;
//         @(posedge vif.PCLK);
        
//         if(req.PWRITE == 1)begin
//           vif.PWRITE <= req.PWRITE;
//          vif.PWDATA <= req.PWDATA;
//          req.PERROR = vif.PERROR;
//         @(posedge vif.PCLK);
//         end
        
//         if(req.PWRITE == 0)begin
//           vif.PWRITE <= req.PWRITE;
//           req.PRDATA = vif.PRDATA;
//           req.PERROR = vif.PERROR;
//           @(posedge vif.PCLK);
//         end
//       end
       
//     seq_item_port.item_done();
//     end
//   endtask
  
// //   task reset();
    
// //     vif.PENABLE <= 0;
// //     vif.PSEL <= 0;
// //     vif.PWRITE <= 0;
// //     vif.PADDR <= 0;
// //     vif.PWDATA <= 0;
    
// //     @(posedge vif.PCLK);
// //   endtask
  
// //   task setup(seq_item req);
// //    @(posedge vif.PCLK);
// //     req.PENABLE = 0;
// //     req.PSEL = 1;
// //     vif.PADDR <= req.PADDR;
// //     vif.PWDATA = req.PWDATA;
    
// //     @(posedge vif.PCLK);
// //   endtask
  
// //   task access(seq_item req);
    
// //     vif.PENABLE = 1;
// //     vif.PSEL = 1;
// //     vif.PADDR <= req.PADDR;
    
    
// //     if(vif.PREADY)begin
// //       @(posedge vif.PCLK);
// //       vif.PWRITE =1;
// //       if(vif.PWRITE ==1)begin
// //         vif.PWDATA = req.PWDATA;
// //         req.PERROR = vif.PERROR;
// //         @(posedge vif.PCLK);
// //       end
// //       vif.PWRITE = 0;
// //       if(vif.PWRITE == 0)begin
// //         req.PRDATA = vif.PRDATA;
// //         req.PERROR = vif.PERROR;
// //         @(posedge vif.PCLK);
// //       end
// //      end
// // //     @(posedge vif.PCLK);

// // //     @(posedge vif.PCLK);
// //     else if(!vif.PREADY)begin
       
// //     // PENABLE and PSEL = 0 for next transaction to take place
// //       vif.PENABLE <= 0;
// //       vif.PSEL <= 0;
// //       @(posedge vif.PCLK);
// //      end
// //     @(posedge vif.PCLK);
// //   endtask
  


  
  