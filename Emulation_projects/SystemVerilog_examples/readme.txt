Test -- Expected result
Reset --  FSM enters IDLE
Normal DVFS request -- Transition completes
Delayed voltage acknowledgement -- Request remains HIGH
Delayed PLL lock -- Request remains HIGH
Voltage timeout -- Error asserted
PLL timeout -- Error asserted
Reset during transition -- Controller returns to IDLE

Testbench → DUT
[Testbench
logic clk;
Clock generator: forever #5 clk = ~clk;]
        |
        |
(Clock signal connection)
[DUT – dvfs_controller
input logic clk;]

1. .TIMEOUT_LIMIT(10) – Parameter override. We are overriding the RTL module's default parameter value (100) with 10 for this simulation.
2. .clk(clk) – Named 'signal connection' or 'port mapping'. We are connecting the testbench-generated clock signal to the DUT's clock input port.


Our expected DVFS test flow is:
Initialize clock and signals.
Instantiate the DVFS controller (DUT).
Apply reset.
Request DVFS transition (P0 → P1).
Wait for transition completion.
Check the resulting operating point.
Print PASS or FAIL.
Finish simulation.