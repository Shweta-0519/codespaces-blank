/* Module interface, simplified behavioral model of DVFS */
module dvfs_controller #(
    parameter int TIMEOUT_LIMIT = 100)
    (
        input logic clk,
        input logic rst_n,

        //DVFS request interface
        input logic dvfs_req,               //initiate DVFS transition
        input logic [1:0]   target_pstate,  //requested performance state

        //Voltage regulator interface
        output logic    voltage_req,        //requests voltage adjustment
        input logic voltage_ready,          //voltage regulator acknowledges

        //PLL interface
        output logic    pll_freq_req,       //requests PLL frequency change
        input logic pll_locked,             //indicates PLL has locked

        //Completion and Error Status
        output logic    dvfs_done,              // transition completed
        output logic    dvfs_error,             // Error/timeout indication
        output logic [1:0]  current_pstate      // current performance state

);

    /* FSM state definitions min. 7 state require atleast 3 bits */
typedef enum logic [2:0] {
    IDLE,                   //wait for DVFS request
    VOLTAGE_CHANGE,         //initiate voltage adjustment
    WAIT_VOLTAGE_READY,     //wait for reguator acknowledgement
    PLL_CHANGE,             //initiate frequency adjustment
    WAIT_PLL_LOCK,          //wait for PLL lock
    DVFS_COMPLETE,          //indicate successful transition
    ERROR                   //Report failure
} state_t;

state_t current_state, next_state;

/* Internal registers, timeout_counter to count clock cycles 
while waiting for voltage ready otr PLL_lock acknowledgement.
requested_pstate to store the target performance state received 
with the DVFS request */
logic[31:0] timeout_counter;    /* counts*/
logic[1:0]  requested_pstate;

/* Sequential logic for state and register updates. Registers update together at the 
clock edge, using the values sampled before update. Non-blocking assignment prevents 
race condition, it schedules the update for the current simulation time step. */

always_ff @(posedge clk or negedge rst_n) begin

    if(!rst_n) begin
        current_state <= IDLE;
        timeout_counter <= '0;
        requested_pstate <= '0;
        current_pstate <= '0;
    end

    else begin
        current_state <= next_state;

        if (dvfs_req && current_state == IDLE)
            requested_pstate <= target_pstate;

        if (current_state == WAIT_VOLTAGE_READY || 
            current_state == WAIT_PLL_LOCK)
            timeout_counter <= timeout_counter + 1'b1;
        else
            timeout_counter <= '0;

        if (current_state == DVFS_COMPLETE)
            current_pstate <= requested_pstate;
    end
end
 
 /* Combinational logic for Next-state generation */
 always_comb begin
    next_state = current_state;         //prevents unintended latch inference

    case (current_state)

        IDLE: begin
            if (dvfs_req)
                next_state = VOLTAGE_CHANGE;
        end

        VOLTAGE_CHANGE: begin
            next_state = WAIT_VOLTAGE_READY;
        end
        
        WAIT_VOLTAGE_READY: begin
            if (voltage_ready)
                next_state = PLL_CHANGE;
            else if (timeout_counter >= TIMEOUT_LIMIT)
                next_state = ERROR;
        end

        PLL_CHANGE: begin
            next_state = WAIT_PLL_LOCK;
        end

        WAIT_PLL_LOCK: begin
            if (pll_locked)
                next_state = DVFS_COMPLETE;
            else if (timeout_counter >= TIMEOUT_LIMIT)
                next_state = ERROR;
        end

        DVFS_COMPLETE: begin
            next_state = IDLE;
        end

        ERROR: begin
            next_state = IDLE;
        end
        
        default: begin
            next_state = IDLE;
        end

    endcase
end

/* Output decoding (will use Moore FSM output logic).
Handshake requests should remain asserted from request 
generate through waiting for acknowledgement */

always_comb begin

    //Default output values
    voltage_req = 1'b0;
    pll_freq_req = 1'b0;
    dvfs_done = 1'b0;
    dvfs_error = 1'b0;

    case (current_state)

        VOLTAGE_CHANGE, WAIT_VOLTAGE_READY: begin
            voltage_req = 1'b1;
        end

        PLL_CHANGE, WAIT_PLL_LOCK: begin
            pll_freq_req = 1'b1;
        end

        DVFS_COMPLETE: begin
            dvfs_done = 1'b1;
        end

        ERROR: begin
            dvfs_error = 1'b1;
        end

        default: begin
            // Keep default outputs
        end

    endcase
end
          



endmodule