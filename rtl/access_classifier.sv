`timescale 1ns/1ps

module access_classifier(

    input logic clk,
    input logic rst,

    input logic access_valid,
    input logic [31:0] addr,

    output logic streaming_detected

);

logic [31:0] prev_addr;
logic [31:0] prev_stride;
logic [31:0] curr_stride;

always_ff @(posedge clk or posedge rst) begin

    if (rst) begin
        prev_addr <= 0;
        prev_stride <= 0;
        streaming_detected <= 0;
    end

    else if(access_valid) begin

            curr_stride = addr - prev_addr;

            if(curr_stride == prev_stride && curr_stride != 0)
                streaming_detected <= 1;
            else
                streaming_detected <= 0;

            prev_stride <= curr_stride;
            prev_addr <= addr;

    end

end

endmodule

