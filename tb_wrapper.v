`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.10.2026 03:27:08
// Design Name: 
// Module Name: tb_wrapper
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps

module tb_Wrapper;

    // ================================================================
    // Testbench inputs
    // ================================================================

    reg  [15:0] DIP;
    reg  [2:0]  PB;

    reg         UART_TX_ready;
    reg  [7:0]  UART_RX;
    reg         UART_RX_valid;

    reg  [31:0] ACCEL_Data;
    reg         ACCEL_DReady;

    reg         RESET;
    reg         CLK;

    // ================================================================
    // Testbench outputs
    // ================================================================

    wire [7:0]  LED_OUT;
    wire [6:0]  LED_PC;
    wire [31:0] SEVENSEGHEX;
    wire [7:0]  UART_TX;
    wire        UART_TX_valid;
    wire        UART_RX_ack;

    wire        OLED_Write;
    wire [6:0]  OLED_Col;
    wire [5:0]  OLED_Row;
    wire [23:0] OLED_Data;

    // ================================================================
    // Instantiate Wrapper
    // ================================================================

    Wrapper #(
        .N_LEDs_OUT(8),
        .N_DIPs(16),
        .N_PBs(3)
    ) dut (
        .DIP(DIP),
        .PB(PB),
        .LED_OUT(LED_OUT),
        .LED_PC(LED_PC),
        .SEVENSEGHEX(SEVENSEGHEX),
        .UART_TX(UART_TX),
        .UART_TX_ready(UART_TX_ready),
        .UART_TX_valid(UART_TX_valid),
        .UART_RX(UART_RX),
        .UART_RX_valid(UART_RX_valid),
        .UART_RX_ack(UART_RX_ack),
        .OLED_Write(OLED_Write),
        .OLED_Col(OLED_Col),
        .OLED_Row(OLED_Row),
        .OLED_Data(OLED_Data),
        .ACCEL_Data(ACCEL_Data),
        .ACCEL_DReady(ACCEL_DReady),
        .RESET(RESET),
        .CLK(CLK)
    );

    // ================================================================
    // Clock
    // 10 ns period = 100 MHz
    // ================================================================

    initial begin
        CLK = 1'b0;

        forever #5 CLK = ~CLK;
    end

    // ================================================================
    // Main stimulus
    // ================================================================

    initial begin

        // ------------------------------------------------------------
        // Initial values
        // ------------------------------------------------------------

        DIP            = 16'h0000;
        PB             = 3'b000;

        UART_TX_ready  = 1'b1;
        UART_RX        = 8'h00;
        UART_RX_valid  = 1'b0;

        ACCEL_Data     = 32'h0000_0000;
        ACCEL_DReady   = 1'b0;

        RESET          = 1'b1;

        // Hold reset for several cycles
        #50;

        RESET = 1'b0;

        // ------------------------------------------------------------
        // Allow processor to execute
        // ------------------------------------------------------------

        // Change DIP switches later if your program reads them.
        #1000;

        DIP = 16'h1234;

        #1000;

        DIP = 16'hABCD;

        #1000;

    end

endmodule
