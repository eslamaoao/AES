
class  my_env extends uvm_env;

my_agent my_agent_inst;
my_subscriber my_subscriber_inst;
my_scoreboard my_scoreboard_inst;

  virtual interface intf intf1;
  
 `uvm_component_utils(my_env)

  function new(string name ="my_env" , uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    $display("Inside build_phase of my_env");
	my_agent_inst = my_agent::type_id::create("my_agent_inst",this); 
	my_subscriber_inst = my_subscriber::type_id::create("my_subscriber_inst",this); 
	my_scoreboard_inst = my_scoreboard::type_id::create("my_scoreboard_inst",this); 
	
	if(!uvm_config_db#(virtual intf)::get(this,"", "my_vif", intf1))
		 `uvm_fatal(get_full_name(), "Error!")
		 
	 uvm_config_db#(virtual intf)::set(this,"my_agent_inst","my_vif",intf1);

	
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
	
	my_agent_inst.my_analysis_port.connect(my_scoreboard_inst.my_analysis_imp);
	
	my_agent_inst.my_analysis_port.connect(my_subscriber_inst.my_analysis_imp);
	
    $display("Inside connect_phase of my_env");
  endfunction
  
  
  task run_phase(uvm_phase phase);
    $display("Inside run_phase of my_env");
	super.run_phase(phase);
  endtask

endclass