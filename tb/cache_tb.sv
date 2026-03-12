`timescale 1ns/1ps

module cache_tb;

    logic clk;
    logic rst;

    logic cpu_req_valid;
    logic [31:0] cpu_req_addr;
    logic cpu_req_write;
    logic [31:0] cpu_req_wdata;

    logic cpu_resp_valid;
    logic [31:0] cpu_resp_rdata;

    //----------------------------------
    // DUT
    //----------------------------------

    cache_top dut(
        .clk(clk),
        .rst(rst),
        .cpu_req_valid(cpu_req_valid),
        .cpu_req_addr(cpu_req_addr),
        .cpu_req_write(cpu_req_write),
        .cpu_req_wdata(cpu_req_wdata),
        .cpu_resp_valid(cpu_resp_valid),
        .cpu_resp_rdata(cpu_resp_rdata)
    );

    //----------------------------------
    // Clock
    //----------------------------------

    always #5 clk = ~clk;

    //----------------------------------
    // Stimulus
    //----------------------------------

    initial begin

        clk = 0;
        rst = 1;
        cpu_req_valid = 0;

        #20 rst = 0;

        //--------------------------------
        // MISS → WAY0
        //--------------------------------

        cpu_req_valid = 1;
        cpu_req_write = 1;
        cpu_req_addr = 32'h00000010;
        cpu_req_wdata = 32'hAAAA_AAAA;

        #10 cpu_req_valid = 0;
        wait(cpu_resp_valid);

        #20;

        //--------------------------------
        // MISS → WAY1
        //--------------------------------

        cpu_req_valid = 1;
        cpu_req_write = 1;
        cpu_req_addr = 32'h00000110;
        cpu_req_wdata = 32'hBBBB_BBBB;

        #10 cpu_req_valid = 0;
        wait(cpu_resp_valid);

        #20;

        //--------------------------------
        // HIT test
        //--------------------------------

        cpu_req_valid = 1;
        cpu_req_write = 0;
        cpu_req_addr = 32'h00000110;

        #10 cpu_req_valid = 0;
        wait(cpu_resp_valid);

        #20;

        //--------------------------------
        // MISS → LRU replacement
        //--------------------------------

        cpu_req_valid = 1;
        cpu_req_write = 1;
        cpu_req_addr = 32'h00000210;
        cpu_req_wdata = 32'hCCCC_CCCC;

        #10 cpu_req_valid = 0;

        #50;

        $finish;

    end

endmodule

