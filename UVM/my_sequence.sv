
class my_sequence_1 extends uvm_sequence;

`uvm_object_utils (my_sequence_1)
 my_sequence_item seq_item_inst;
 
 
 function new(string name = "my_sequence_1");
    super.new(name);
  endfunction
  
 task pre_body;
 
 seq_item_inst = my_sequence_item::type_id::create("seq_item_inst");
 
 endtask
 
 
 task body;
 
 start_item(seq_item_inst);
	
 if(!seq_item_inst.randomize())
    begin
		$error("%0t = ns Sequencer: Randomization failed for transaction!", $time);
		$finish; // Terminate the simulation
    end

 finish_item(seq_item_inst);
 
 endtask


endclass
  