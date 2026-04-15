class my_driver extends uvm_driver#(my_sequence_item);

 `uvm_component_utils(my_driver)

 my_sequence_item my_sequence_item_inst;
 virtual interface intf intf1;

 function new (string name = "my_driver",uvm_component parent = null);
	super.new(name,parent);
 endfunction

 function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	$display("Inside build_phase of my_driver");
	my_sequence_item_inst = my_sequence_item :: type_id:: create("my_sequence_item_inst");
	
	if(!uvm_config_db#(virtual intf)::get(this,"", "my_vif", intf1))
		 `uvm_fatal(get_full_name(), "Error!")
 endfunction

 function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	$display("Inside connect_phase of my_driver");
 endfunction


task run_phase(uvm_phase phase);
    $display("Inside run_phase of my_driver");
	
	forever 
	 begin 
		seq_item_port.get_next_item(my_sequence_item_inst); 
		
		#10;
   
		 intf1.in 	  <= my_sequence_item_inst.in;
         intf1.key    <= my_sequence_item_inst.key;
   	
		 
		 seq_item_port.item_done();  
		
	 end
  endtask

endclass