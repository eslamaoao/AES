`include "interface.sv"

`timescale 1ns/1ns

module AES_tb() ;

import uvm_pkg::*;
import pack1::*;

  




intf intf1();

AES_Encrypt DUT
(.in(intf1.in),
 .key(intf1.key),
 .out(intf1.out)
);

initial 
 begin
 
    $dumpfile("dump.vcd"); 
    $dumpvars;
 uvm_config_db#(virtual interface intf)::set(null, "uvm_test_top", "my_vif" , intf1);
 
 run_test("my_test");
	

 
$stop;

 end
 



endmodule

