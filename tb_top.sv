module mem_testbench ;
import uvm_pkg:: * ;

import pack_1:: *;


mem_interface my_if();
//virtual  mem_interface vif;

memory DUT (
            .clk(my_if.clk),
            .reset(my_if.reset),
            .data_in(my_if.data_in),
            .address_in(my_if.address_in),
            .write_enable(my_if.write_enable),
            .read_enable(my_if.read_enable),
            .data_out(my_if.data_out),
            .valid_out(my_if.valid_out) 
          );

// clk generation
initial begin
    my_if.clk = 0;
    forever #5 my_if.clk = ~ my_if.clk;
end


initial begin
    uvm_config_db#(virtual mem_interface) :: set (null,"uvm_test_top","my_vif", my_if);
    run_test("test");
end



endmodule