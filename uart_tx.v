module uart_tx #(parameter CLKS_PER_BIT = 434) (   // 50 MHz / 115200
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire [7:0] data,
    output reg        tx,
    output reg        busy
);

    localparam IDLE = 2'd0, START = 2'd1, DATA = 2'd2, STOP = 2'd3;

    reg [1:0]  state;
    reg [15:0] cnt;
    reg [2:0]  idx;
    reg [7:0]  shift;

    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE; tx <= 1'b1; busy <= 1'b0;
            cnt <= 0; idx <= 0; shift <= 0;
        end else begin
            case (state)
                IDLE: begin
                    tx <= 1'b1; busy <= 1'b0; cnt <= 0; idx <= 0;
                    if (start) begin
                        shift <= data; busy <= 1'b1; state <= START;
                    end
                end

                START: begin
                    tx <= 1'b0;
                    if (cnt == CLKS_PER_BIT-1) begin
                        cnt <= 0; state <= DATA;
                    end else
                        cnt <= cnt + 1'b1;
                end

                DATA: begin
                    tx <= shift[idx];              // LSB first
                    if (cnt == CLKS_PER_BIT-1) begin
                        cnt <= 0;
                        if (idx == 3'd7) state <= STOP;
                        else idx <= idx + 1'b1;
                    end else
                        cnt <= cnt + 1'b1;
                end

                STOP: begin
                    tx <= 1'b1;
                    if (cnt == CLKS_PER_BIT-1) begin
                        cnt <= 0; state <= IDLE;
                    end else
                        cnt <= cnt + 1'b1;
                end
            endcase
        end
    end

endmodule