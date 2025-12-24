/*class my_seq extends uvm_sequence #(seq_item);
  
  `uvm_object_utils(my_seq);
  
  function new(string name = "my_seq");
    super.new(name);
  endfunction
  
  task body();
    `uvm_info(get_type_name(),"Inside sequence body",UVM_LOW)
    repeat(500)begin
    req = seq_item :: type_id :: create("req");
    wait_for_grant();
    assert(req.randomize());
    send_request(req);
    wait_for_item_done();
    end
  endtask
  
endclass*/


//write_read operation
class write_read_seq extends uvm_sequence #(seq_item);
    `uvm_object_utils(write_read_seq)
    
    function new(string name = "write_read_seq");
      super.new(name);
    endfunction
    
    task body();
      bit [15:0]temp;
      
      
      repeat(50)begin
        req = seq_item::type_id::create("req");
       wait_for_grant();
        
//         req.PWRITE = 1;
        assert(req.randomize() with {req.PWRITE == 1;});
               
        temp = req.PADDR;
       send_request(req);
       
       wait_for_item_done();

      wait_for_grant();
        
      #30;
      
//       req.PWRITE = 0;
        assert(req.randomize() with {req.PWRITE == 0;
                                     temp == req.PADDR;}); 
    send_request(req);
       
    wait_for_item_done();
        
     end

    endtask
    
  endclass





/*
//write operation
class write_seq extends uvm_sequence #(seq_item);
  seq_item req_wr;
  `uvm_object_utils(write_seq);
  
  function new(string name = "write_seq");
    super.new(name);
  endfunction
  
  task body();
    `uvm_info(get_type_name(),"Inside sequence body",UVM_LOW)
    repeat(50)begin
    req_wr = seq_item :: type_id :: create("req_wr");
    wait_for_grant();
      req_wr.randomize() with {req_wr.PWRITE == 1'b1;};
    send_request(req_wr);
    wait_for_item_done();
    end
  endtask
  
endclass
   */                                
                                   
//read operation
              
/*                                   
class read_seq extends uvm_sequence #(seq_item);
  seq_item req_rd;
  `uvm_object_utils(read_seq);
  
  function new(string name = "read_seq");
    super.new(name);
  endfunction
  
  task body();
    `uvm_info(get_type_name(),"Inside sequence body",UVM_LOW)
    repeat(50)begin
    req_rd = seq_item :: type_id :: create("req_rd");
    wait_for_grant();
      assert(req_rd.randomize() with {req_rd.PWRITE == 1'b0);
    send_request(req_rd);
    wait_for_item_done();
    end
  endtask
  
endclass*/
                                   