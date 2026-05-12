`include "uvm_macros.svh"
import uvm_pkg::*;

//====================================================
// INTERFACE
//====================================================
interface mac_if(input logic clk);

    logic rst;

    logic [7:0]  a_in, b_in;
    logic [15:0] c_in;

    logic [7:0]  a_out, b_out;
    logic [15:0] c_out;

endinterface

//====================================================
// TRANSACTION
//====================================================
class mac_item extends uvm_sequence_item;

    `uvm_object_utils(mac_item)

    rand logic [7:0] a;
    rand logic [7:0] b;
    rand logic [15:0] c;

    function new(string name="mac_item");
        super.new(name);
    endfunction

endclass

//====================================================
// SEQUENCE
//====================================================
class mac_sequence extends uvm_sequence #(mac_item);

    `uvm_object_utils(mac_sequence)

    function new(string name="mac_sequence");
        super.new(name);
    endfunction

    virtual task body();

        repeat(10) begin

            req = mac_item::type_id::create("req");

            start_item(req);

            assert(req.randomize());

            finish_item(req);

        end

    endtask

endclass

//====================================================
// SEQUENCER
//====================================================
class mac_sequencer extends uvm_sequencer #(mac_item);

    `uvm_component_utils(mac_sequencer)

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

endclass

//====================================================
// DRIVER
//====================================================
class mac_driver extends uvm_driver #(mac_item);

    `uvm_component_utils(mac_driver)

    virtual mac_if vif;

    uvm_analysis_port #(mac_item) drv_ap;

    function new(string name, uvm_component parent);

        super.new(name,parent);

        drv_ap = new("drv_ap", this);

    endfunction

    virtual function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if(!uvm_config_db#(virtual mac_if)::get(this,"","vif",vif))
            `uvm_fatal("DRV","No VIF")

    endfunction

    virtual task run_phase(uvm_phase phase);

        forever begin

            seq_item_port.get_next_item(req);

            @(posedge vif.clk);

            vif.a_in <= req.a;
            vif.b_in <= req.b;
            vif.c_in <= req.c;
            vif.rst  <= 0;

            `uvm_info("DRV",
                $sformatf(
                "a=%0d b=%0d c=%0d",
                req.a, req.b, req.c),
                UVM_LOW)

            drv_ap.write(req);

            seq_item_port.item_done();

        end

    endtask

endclass

//====================================================
// MONITOR
//====================================================
class mac_monitor extends uvm_monitor;

    `uvm_component_utils(mac_monitor)

    virtual mac_if vif;

    uvm_analysis_port #(logic [15:0]) mon_ap;

    function new(string name, uvm_component parent);

        super.new(name,parent);

        mon_ap = new("mon_ap", this);

    endfunction

    virtual function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if(!uvm_config_db#(virtual mac_if)::get(this,"","vif",vif))
            `uvm_fatal("MON","No VIF")

    endfunction

    virtual task run_phase(uvm_phase phase);

        forever begin

            @(posedge vif.clk);

            // wait for NBA updates
            #2;

            mon_ap.write(vif.c_out);

            `uvm_info("MON",
                $sformatf(
                "Observed c_out=%0d",
                vif.c_out),
                UVM_LOW)

        end

    endtask

endclass

//====================================================
// SCOREBOARD
//====================================================
class mac_scoreboard extends uvm_component;

    `uvm_component_utils(mac_scoreboard)

    uvm_tlm_analysis_fifo #(mac_item) drv_fifo;
    uvm_tlm_analysis_fifo #(logic [15:0]) mon_fifo;

    logic [15:0] prev_product;
    logic [15:0] expected;
    logic [15:0] actual;
    logic [15:0] current_product;

    function new(string name, uvm_component parent);

        super.new(name,parent);

    endfunction

    virtual function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        drv_fifo = new("drv_fifo", this);
        mon_fifo = new("mon_fifo", this);

    endfunction

    virtual task run_phase(uvm_phase phase);

        mac_item pkt;

        prev_product = 0;

        forever begin

            drv_fifo.get(pkt);

            mon_fifo.get(actual);

            // DUT behavior:
            // c_out = previous_product + current_c

            expected = prev_product + pkt.c;

            if(actual == expected)

                `uvm_info("SCB",
                    $sformatf(
                    "PASS expected=%0d actual=%0d",
                    expected, actual),
                    UVM_LOW)

            else

                `uvm_error("SCB",
                    $sformatf(
                    "FAIL expected=%0d actual=%0d",
                    expected, actual))

            current_product = pkt.a * pkt.b;

            prev_product = current_product;

        end

    endtask

endclass

//====================================================
// AGENT
//====================================================
class mac_agent extends uvm_agent;

    `uvm_component_utils(mac_agent)

    mac_driver drv;
    mac_monitor mon;
    mac_sequencer seqr;

    function new(string name, uvm_component parent);

        super.new(name,parent);

    endfunction

    virtual function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        drv  = mac_driver::type_id::create("drv", this);
        mon  = mac_monitor::type_id::create("mon", this);
        seqr = mac_sequencer::type_id::create("seqr", this);

    endfunction

    virtual function void connect_phase(uvm_phase phase);

        drv.seq_item_port.connect(seqr.seq_item_export);

    endfunction

endclass

//====================================================
// ENVIRONMENT
//====================================================
class mac_env extends uvm_env;

    `uvm_component_utils(mac_env)

    mac_agent agt;
    mac_scoreboard scb;

    function new(string name, uvm_component parent);

        super.new(name,parent);

    endfunction

    virtual function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        agt = mac_agent::type_id::create("agt", this);
        scb = mac_scoreboard::type_id::create("scb", this);

    endfunction

    virtual function void connect_phase(uvm_phase phase);

        agt.drv.drv_ap.connect(scb.drv_fifo.analysis_export);
        agt.mon.mon_ap.connect(scb.mon_fifo.analysis_export);

    endfunction

endclass

//====================================================
// TEST
//====================================================
class mac_test extends uvm_test;

    `uvm_component_utils(mac_test)

    mac_env env;

    function new(string name, uvm_component parent);

        super.new(name,parent);

    endfunction

    virtual function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        env = mac_env::type_id::create("env", this);

    endfunction

    virtual task run_phase(uvm_phase phase);

        mac_sequence seq;

        phase.raise_objection(this);

        seq = mac_sequence::type_id::create("seq");

        seq.start(env.agt.seqr);

        #200;

        phase.drop_objection(this);

    endtask

endclass

//====================================================
// TOP
//====================================================
module top;

    logic clk;

    //----------------------------------------
    // CLOCK
    //----------------------------------------
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    //----------------------------------------
    // WAVEFORM DUMP
    //----------------------------------------
    initial begin

        $dumpfile("dump.vcd");
        // only essential signals
        $dumpvars(1, top.clk);
        $dumpvars(1, top.inf.rst);

        $dumpvars(1, top.inf.a_in);
        $dumpvars(1, top.inf.b_in);
        $dumpvars(1, top.inf.c_in);

        $dumpvars(1, top.inf.a_out);
        $dumpvars(1, top.inf.b_out);
        $dumpvars(1, top.inf.c_out);

        $dumpvars(1, top.dut.product_reg);

    end

    //----------------------------------------
    // INTERFACE
    //----------------------------------------
    mac_if inf(clk);

    //----------------------------------------
    // DUT
    //----------------------------------------
    mac_pe dut (

        .clk(inf.clk),
        .rst(inf.rst),

        .a_in(inf.a_in),
        .b_in(inf.b_in),
        .c_in(inf.c_in),

        .a_out(inf.a_out),
        .b_out(inf.b_out),
        .c_out(inf.c_out)
    );

    //----------------------------------------
    // UVM CONFIG
    //----------------------------------------
    initial begin

        uvm_config_db#(virtual mac_if)::set(
            null,
            "*",
            "vif",
            inf
        );

        run_test("mac_test");

    end

    //----------------------------------------
    // RESET
    //----------------------------------------
    initial begin

        inf.rst  = 1;
        inf.a_in = 0;
        inf.b_in = 0;
        inf.c_in = 0;

        #20;

        inf.rst = 0;

    end

endmodule
