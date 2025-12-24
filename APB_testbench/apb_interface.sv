interface intf(input logic PCLK,PRESET);
  
  logic PENABLE;
  logic PSEL;
  logic PWRITE;
  logic [15:0]PADDR;
  logic [15:0]PWDATA;
  logic [15:0]PRDATA;
  logic PERROR;
  logic PREADY;
  
  clocking driv_cb @(posedge PCLK);
    
    default input #1 output #1;
    
    output PENABLE;
    output PSEL;
    output PWRITE;
    output PADDR;
    output PWDATA;
    input PRDATA;
    input PERROR;
    input PREADY;  
  endclocking
  
  clocking mon_cb @(posedge PCLK);
    
    default input #1 output #1;
    
    input PENABLE;
    input PSEL;
    input PWRITE;
    input PADDR;
    input PWDATA;
    input PRDATA;
    input PERROR;
    input PREADY;
  endclocking
  
  modport dri_m(clocking driv_cb,input PCLK,PRESET);
  modport mon_m(clocking mon_cb, input PCLK,PRESET);
      
  endinterface
      
  