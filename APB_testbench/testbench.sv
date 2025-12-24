`include "apb_interface.sv"
// `include "apb_test.sv"
`include "wr_rd_test.sv"
//  `include "apb_wr_test.sv"
// `include "apb_rd_test.sv"

module tb_top;
 bit PCLK;
 bit   PRESET;
 intf vif(PCLK,PRESET); 
  
 
  
always #5  PCLK = ~PCLK;
  
  initial begin
    PRESET = 1;
    #10 PRESET = 0;
  end
  
  APB_dummy DUT(.PCLK(vif.PCLK),
                .PRESET(vif.PRESET),
                .PENABLE(vif.PENABLE),
                .PSEL(vif.PSEL),
                .PWRITE(vif.PWRITE),
                .PADDR(vif.PADDR),
                .PWDATA(vif.PWDATA),
                .PRDATA(vif.PRDATA),
                .PERROR(vif.PERROR),
                .PREADY(vif.PREADY));
  
  initial begin
    uvm_config_db#(virtual intf)::set(uvm_root::get(),"*","vif",vif);
    $dumpfile("dump.vcd"); 
    $dumpvars;
  end
  
  initial begin
      run_test("my_test");
    
    #100000;
    $finish;
  end
  
endmodule