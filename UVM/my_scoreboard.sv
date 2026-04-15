


class my_scoreboard extends uvm_scoreboard;


  `uvm_component_utils(my_scoreboard)
   my_sequence_item my_sequence_item_inst;
   uvm_analysis_imp #(my_sequence_item,my_scoreboard) my_analysis_imp;
  
 function new (string name = "my_scoreboard",uvm_component parent = null);
	super.new(name,parent);
 endfunction

 function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	$display("Inside build_phase of my_scoreboard");
	my_sequence_item_inst = my_sequence_item :: type_id:: create("my_sequence_item_inst");
	my_analysis_imp = new("my_analysis_imp", this); 
 endfunction

 function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	$display("Inside connect_phase of my_scoreboard");
 endfunction

 
 int fd;
 logic [127:0] exp_out;
task write (my_sequence_item t);

    // NOTE: MAKE SURE THE PATH TO CODE AND FILES ARE RIGHT 
    // TIP : RUN THE PYTHON CODE ON TERMINAL FROM THE DIRECTORY 
    //       OF THE UVM SCOREBOARD TO CHECK NO ERRORS

    // Open file "key.txt" for writing

    fd = $fopen("D:/Verification/AES/UVM/key.txt", "w");

    // Writing to file : First line writing the data , Second line writing the key

    $fdisplay(fd,"%h \n%h",t.in , t.key);

    // Close the "key.txt"

    $fclose(fd);

    // "$system" task to run the python code and interact with SCOREBOARD through I/O files

    $system($sformatf("python D:/Verification/AES/UVM/aes.py"));

    // Open file "output.txt" for reading

    fd = $fopen("D:/Verification/AES/UVM/output.txt", "r");

    // Reading the output of python code through "output.txt" file

    $fscanf(fd,"%h",exp_out);

    // Close the "output.txt"

    $fclose(fd);

    // COMPARE THE ACTUAL OUTPUT AND EXPECTED OUTPUT

    if(exp_out == t.out)
        $display("SUCCESS , OUT IS %h and EXP OUT IS %h ", t.out , exp_out);
    else 
        $display("FAILURE , OUT IS %h and EXP OUT IS %h ", t.out , exp_out);  
    

endtask

 task run_phase(uvm_phase phase);
    super.run_phase(phase);
  endtask

endclass