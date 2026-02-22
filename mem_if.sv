interface mem_interface;
    logic clk;
    logic reset;
    logic [2:0] address_in;
    logic [31:0] data_in;
    logic [31:0] data_out;
    logic write_enable;
    logic read_enable;
    int item_id;
    logic valid_out;


    task assert_reset();
    $display("==========reset===========");
    address_in=0;
    data_in=0;
    write_enable=0;
    read_enable=0;
    reset=1;
    @(posedge clk);
    reset=0;
    endtask
endinterface 
