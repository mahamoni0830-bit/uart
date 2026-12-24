
module uart_top #(parameter CLKS_PER_BIT = 434) (
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire [7:0] tx_data,

    output wire       tx,
    output wire [7:0] rx_data,
    output wire       rx_valid,
    output wire       frame_err,
    output wire       tx_busy
);

    // UART Transmitter
    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) transmitter (
        .clk(clk),
        .rst(rst),
        .start(start),
        .data(tx_data),
        .tx(tx),
        .busy(tx_busy)
    );

    // UART Receiver
    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) receiver (
        .clk(clk),
        .rst(rst),
        .rx(tx),
        .data(rx_data),
        .valid(rx_valid),
        .frame_err(frame_err)
    );

endmodule