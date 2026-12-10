`timescale 1ns/1ps

module tb_dvfs_controller;

    // Clock and reset
    logic clk;
    logic rst_n;

    // DVFS request interface
    logic dvfs_req;
    logic [1:0] target_pstate;

    // Voltage regulator interface
    logic voltage_req;
    logic voltage_ready;

    // PLL interface
    logic pll_freq_req;
    logic pll_locked;

    // Status signals
    logic dvfs_done;
    logic dvfs_error;
    logic [1:0] current_pstate;

    // Clock generation: 10 ns period
    initial begin
        clk = 1'b0;             //initialize the clock to low
        forever #5 clk = ~clk;  //toggle clock with simulation delay of 5 time units
    end

/* "DUT instantiation" .clk [DUT/hardware clock input]
(clk) [Testbench-generated clock signal]  */

dvfs_controller #(
    .TIMEOUT_LIMIT(10)
) dut (
    .clk                    (clk),
    .rst_n                  (rst_n),

    .dvfs_req               (dvfs_req),
    .target_pstate          (target_pstate),

    .voltage_req            (voltage_req),
    .voltage_ready          (voltage_ready),

    .pll_freq_req           (pll_freq_req),
    .pll_locked             (pll_locked),

    .dvfs_done              (dvfs_done),
    .dvfs_error             (dvfs_error),
    .current_pstate         (current_pstate)
);

/* Reset and input initialization task. Define a reusable task [apply_reset]. 'automatic' gives 
each task invocation its own storage for local variables, which helps
in concurrent task execution */  

task automatic apply_reset();       

    rst_n           = 1'b0;         /* Asserts active low reset */
    dvfs_req        = 1'b0;         /* No dvfs request initially */
    target_pstate   = 2'b00;         /* initial target P-state */
    voltage_ready   = 1'b0;         
    pll_locked      = 1'b0;

    repeat (2) @(posedge clk);      /* wait for 2 rising clock edge */

    @(negedge clk);
    rst_n = 1'b1;           /* Reset release */

    @(posedge clk);

endtask

/* Test 1: Successful DVFS transition
What this test will verify
DVFS request is accepted.
Voltage request is asserted and acknowledged.
PLL frequency request is asserted.
PLL lock acknowledgement is received.
DVFS completion is reported.
Current P-state changes to P1.
One important verification detail: This test uses event-driven synchronization (wait) 
rather than assuming fixed clock-cycle delays. */

/* Though our DUT samples inputs on the positive edge, here using 
negedge clk gives input (signals) time to settle before the DUT samples 
these inputs on the next positive edge.  */

task automatic test_dvfs_success();

    $display("\n--- TEST 1: DVFS p0 to p1 ---");

    apply_reset();

    //Request transition to p1
    @(negedge clk);
    target_pstate = 2'b01;
    dvfs_req = 1'b1;

    //wait for voltage request
    wait (voltage_req == 1'b1);

    @(negedge clk);
    dvfs_req = 1'b0;
    voltage_ready = 1'b1;

    // wait for PLL freq request
    wait (pll_freq_req == 1'b1);

    @(negedge clk);
    voltage_ready = 1'b0;
    pll_locked = 1'b1;

// Wait for transition completion
    wait (dvfs_done == 1'b1);

    @(posedge clk);
    #1;
    pll_locked = 1'b0;
    $display("DEBUG: current_pstate = %b", current_pstate);
    $display("DEBUG: requested_pstate = %b", dut.requested_pstate);
    $display("DEBUG: dvfs_done = %b", dvfs_done);
    $display("DEBUG: dvfs_error = %b", dvfs_error);
    if (current_pstate == 2'b01 && dvfs_error == 1'b0)
        $display("TEST 1 passed: DVFS transition succesful");
    else
        $error("TEST 1 failed: Incorrect DVFS status");
    
endtask

// Testbench execution
initial begin

    test_dvfs_success();

    $display("\n-- All test completed --");

    #20;
    $finish;
end

initial begin
    #10000;
    $error("WATCHDOG timeout: Simulation didn't complete");
    $finish;
end

endmodule