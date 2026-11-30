`timescale 1ns / 1ps

// Run with Wrapper.v and the processor components. The loop replaces IROM.
module test_Wrapper_branch_switch;
    reg CLK = 0, RESET = 1;
    reg [15:0] DIP = 0;
    integer i;

    Wrapper dut (
        .DIP(DIP), .PB(3'b0), .UART_TX_ready(1'b1), .UART_RX(8'b0),
        .UART_RX_valid(1'b0), .ACCEL_Data(32'b0), .ACCEL_DReady(1'b0),
        .RESET(RESET), .CLK(CLK)
    );

    always #5 CLK = ~CLK;
    always @(posedge CLK)
        if (!RESET && dut.MemWrite_out !== 0)
            $fatal(1, "Switch toggle allowed a wrong-path store");

    task set_switch;
        input enabled;
        begin
            @(negedge CLK);
            DIP[15] = enabled;
            #1;
            if (dut.RV1.BPEnable !== !enabled)
                $fatal(1, "Switch bypassed the synchronizer");
            @(posedge CLK);
            #1;
            if (dut.RV1.BPEnable !== !enabled)
                $fatal(1, "Switch crossed in fewer than two clocks");
            @(posedge CLK);
            #1;
            if (dut.RV1.BPEnable !== enabled)
                $fatal(1, "Switch did not cross after two clocks");
            repeat (20) @(negedge CLK);
            if (enabled && (dut.PC !== 32'h00400000 ||
                dut.RV1.PredictTaken_E !== 1 || dut.RV1.Redirect_E !== 0))
                $fatal(1, "Physical switch did not enable prediction");
            if (!enabled && dut.RV1.PredictTaken_F !== 0)
                $fatal(1, "Physical switch did not disable prediction");
        end
    endtask

    initial begin
        #1;
        for (i = 0; i < 128; i = i + 1)
            dut.IROM[i] = 32'h00000013;
        dut.IROM[0] = 32'h00000063; // beq x0,x0,0
        dut.IROM[1] = 32'h00002023; // Wrong-path sw x0,0(x0).
        repeat (3) @(negedge CLK);
        RESET = 0;
        set_switch(1);
        set_switch(0);
        DIP[0] = 1;
        repeat (3) @(negedge CLK);
        if (dut.RV1.BPEnable !== 0)
            $fatal(1, "Another DIP switch changed the predictor mode");
        set_switch(1);
        $display("PASS: SW15 enables/disables prediction through two synchronizer stages during execution");
        $finish;
    end

    initial begin
        #3000;
        $fatal(1, "Simulation timeout");
    end
endmodule
