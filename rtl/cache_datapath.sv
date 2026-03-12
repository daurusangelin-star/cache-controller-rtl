`timescale 1ns/1ps

module cache_datapath(

    input logic clk,
    input logic rst,

    input logic [3:0] index,
    input logic [1:0] block_offset,
    input logic [23:0] tag,

    input logic cpu_req_write,
    input logic [31:0] cpu_req_wdata,

    input logic streaming_detected,

    output logic way0_hit,
    output logic way1_hit,

    output logic [31:0] cpu_resp_rdata
);

logic [31:0] data_array [16][2][4];
logic [23:0] tag_array [16][2];

logic valid_array [16][2];

logic lru [16];

assign way0_hit =
    valid_array[index][0] &&
    tag_array[index][0] == tag;

assign way1_hit =
    valid_array[index][1] &&
    tag_array[index][1] == tag;

always_ff @(posedge clk or posedge rst) begin

    if(rst) begin
        for(int i=0;i<16;i++) begin
            valid_array[i][0] <= 0;
            valid_array[i][1] <= 0;
            lru[i] <= 0;
        end
    end

    else begin

        if(way0_hit) begin
            cpu_resp_rdata <= data_array[index][0][block_offset];
            lru[index] <= 1;
        end

        else if(way1_hit) begin
            cpu_resp_rdata <= data_array[index][1][block_offset];
            lru[index] <= 0;
        end

        else begin

	  if(!streaming_detected) begin
            int w;
            w = lru[index];

            tag_array[index][w] <= tag;
            data_array[index][w][block_offset] <= cpu_req_wdata;
            valid_array[index][w] <= 1;

            lru[index] <= ~w;
          end
          cpu_resp_rdata <= cpu_req_wdata;

        end

    end

end

endmodule
	

