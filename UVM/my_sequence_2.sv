
class my_sequence_2 extends uvm_sequence;

`uvm_object_utils (my_sequence_2)
 my_sequence_item seq_item_inst;
 
  function new(string name = "my_sequence_2");
    super.new(name);
  endfunction
 
 
 
 task pre_body;
 endtask
 
 
 task body;
 
 repeat(100)
  begin
  
   seq_item_inst = my_sequence_item::type_id::create("seq_item_inst");
   
   start_item(seq_item_inst);
	
 if(!seq_item_inst.randomize())
    begin
		$error("%0t = ns Sequencer: Randomization failed for transaction!", $time);
		$finish; // Terminate the simulation
    end

 finish_item(seq_item_inst);

 
 end 
 endtask
endclass
  