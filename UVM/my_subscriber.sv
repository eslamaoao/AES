

class  my_subscriber extends uvm_subscriber #(my_sequence_item);
	
 
 `uvm_component_utils(my_subscriber)
  my_sequence_item my_sequence_item_inst;
  
  uvm_analysis_imp #(my_sequence_item, my_subscriber) my_analysis_imp;
  
  
  covergroup input_functional_coverage;
    
    coverpoint my_sequence_item_inst.in 
    {
     
    }
    coverpoint my_sequence_item_inst.key
    {
      
    };
 
  
  endgroup

covergroup output_functional_coverage;
 
	coverpoint my_sequence_item_inst.out
   {
	  bins low_range[]   = {[1:100]}; 
	  
   };

endgroup
  
  
  
  
  
  
 function new (string name = "my_subscriber",uvm_component parent = null);
	super.new(name,parent);
	input_functional_coverage = new(); 
	output_functional_coverage = new();
 endfunction

 function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	$display("Inside build_phase of my_subscriber");
	my_sequence_item_inst = my_sequence_item :: type_id:: create("my_sequence_item_inst");
	my_analysis_imp = new("my_analysis_imp",this);
	
 
 endfunction

 function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	$display("Inside connect_phase of my_subscriber");
 endfunction


task run_phase(uvm_phase phase);
    $display("Inside run_phase of my_subscriber");
  endtask

 
 
 


 function void write (my_sequence_item t);
 
	my_sequence_item_inst = t;
	input_functional_coverage.sample();
	output_functional_coverage.sample();
	
 endfunction 
 
 
endclass