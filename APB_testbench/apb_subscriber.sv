class func_cov extends uvm_subscriber#(seq_item);
  `uvm_component_utils(func_cov)
  
  logic PWRITE;
  logic [15:0] PADDR;
  logic [15:0] PWDATA;
  logic [15:0] PRDATA;
  
  covergroup cg;
    cp1 : coverpoint PWRITE{
      bins wr = {0,1};
    }
    
    cp2 : coverpoint PADDR{
      bins a0[4] = {[0:28]};
      bins a1[4] = {[29:50]};
      bins a2[4] = {[51:88]};
      bins a3[4] = {[89:102]};
      bins a4[4] = {[103:127]};
      
//       bins a0[10] = {[0:8192]};
//       bins a1[10] = {[8193 : 16385]};
//       bins a2[10] = {[16385 :24578]};
//       bins a3[10] = {[24579 : 32771]};
//       bins a4[10] = {[32772 : 40963]};
//       bins a5[10] = {[40964 : 49156]};
//       bins a6[10] = {[49157 : 57349]};
      //       bins a7[10] = {[57350 : 65535]};
    }
    
    cp3 : coverpoint PWDATA{
      bins wd0[10] = {[0:8192]};
      bins wd1[10] = {[8193 : 16385]};
      bins wd2[10] = {[16385 :24578]};
      bins wd3[10] = {[24579 : 32771]};
      bins wd4[10] = {[32772 : 40963]};
      bins wd5[10] = {[40964 : 49156]};
      bins wd6[10] = {[49157 : 57349]};
      bins wd7[10] = {[57350 : 65535]};
    }
    
    cp4 : coverpoint PRDATA{
      bins rd0[10] = {[0:8192]};
      bins rd1[10] = {[8193 : 16385]};
      bins rd2[10] = {[16385 :24578]};
      bins rd3[10] = {[24579 : 32771]};
      bins rd4[10] = {[32772 : 40963]};
      bins rd5[10] = {[40964 : 49156]};
      bins rd6[10] = {[49157 : 57349]};
      bins rd7[10] = {[57350 : 65535]};
    }
    
    cp2_X_cp3 : cross cp2,cp3;
    cp2_X_cp4 : cross cp2,cp4;
    cp3_X_cp4 : cross cp3,cp4;
    cp2_Xcp3_X_cp4 : cross cp2,cp3,cp4;
      
  endgroup
  
  function new(string name = "func_cov", uvm_component parent = null);
    super.new(name,parent);
    cg= new();
  endfunction
  
  virtual function void write(input seq_item t);
     //pkt=t;
    
      PWRITE = t.PWRITE;
      PADDR = t.PADDR;
      PWDATA = t.PWDATA;
      PRDATA = t.PRDATA;    
    cg.sample();
`uvm_info(get_type_name(),$sformatf("cvg= %0f",cg.get_coverage()),UVM_LOW);
  endfunction

endclass
  
  