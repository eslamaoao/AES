

class  my_monitor extends uvm_monitor;

`uvm_component_utils(my_monitor)
my_sequence_item my_sequence_item_inst;

uvm_analysis_port #(my_sequence_item) my_analysis_port; 
 
virtual interface intf intf1;

 function new (string name = "my_monitor",uvm_component parent = null);
	super.new(name,parent);
 endfunction

 function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	$display("Inside build_phase of my_monitor");
	my_sequence_item_inst = my_sequence_item :: type_id:: create("my_sequence_item_inst");
	my_analysis_port = new("my_analysis_port",this);
	
	if(!uvm_config_db#(virtual intf)::get(this,"", "my_vif", intf1))
		 `uvm_fatal(get_full_name(), "Error!")
		 
 endfunction

 function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	$display("Inside connect_phase of my_monitor");
 endfunction


task run_phase(uvm_phase phase);

	
 forever 
  begin   
	#10;
	  my_sequence_item_inst.in   <= intf1.in;  
      my_sequence_item_inst.key  <= intf1.key;     
	  my_sequence_item_inst.out  <= intf1.out; 
	#1step my_analysis_port.write(my_sequence_item_inst);
	
  end
  

   
endtask

endclass
