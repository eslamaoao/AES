
class  my_test extends uvm_test;

 `uvm_component_utils(my_test)

  my_env my_env_inst;
  
  my_sequence_1 my_sequence_1_inst;
  my_sequence_2 my_sequence_2_inst;
  
  virtual interface intf intf1;
  
  function new(string name = "my_test ", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
	 super.build_phase(phase);
	 $display("Inside build_phase of my_test");
	 my_env_inst = my_env::type_id::create("my_env_inst",this); 
	 my_sequence_1_inst = my_sequence_1::type_id::create("my_sequence_1_inst",this); 
	 my_sequence_2_inst = my_sequence_2::type_id::create("my_sequence_2_inst",this); 
	 
	 if(!uvm_config_db#(virtual intf)::get(this,"", "my_vif", intf1))
		 `uvm_fatal(get_full_name(), "Error!")
		 
	 uvm_config_db#(virtual intf)::set(this,"my_env_inst","my_vif",intf1);
  endfunction
  
  
  

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    $display("Inside connect_phase of my_test");
  endfunction
  
  
   
  task run_phase(uvm_phase phase);
    $display("Inside run_phase of my_test");
	
	 phase.raise_objection(this);
	 
	$display("Starting Sequence 1");
    my_sequence_1_inst.start(my_env_inst.my_agent_inst.my_sequencer_inst);
    $display("Completed Sequence 1");

    $display("Starting Sequence 2");
    my_sequence_2_inst.start(my_env_inst.my_agent_inst.my_sequencer_inst);
    $display("Completed Sequence 2");
	 
	 phase.drop_objection(this);
	 
  endtask

  
/*
  function void end_of_elaboration_phase (uvm_phase phase);
	super.end_of_elaboration_phase(phase);
	$display("Inside end_of_elaboration_phase of my_test");
  endfunction
 
  function void start_of_simulation_phase (uvm_phase phase);
	super.start_of_simulation_phase(phase); 
	$display("Inside start_of_simulation_phase of my_test"); 
  endfunction



  task reset_phase (uvm_phase phase);
	super.reset_phase(phase);
	 $display("Inside reset_phase of my_test");
  endtask 
 
  task configure_phase (uvm_phase phase);
	super.configure_phase(phase);
	$display("Inside configure_phase of my_test");
  endtask   
  
  task main_phase (uvm_phase phase);
	super.main_phase(phase);
	$display("Inside main_phase of my_test");
  endtask
  
  task shutdown_phase (uvm_phase phase);
	super.shutdown_phase(phase);
	$display("Inside shutdown_phase of my_test");
  endtask
  
  task run_phase(uvm_phase phase);
    $display("Inside run_phase of my_test");
  endtask

  function void extract_phase (uvm_phase phase);
	super.extract_phase(phase);
	$display("Inside extract_phase of my_test");
  endfunction
  
  function void check_phase (uvm_phase phase);
	super.check_phase(phase);
	$display("Inside check_phase of my_test");
  endfunction
  
  function void report_phase (uvm_phase phase);
	super.report_phase(phase);
	$display("Inside report_phase of my_test");
  endfunction
  function void final_phase (uvm_phase phase);
	super.final_phase(phase);
	$display("Inside final_phase of my_test");
  endfunction
*/

endclass
