module APB_dummy (
    input   bit   PCLK,
    input   bit   PRESET,
    input   logic PENABLE,
    input   logic PSEL,
    input   logic PWRITE,
    input   logic [15:0] PADDR,
    input   logic [15:0] PWDATA,
    output  logic [15:0] PRDATA,
    output  logic PERROR,
    output  logic PREADY
);
 

logic [15:0] memArray[256];
logic PREADY_NEXT;

// This code reports every active bus cycle to the console.
initial begin : cycle_reporting
    int clocks;
    for (int i = 0; i < 1024; i++) begin
        memArray[i] = 16'b0;
    end
    PREADY_NEXT = 0;
    PREADY = 0;
    PERROR = 1'b0;
    forever @(posedge PCLK) begin
        clocks++;
        PREADY <= 1'b0;
        if (PRESET) begin
            $display("Detected reset!\n\n");
        end else begin
            // Handle second cycle of the phase.
            if (PSEL && PENABLE && PWRITE && PREADY_NEXT) begin // it's a write
                $display("--------\nAPB write at clocks %0d/%0d, time=%0d:",
                    clocks-1, clocks, $time);
                $display("  A='h%h, D='h%h, ERROR='h%h", PADDR, PWDATA, PERROR);
                // PADDR = 1 is a read_only shadow register of PADDR = 0
                if (PADDR == 1 || PADDR == 0) begin
                    if (PADDR == 0) begin
                        $display("Detected write to WO register!\n");
                      memArray[0] <= PWDATA;
                      memArray[1] <= (PWDATA ^ 16'hFFFF); //complement 
                    end
                    if (PADDR == 1) begin
                        $display("Detected write to RO register!\n");
                        PERROR = 1'b1;
                    end
                end else begin
                    memArray[PADDR] <= PWDATA;
                end
                PREADY_NEXT <= 1'b0;
                PREADY <= 1'b1;
            end else if (PSEL && PENABLE && !PWRITE && PREADY_NEXT) begin // it's a read
                // second clock of read, report it
                $display("--------\nAPB read at clocks %0d/%0d, time=%0d:",
                    clocks-1, clocks, $time);
                $display("  A='h%h, D='h%h, ERROR='h%h", PADDR, memArray[PADDR], PERROR);
                // PADDR = 1 is a read_only shadow register of PADDR = 0
                if (PADDR == 1 || PADDR == 0) begin
                    if (PADDR == 1) begin
                        $display("Detected read to RO register!\n");
                        PRDATA <= memArray[1];
                    end
                    if (PADDR == 0) begin
                        $display("Detected read to WO register!\n");
                        PERROR = 1'b1;
                        PRDATA <= $urandom;
                    end
                end else begin
                    PRDATA <= memArray[PADDR];
                end
                PREADY_NEXT <= 1'b0;
                PREADY <= 1'b1;
            end

            // Handle first cycle of the transfer.
            if (PSEL && !PENABLE) begin
                PREADY_NEXT<= $urandom_range(0,1);
            end

            // Handle wait cycle of the transfer.
            if (PSEL && PENABLE && !PREADY_NEXT) begin
                PREADY_NEXT<= $urandom_range(0,1);
            end

            // Handle error condition (only for illustration purpose)
            if ((PADDR > 128) && PSEL && PENABLE && PREADY_NEXT) begin
                PERROR = 1'b1;
            end else begin
                PERROR = 1'b0;
            end

            // Handle the registers (to test RAL methods)
            // Assume we have 2 registers at addresses 0 to 1.
            //if ((PADDR < 2) && PSEL && PENABLE && PREADY_NEXT) begin
                //$display("Detected regsiter operation!\n");
            //end else begin
                //$display("Detected memory operation!\n");
            //end
        end // reset
    end
end : cycle_reporting

endmodule : APB_dummy





/*
class apb_driver extends uvm_driver #(apb_seq_item);
  `uvm_component_utils(apb_driver)
  virtual intf vif;
 
  
  function new(string name = "apb_driver",uvm_component parent = null);
    super.new(name,parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
   
    if(!uvm_config_db #(virtual intf)::get(this," ","vif",vif))begin
      `uvm_error("build phase","vif is not set at uvm top");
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
    
    vif.driver_cb.PENABLE <= 0;
    vif.driver_cb.PSEL <= 0;
    vif.driver_cb.PWRITE <= 0;
    vif.driver_cb.PADDR <= 0;
    vif.driver_cb.PWDATA <= 0;
   
    repeat(2) @(posedge vif.PCLK);
 `uvm_info("reset_dut","reset_dut method ended",UVM_LOW);
 endtask
   
task drive();
   // req.print();
    vif.driver_cb.PSEL <= 0;
    vif.driver_cb.PENABLE <= 0;
    @(posedge vif.PCLK);
        
    vif.driver_cb.PSEL <= 1'b1;
    vif.driver_cb.PADDR <= req.PADDR;

//write 
  if(req.PWRITE == 1'b1)begin
    vif.driver_cb.PWRITE <= 1'b1;
    vif.driver_cb.PWDATA <= req.PWDATA;
      @(posedge vif.PCLK);
    vif.driver_cb.PENABLE <= 1'b1;
    
  
    
      `uvm_info("DRV", $sformatf("WRITE: PADDR:%0d, PWDATA:%0d PRDATA=%0d PERROR=%0d", req.PADDR,req.PWDATA,req.PRDATA,req.PERROR), UVM_NONE);
   
    @(negedge vif.PREADY);
    vif.driver_cb.PENABLE <= 1'b0;
     req.PERROR = vif.driver_cb.PERROR;
   end
 
  //read
  else if(req.PWRITE == 1'b0)begin
    vif.driver_cb.PWRITE <= 1'b0;
    @(posedge vif.PCLK);
    vif.driver_cb.PENABLE <= 1'b1;
    

    @(negedge vif.PREADY);
    vif.driver_cb.PENABLE <= 1'b0;
    req.PRDATA = vif.driver_cb.PRDATA;
    req.PERROR = vif.driver_cb.PERROR;
   
    `uvm_info("DRV", $sformatf("READ: PADDR:%0d, PWDATA:%0d PRDATA=%0d PERROR=%0d", req.PADDR,req.PWDATA,
       req.PRDATA,req.PERROR), UVM_NONE);
   
    
    
   end 
    endtask
  
endclass

*/

/*

class apb_monitor extends uvm_monitor;
  `uvm_component_utils(apb_monitor)
  
  uvm_analysis_port #(apb_seq_item) mon2scb_port;
  virtual intf vif;
  apb_seq_item mon_item;
 
  function new(string name = "apb_monitor",uvm_component parent = null);
    super.new(name,parent);
    mon_item = new();
   
  endfunction
  
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
     mon2scb_port = new("mon2scb_port",this);
    
    if(!uvm_config_db #(virtual intf)::get(this," ","vif",vif))begin
      `uvm_error("build phase","vif is not set at uvm top");
    end
  endfunction
  
task run_phase(uvm_phase phase);
    forever begin
      @(posedge vif.PCLK);
//       wait(vif.monitor_cb.PWRITE || !vif.monitor_cb.PWRITE);
      
        mon_item.PSEL = vif.monitor_cb.PSEL;
        mon_item.PADDR = vif.monitor_cb.PADDR;
      
  if(vif.monitor_cb.PWRITE)begin
     mon_item.PWRITE = vif.monitor_cb.PWRITE;
     mon_item.PWDATA = vif.monitor_cb.PWDATA;
      @(posedge vif.PCLK);
    mon_item.PENABLE = vif.monitor_cb.PENABLE;
   
    
   @(negedge vif.monitor_cb.PREADY);
    mon_item.PENABLE = vif.monitor_cb.PENABLE;
    mon_item.PERROR = vif.monitor_cb.PERROR;
  end
        
  else if(!vif.monitor_cb.PWRITE)begin
    mon_item.PWRITE = vif.monitor_cb.PWRITE;
    @(posedge vif.PCLK);
    mon_item.PENABLE = vif.monitor_cb.PENABLE ;
    
    
    @(negedge vif.monitor_cb.PREADY);
    mon_item.PENABLE = vif.monitor_cb.PENABLE;
    mon_item.PRDATA = vif.monitor_cb.PRDATA;
    mon_item.PERROR = vif.monitor_cb.PERROR;
  end 
      mon2scb_port.write(mon_item);  
    end
      endtask
  
endclass

*/

