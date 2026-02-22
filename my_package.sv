package pack_1;
import uvm_pkg::* ;
`include "uvm_macros.svh"

class sequence_item extends uvm_sequence_item;
`uvm_object_utils (sequence_item)

    logic reset;
    rand logic [2:0] address_in;
    rand logic [31:0] data_in;
    rand logic write_enable;
    rand logic read_enable;

    logic [31:0] data_out;
    logic valid_out;
    int item_id;

    constraint c_write_read { write_enable != read_enable;
                              data_in dist { [1:32'hfffffffe] :/50 , 32'hffffffff :/50 };
                           }

function new (string name ="sequence_item");

super.new(name);

endfunction

endclass

class driver extends uvm_driver # (sequence_item);

`uvm_component_utils (driver)

sequence_item my_sequence_item;
virtual mem_interface driver_vif;

function new (string name ="driver" , uvm_component parent = null);

super.new(name,parent);

endfunction

function void build_phase (uvm_phase phase ) ;
    super.build_phase (phase);
    $display("driver :: build_phase");  
    my_sequence_item = sequence_item :: type_id :: create ("my_sequence_item" , this);

    if (!uvm_config_db#(virtual mem_interface) :: get (this,"","my_vif" , driver_vif ))
    `uvm_fatal(get_full_name(),"failed to get my_vif in driver build phase")
    $display("[Driver] - my_vif = %0p",driver_vif);
endfunction

function void connect_phase (uvm_phase phase ) ;
    super.connect_phase (phase);
    $display("driver :: connect_phase");  
endfunction

task run_phase (uvm_phase phase);

    $display("driver :: run_phase");  

    forever begin
        seq_item_port.get_next_item (my_sequence_item);
        // drive the DUT using my_sequence_item and driver_vif
        driver_vif.address_in <= my_sequence_item.address_in;
        driver_vif.data_in <= my_sequence_item.data_in;
        driver_vif.write_enable <= my_sequence_item.write_enable;
        driver_vif.read_enable <= my_sequence_item.read_enable;
        driver_vif.reset <= my_sequence_item.reset;
        driver_vif.item_id <= my_sequence_item.item_id;

        @(driver_vif.valid_out or my_sequence_item.reset); 

        if (my_sequence_item.reset) begin
            @(negedge driver_vif.clk);
        end
        else begin
        $display ("######### driver ######## \n Item ID: %0d \n Address: %0d , Data In: %0d , Write Enable: %0b , Read Enable: %0b , Reset: %0b ",
                  driver_vif.item_id,
                  driver_vif.address_in,
                  driver_vif.data_in,
                  driver_vif.write_enable,
                  driver_vif.read_enable,
                  driver_vif.reset);
        end
        #1step seq_item_port.item_done ();
    end

endtask


endclass

class monitor extends uvm_monitor;

`uvm_component_utils (monitor)

uvm_analysis_port#(sequence_item) analysis_port_mon;

sequence_item my_sequence_item;
virtual mem_interface monitor_vif;

function new (string name ="monitor" , uvm_component parent = null);

super.new(name,parent);

endfunction

function void build_phase (uvm_phase phase ) ;
    super.build_phase (phase);
    $display("monitor :: build_phase"); 
    my_sequence_item = sequence_item :: type_id :: create ("my_sequence_item" , this); 
    $display("[Monitor] - my_vif = %0p",monitor_vif);
    if (!uvm_config_db#(virtual mem_interface) :: get (this,"","my_vif" , monitor_vif ))
    `uvm_fatal(get_full_name(),"failed to get my_vif in monitor build phase")
    $display("[Monitor] - my_vif = %0p",monitor_vif);

    analysis_port_mon = new ("analysis_port_mon" , this);
endfunction

function void connect_phase (uvm_phase phase ) ;
    super.connect_phase (phase);
    $display("monitor :: connect_phase");  
endfunction

task run_phase (uvm_phase phase);

    $display("monitor :: run_phase");  

    forever begin
    @(monitor_vif.valid_out);

    my_sequence_item = sequence_item :: type_id :: create ("my_sequence_item" );

    my_sequence_item.address_in = monitor_vif.address_in;
    my_sequence_item.data_in = monitor_vif.data_in;
    my_sequence_item.write_enable = monitor_vif.write_enable;
    my_sequence_item.read_enable = monitor_vif.read_enable;
    my_sequence_item.reset = monitor_vif.reset;
    my_sequence_item.data_out = monitor_vif.data_out;
    my_sequence_item.valid_out = monitor_vif.valid_out;
    my_sequence_item.item_id = monitor_vif.item_id;
    if (!my_sequence_item.reset) begin
    $display ("######### monitor ######## \n Item ID: %0d \n Address: %0d , Data In: %0d , Write Enable: %0b , Read Enable: %0b , Reset: %0b , Data Out: %0d , Valid Out: %0b ",
              my_sequence_item.item_id,
              my_sequence_item.address_in,
              my_sequence_item.data_in,
              my_sequence_item.write_enable,
              my_sequence_item.read_enable,
              my_sequence_item.reset,
              my_sequence_item.data_out,
              my_sequence_item.valid_out);
    end

    analysis_port_mon.write(my_sequence_item);
    end
endtask



endclass

class sequencer extends uvm_sequencer # (sequence_item);

`uvm_component_utils (sequencer)

sequence_item my_sequence_item;

function new (string name ="sequencer" , uvm_component parent = null);

super.new(name,parent);

endfunction

function void build_phase (uvm_phase phase ) ;
    super.build_phase (phase);
    $display("sequencer :: build_phase"); 
    my_sequence_item = sequence_item :: type_id :: create ("my_sequence_item" , this); 
endfunction

function void connect_phase (uvm_phase phase ) ;
    super.connect_phase (phase);
    $display("sequencer :: connect_phase");  
endfunction

task run_phase (uvm_phase phase);

    $display("sequencer :: run_phase");  

endtask


endclass


class agent extends uvm_agent;

`uvm_component_utils (agent)

uvm_analysis_port#(sequence_item) analysis_port_agent;

driver my_driver;
monitor my_monitor;
sequencer my_sequencer;
virtual mem_interface agent_vif;

function new (string name ="agent" , uvm_component parent = null);

super.new(name,parent);

endfunction

function void build_phase (uvm_phase phase ) ;
    super.build_phase (phase);
    $display("agent :: build_phase");  
    my_driver = driver :: type_id :: create ("my_driver" , this);
    my_monitor = monitor :: type_id :: create ("my_monitor" , this);
    my_sequencer = sequencer :: type_id :: create ("my_sequencer" , this);

    if (!uvm_config_db#(virtual mem_interface) :: get (this,"","my_vif" , agent_vif ))
    `uvm_fatal(get_full_name(),"failed to get my_vif in agent build phase")
    uvm_config_db#(virtual interface mem_interface) :: set (this,"my_driver","my_vif" , agent_vif);
    uvm_config_db#(virtual interface mem_interface) :: set (this,"my_monitor","my_vif" , agent_vif);

    analysis_port_agent = new ("analysis_port_agent" , this);
endfunction

function void connect_phase (uvm_phase phase ) ;
    super.connect_phase (phase);
    $display("agent :: connect_phase");  

    my_monitor.analysis_port_mon.connect(analysis_port_agent);
    my_driver.seq_item_port.connect(my_sequencer.seq_item_export);
endfunction

task run_phase (uvm_phase phase);

    $display("agent :: run_phase");  

endtask


endclass


class scoreboard extends uvm_scoreboard ; // why there is no parameter ?????!

`uvm_component_utils (scoreboard)

uvm_tlm_analysis_fifo#(sequence_item) analysis_fifo_scoreboard;

uvm_analysis_export#(sequence_item) analysis_export_scoreboard;
sequence_item my_sequence_item;

function new (string name ="scoreboard" , uvm_component parent = null);

super.new(name,parent);

endfunction

function void build_phase (uvm_phase phase ) ;
    super.build_phase (phase);
    $display("scoreboard :: build_phase");
    my_sequence_item = sequence_item :: type_id :: create ("my_sequence_item" , this);  
    
    analysis_export_scoreboard = new ("analysis_export_scoreboard" , this);
    analysis_fifo_scoreboard = new ("analysis_fifo_scoreboard" , this);
    
endfunction

function void connect_phase (uvm_phase phase ) ;
    super.connect_phase (phase);
    $display("scoreboard :: connect_phase");  

    analysis_export_scoreboard.connect(analysis_fifo_scoreboard.analysis_export);
endfunction

task run_phase (uvm_phase phase);

    $display("scoreboard :: run_phase"); 
    analysis_fifo_scoreboard.get_peek_export.get(my_sequence_item);

endtask

endclass

class subscriber extends uvm_subscriber # (sequence_item);

`uvm_component_utils (subscriber)

sequence_item my_sequence_item;

 covergroup cg;
        cp_data_in : coverpoint my_sequence_item.data_in {
            bins data_in_max = { 32'hffffffff };
            bins data_in_zero = { 0 };
            bins other = { [1:32'hfffffffe] }; // cover when data_in is any other value
        }

        cp_data_out : coverpoint my_sequence_item.data_out {
            bins data_out_max = { 32'hffffffff }; // cover when data_out is at its max value
            bins data_out_zero = { 0 };        // cover when data_out is zero
            bins data_out_other = { [1:32'hfffffffe] }; // cover other data_out values
        }

        cp_address_in : coverpoint my_sequence_item.address_in {
            bins address_in_max = { 7 }; // cover when address_in is at its max value
            bins address_in_zero = { 0 };       // cover when address_in is zero
            bins address_in_other = { [1:6] }; // cover other address_in values
        }
    endgroup

function new (string name ="subscriber" , uvm_component parent = null);

super.new(name,parent);
cg = new ();

endfunction

// FIX: required pure virtual method from uvm_subscriber (leh ya negm virtual 2ablha?)

function void write (sequence_item t);
my_sequence_item = t;
cg.sample();
endfunction

function void build_phase (uvm_phase phase ) ;
    super.build_phase (phase);
    $display("subscriber :: build_phase"); 
    my_sequence_item = sequence_item :: type_id :: create ("my_sequence_item" , this);  
endfunction

function void connect_phase (uvm_phase phase ) ;
    super.connect_phase (phase);
    $display("subscriber :: connect_phase");  
endfunction

task run_phase (uvm_phase phase);

    $display("subscriber :: run_phase");  

endtask

endclass

class env extends uvm_env;

`uvm_component_utils (env)

agent my_agent;
subscriber my_subscriber;
scoreboard my_scoreboard;
virtual mem_interface env_vif;

function new (string name ="env" , uvm_component parent = null);

super.new(name,parent);

endfunction


function void build_phase (uvm_phase phase ) ;
    super.build_phase (phase);
    $display("env :: build_phase");
    my_agent = agent :: type_id :: create ("my_agent" , this);
    my_subscriber = subscriber :: type_id :: create ("my_subscriber" , this);
    my_scoreboard = scoreboard :: type_id :: create ("my_scoreboard" , this);  

    if (!uvm_config_db#(virtual mem_interface) :: get (this,"","my_vif" , env_vif))
    `uvm_fatal(get_full_name(),"failed to get my_vif in env build phase")

    uvm_config_db#(virtual interface mem_interface) :: set (this,"my_agent","my_vif" , env_vif);
endfunction

function void connect_phase (uvm_phase phase ) ;
    super.connect_phase (phase);
    $display("env :: connect_phase");  
    my_agent.analysis_port_agent.connect(my_scoreboard.analysis_export_scoreboard);
    my_agent.analysis_port_agent.connect(my_subscriber.analysis_export);
endfunction

task run_phase (uvm_phase phase);

    $display("env :: run_phase");  

endtask

endclass

class sqnc extends uvm_sequence # (sequence_item);

`uvm_object_utils (sqnc)

sequence_item my_sequence_item;

function new (string name ="sqnc");

super.new(name);

endfunction

task prebody();
    my_sequence_item = sequence_item :: type_id :: create ("my_sequence_item");
endtask 

task body();

    my_sequence_item = sequence_item :: type_id :: create ("my_sequence_item"); 
    start_item (my_sequence_item);
    my_sequence_item.reset = 1;
    finish_item (my_sequence_item);

    for(int i = 0; i < 8; i++) begin //write sequence
    my_sequence_item = sequence_item :: type_id :: create ("my_sequence_item"); 
    start_item (my_sequence_item);
    // set fields of my_sequence_item
    my_sequence_item.item_id = i;
    my_sequence_item.data_in = i;
    my_sequence_item.address_in = i;
    my_sequence_item.write_enable = 1;
    my_sequence_item.read_enable = 0;
    my_sequence_item.reset = 0;
    finish_item (my_sequence_item);

    start_item (my_sequence_item);
    my_sequence_item.reset = 1;
    finish_item (my_sequence_item);
    end

    for(int i = 0; i < 8; i++) begin //read sequence
    my_sequence_item = sequence_item :: type_id :: create ("my_sequence_item"); 
    start_item (my_sequence_item);
    // set fields of my_sequence_item
    my_sequence_item.item_id = i+8;
    my_sequence_item.data_in = i;
    my_sequence_item.address_in = i;
    my_sequence_item.write_enable = 0;
    my_sequence_item.read_enable = 1;
    my_sequence_item.reset = 0;
    finish_item (my_sequence_item);

    start_item (my_sequence_item);
    my_sequence_item.reset = 1;
    finish_item (my_sequence_item);
    end

    for(int i = 0; i < 100; i++) begin //random sequence
    my_sequence_item = sequence_item :: type_id :: create ("my_sequence_item"); 
    start_item (my_sequence_item);
    // set fields of my_sequence_item
    my_sequence_item.item_id = i+15;
    my_sequence_item.reset = 0;
    assert(my_sequence_item.randomize());
    finish_item (my_sequence_item);

    start_item (my_sequence_item);
    my_sequence_item.reset = 1;
    finish_item (my_sequence_item);
    end

endtask

endclass

class test extends uvm_test;

`uvm_component_utils (test)

sqnc my_sequence;
env my_env;
virtual mem_interface test_vif;

function new (string name ="test" , uvm_component parent = null);

super.new(name,parent);

endfunction

function void build_phase (uvm_phase phase ) ;
    super.build_phase (phase);
    $display("test :: build_phase");  

    my_sequence = sqnc :: type_id :: create ("my_sequence" , this);
    my_env = env :: type_id :: create ("my_env" , this); 

    if (!uvm_config_db#(virtual mem_interface) :: get (this,"","my_vif" , test_vif))
    `uvm_fatal(get_full_name(),"failed to get my_vif in test build phase")

    uvm_config_db#(virtual interface mem_interface) :: set (this,"my_env","my_vif" , test_vif);
endfunction

function void connect_phase (uvm_phase phase ) ;
    super.connect_phase (phase);
    $display("test :: connect_phase");  
endfunction

task run_phase (uvm_phase phase);

    $display("test :: run_phase");  
    phase.raise_objection(this);
    my_sequence.start (my_env.my_agent.my_sequencer);
    phase.drop_objection(this);

endtask

endclass

endpackage



