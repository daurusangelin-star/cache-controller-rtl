`timescale 1ns/1ps

module cache_controller(

    input logic clk,
    input logic rst,

    input logic cpu_req_valid,

    input logic way0_hit,
    input logic way1_hit,

    output logic cpu_resp_valid
);

typedef enum logic [1:0] {
    IDLE,
    CHECK,
    MISS_WAIT
} state_t;

state_t state;

logic [2:0] mem_counter;

logic [31:0] hit_count;
logic [31:0] miss_count;

always_ff @(posedge clk or posedge rst) begin

    if(rst) begin
        state <= IDLE;
        cpu_resp_valid <= 0;
        mem_counter <= 0;
        hit_count <= 0;
        miss_count <= 0;
    end

    else begin

        cpu_resp_valid <= 0;

        case(state)

        IDLE:
            if(cpu_req_valid)
                state <= CHECK;

        CHECK:
        
            if(way0_hit || way1_hit) begin
                hit_count <= hit_count + 1;
                cpu_resp_valid <= 1;
                state <= IDLE;
            end
            else begin
                miss_count <= miss_count + 1;
                mem_counter <= 3;
                state <= MISS_WAIT;
            end
        

        MISS_WAIT:
        
            if(mem_counter == 0) begin
                cpu_resp_valid <= 1;
                state <= IDLE;
            end
            else
                mem_counter <= mem_counter - 1;

        endcase

    end

end

endmodule
