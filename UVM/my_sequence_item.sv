
class my_sequence_item extends uvm_sequence_item;


`uvm_object_utils(my_sequence_item)
 
rand logic [127:0] in;
rand logic [127:0] key;

logic [127:0]out;

  
 function new(string name = "my_sequence_item");
 super.new(name);
 endfunction


endclass
  