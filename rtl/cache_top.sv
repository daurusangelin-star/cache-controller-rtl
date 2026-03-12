`timescale 1ns/1ps

module cache_top(
    input logic clk,
    input logic rst,

    input logic cpu_req_valid,
    input logic [31:0] cpu_req_addr,
    input logic cpu_req_write,
    input logic [31:0] cpu_req_wdata,

    output logic cpu_resp_valid,
    output logic [31:0] cpu_resp_rdata
);

logic way0_hit;
logic way1_hit;
logic streaming_detected;

logic [3:0] index;
logic [1:0] block_offset;
logic [23:0] tag;

assign index = cpu_req_addr[7:4];
assign block_offset = cpu_req_addr[3:2];
assign tag = cpu_req_addr[31:8];

access_classifier classifier(
    .clk(clk),
    .rst(rst),

    .access_valid(cpu_req_valid),
    .addr(cpu_req_addr),

    .streaming_detected(streaming_detected)
);

cache_datapath datapath(
    .clk(clk),
    .rst(rst),

    .index(index),
    .block_offset(block_offset),
    .tag(tag),

    .cpu_req_write(cpu_req_write),
    .cpu_req_wdata(cpu_req_wdata),

    .streaming_detected(streaming_detected),

    .way0_hit(way0_hit),
    .way1_hit(way1_hit),

    .cpu_resp_rdata(cpu_resp_rdata)
);

cache_controller controller(
    .clk(clk),
    .rst(rst),

    .cpu_req_valid(cpu_req_valid),

    .way0_hit(way0_hit),
    .way1_hit(way1_hit),

    .cpu_resp_valid(cpu_resp_valid)
);



endmodule
	

