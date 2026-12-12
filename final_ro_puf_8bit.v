`timescale 1ns/1ps
// ============================================================================
// ropuf.v  -  COMPLETE RO-PUF DESIGN (single file)
//
//   1. final_ro_puf_8bit    : 8-bit robust RO-PUF core (FSM, adaptive threshold, retry)
//   2. ro_model             : ring-oscillator simulation model
//   3. puf_authenticator    : Hamming-distance / mask based authenticator
//   4. ro_puf_auth_top      : TOP MODULE - sequencer joining 1 and 3
//
// Top module for simulation/synthesis : ro_puf_auth_top
// ============================================================================

// ============================================================
// TOP MODULE : 8-BIT ROBUST RO-PUF   (user's original logic)
// ============================================================
module final_ro_puf_8bit #(
    parameter MEASURE_CYCLES = 21,
    parameter MARGIN_PERCENT = 10,
    parameter MAX_RETRIES    = 2,

    parameter MAX_FREQ_COUNT = MEASURE_CYCLES * 12,

  parameter FREQ_COUNTER_WIDTH =
    (MAX_FREQ_COUNT <= 1) ? 1 : $clog2(MAX_FREQ_COUNT + 1)
)(
    input clk,
    input reset,
    input start,
    input [2:0] challenge,
    output reg response,
    output reg valid,
    output reg tie,
    output reg near_equal,
    output reg done,
    output reg [FREQ_COUNTER_WIDTH-1:0] count_a,
    output reg [FREQ_COUNTER_WIDTH-1:0] count_b,
    output reg [FREQ_COUNTER_WIDTH-1:0] difference,
    output reg [FREQ_COUNTER_WIDTH-1:0] threshold,
    output reg ro_enable,
    output reg retry_active,
    output reg [1:0] retry_count
);
    localparam IDLE      = 4'd0;
    localparam CLEAR     = 4'd1;
    localparam ENABLE_RO = 4'd2;
    localparam MEASURE   = 4'd3;
    localparam COMPARE   = 4'd4;
    localparam RETRY     = 4'd5;
    localparam STORE     = 4'd6;
    localparam DONE_ST   = 4'd7;
    localparam CAPTURE   = 4'd8;

    reg [3:0]  state;
    localparam MEASURE_COUNTER_WIDTH =
    (MEASURE_CYCLES <= 1) ? 1 : $clog2(MEASURE_CYCLES);
     reg [MEASURE_COUNTER_WIDTH-1:0] measure_counter;
    reg [FREQ_COUNTER_WIDTH-1:0] freq_count_a;
    reg [FREQ_COUNTER_WIDTH-1:0] freq_count_b;
    // Actual rising-edge counters for selected ring oscillators
reg edge_counter_clear;


    reg [FREQ_COUNTER_WIDTH-1:0] max_count;



   reg [FREQ_COUNTER_WIDTH-1:0] threshold_calculation;
   wire [15:0] ro_signal;
   

// Independent rising-edge counters for all 16 oscillators
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count0;
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count1;
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count2;
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count3;
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count4;
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count5;
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count6;
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count7;
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count8;
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count9;
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count10;
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count11;
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count12;
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count13;
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count14;
reg [FREQ_COUNTER_WIDTH-1:0] ro_edge_count15;



// RO0
always @(posedge ro_signal[0] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count0 <= '0;
    else ro_edge_count0 <= ro_edge_count0 + 1'b1;

// RO1
always @(posedge ro_signal[1] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count1 <= '0;
    else ro_edge_count1 <= ro_edge_count1 + 1'b1;

// RO2
always @(posedge ro_signal[2] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count2 <= '0;
    else ro_edge_count2 <= ro_edge_count2 + 1'b1;

// RO3
always @(posedge ro_signal[3] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count3 <= '0;
    else ro_edge_count3 <= ro_edge_count3 + 1'b1;

// RO4
always @(posedge ro_signal[4] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count4 <= '0;
    else ro_edge_count4 <= ro_edge_count4 + 1'b1;

// RO5
always @(posedge ro_signal[5] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count5 <= '0;
    else ro_edge_count5 <= ro_edge_count5 + 1'b1;

// RO6
always @(posedge ro_signal[6] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count6 <= '0;
    else ro_edge_count6 <= ro_edge_count6 + 1'b1;

// RO7
always @(posedge ro_signal[7] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count7 <= '0;
    else ro_edge_count7 <= ro_edge_count7 + 1'b1;

// RO8
always @(posedge ro_signal[8] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count8 <= '0;
    else ro_edge_count8 <= ro_edge_count8 + 1'b1;

// RO9
always @(posedge ro_signal[9] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count9 <= '0;
    else ro_edge_count9 <= ro_edge_count9 + 1'b1;

// RO10
always @(posedge ro_signal[10] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count10 <= '0;
    else ro_edge_count10 <= ro_edge_count10 + 1'b1;

// RO11
always @(posedge ro_signal[11] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count11 <= '0;
    else ro_edge_count11 <= ro_edge_count11 + 1'b1;

// RO12
always @(posedge ro_signal[12] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count12 <= '0;
    else ro_edge_count12 <= ro_edge_count12 + 1'b1;

// RO13
always @(posedge ro_signal[13] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count13 <= '0;
    else ro_edge_count13 <= ro_edge_count13 + 1'b1;

// RO14
always @(posedge ro_signal[14] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count14 <= '0;
    else ro_edge_count14 <= ro_edge_count14 + 1'b1;

// RO15
always @(posedge ro_signal[15] or posedge edge_counter_clear)
    if (edge_counter_clear) ro_edge_count15 <= '0;
    else ro_edge_count15 <= ro_edge_count15 + 1'b1;


    wire ro0_enable,  ro1_enable,  ro2_enable,  ro3_enable;
    wire ro4_enable,  ro5_enable,  ro6_enable,  ro7_enable;
    wire ro8_enable,  ro9_enable,  ro10_enable, ro11_enable;
    wire ro12_enable, ro13_enable, ro14_enable, ro15_enable;

    assign ro0_enable  = ro_enable && (challenge == 3'b000);
    assign ro1_enable  = ro_enable && (challenge == 3'b000);
    assign ro2_enable  = ro_enable && (challenge == 3'b001);
    assign ro3_enable  = ro_enable && (challenge == 3'b001);
    assign ro4_enable  = ro_enable && (challenge == 3'b010);
    assign ro5_enable  = ro_enable && (challenge == 3'b010);
    assign ro6_enable  = ro_enable && (challenge == 3'b011);
    assign ro7_enable  = ro_enable && (challenge == 3'b011);
    assign ro8_enable  = ro_enable && (challenge == 3'b100);
    assign ro9_enable  = ro_enable && (challenge == 3'b100);
    assign ro10_enable = ro_enable && (challenge == 3'b101);
    assign ro11_enable = ro_enable && (challenge == 3'b101);
    assign ro12_enable = ro_enable && (challenge == 3'b110);
    assign ro13_enable = ro_enable && (challenge == 3'b110);
    assign ro14_enable = ro_enable && (challenge == 3'b111);
    assign ro15_enable = ro_enable && (challenge == 3'b111);

    ro_model #(.HALF_PERIOD(2)) RO0  (.enable(ro0_enable),  .ro_out(ro_signal[0]));
    ro_model #(.HALF_PERIOD(3)) RO1  (.enable(ro1_enable),  .ro_out(ro_signal[1]));
    ro_model #(.HALF_PERIOD(3)) RO2  (.enable(ro2_enable),  .ro_out(ro_signal[2]));
    ro_model #(.HALF_PERIOD(2)) RO3  (.enable(ro3_enable),  .ro_out(ro_signal[3]));
    ro_model #(.HALF_PERIOD(2)) RO4  (.enable(ro4_enable),  .ro_out(ro_signal[4]));
    ro_model #(.HALF_PERIOD(3)) RO5  (.enable(ro5_enable),  .ro_out(ro_signal[5]));
    ro_model #(.HALF_PERIOD(3)) RO6  (.enable(ro6_enable),  .ro_out(ro_signal[6]));
    ro_model #(.HALF_PERIOD(2)) RO7  (.enable(ro7_enable),  .ro_out(ro_signal[7]));
    ro_model #(.HALF_PERIOD(2)) RO8  (.enable(ro8_enable),  .ro_out(ro_signal[8]));
    ro_model #(.HALF_PERIOD(2)) RO9  (.enable(ro9_enable),  .ro_out(ro_signal[9]));
    ro_model #(.HALF_PERIOD(2)) RO10 (.enable(ro10_enable), .ro_out(ro_signal[10]));
    ro_model #(.HALF_PERIOD(2.1)) RO11 (.enable(ro11_enable), .ro_out(ro_signal[11]));
    ro_model #(.HALF_PERIOD(2)) RO12 (.enable(ro12_enable), .ro_out(ro_signal[12]));
    ro_model #(.HALF_PERIOD(3)) RO13 (.enable(ro13_enable), .ro_out(ro_signal[13]));
    ro_model #(.HALF_PERIOD(3)) RO14 (.enable(ro14_enable), .ro_out(ro_signal[14]));
    ro_model #(.HALF_PERIOD(2)) RO15 (.enable(ro15_enable), .ro_out(ro_signal[15]));

        // ADAPTIVE THRESHOLD CALCULATION
    always @(*) begin
        if (freq_count_a >= freq_count_b)
            max_count = freq_count_a;
        else
            max_count = freq_count_b;

        if (freq_count_a >= freq_count_b)
            difference = freq_count_a - freq_count_b;
        else
            difference = freq_count_b - freq_count_a;

        threshold_calculation = (max_count * MARGIN_PERCENT) / 100;
        threshold = threshold_calculation;
    end

    // MAIN FSM
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state           <= IDLE;
            measure_counter <= 0;
            freq_count_a <= '0;
            freq_count_b <= '0;
            count_a      <= '0;
            count_b      <= '0;
            response        <= 1'b0;
            valid           <= 1'b0;
            tie             <= 1'b0;
            near_equal      <= 1'b0;
            done            <= 1'b0;
            ro_enable       <= 1'b0;
            edge_counter_clear <= 1'b1;
            retry_active    <= 1'b0;
            retry_count     <= 2'd0;
        end
        else begin
            case (state)
                IDLE: begin
                    done         <= 1'b0;
                    valid        <= 1'b0;
                    tie          <= 1'b0;
                    near_equal   <= 1'b0;
                    retry_active <= 1'b0;
                    if (start) begin
                        retry_count <= 2'd0;
                        state       <= CLEAR;
                    end
                end

                CLEAR: begin
                    ro_enable       <= 1'b0;
                    edge_counter_clear <= 1'b1;
                    measure_counter <= '0;
                    freq_count_a    <= '0;
                    freq_count_b    <= '0;
                    count_a         <= '0;
                    count_b         <= '0;
                    response        <= 1'b0;
                    valid           <= 1'b0;
                    tie             <= 1'b0;
                    near_equal      <= 1'b0;
                    state           <= ENABLE_RO;
                end

                ENABLE_RO: begin
                    ro_enable       <= 1'b1;
                    edge_counter_clear <= 1'b0;
                    measure_counter <= '0;
                    freq_count_a    <= '0;
                    freq_count_b    <= '0;
                    state           <= MEASURE;
                end

                MEASURE: begin
    if (measure_counter < MEASURE_CYCLES-1) begin
        measure_counter <= measure_counter + 1'b1;
    end
    else begin
        ro_enable <= 1'b0;
        state     <= CAPTURE;
    end
end

               
CAPTURE: begin
    case (challenge)
        3'b000: begin
            freq_count_a <= ro_edge_count0;
            freq_count_b <= ro_edge_count1;
        end
        3'b001: begin
            freq_count_a <= ro_edge_count2;
            freq_count_b <= ro_edge_count3;
        end
        3'b010: begin
            freq_count_a <= ro_edge_count4;
            freq_count_b <= ro_edge_count5;
        end
        3'b011: begin
            freq_count_a <= ro_edge_count6;
            freq_count_b <= ro_edge_count7;
        end
        3'b100: begin
            freq_count_a <= ro_edge_count8;
            freq_count_b <= ro_edge_count9;
        end
        3'b101: begin
            freq_count_a <= ro_edge_count10;
            freq_count_b <= ro_edge_count11;
        end
        3'b110: begin
            freq_count_a <= ro_edge_count12;
            freq_count_b <= ro_edge_count13;
        end
        3'b111: begin
            freq_count_a <= ro_edge_count14;
            freq_count_b <= ro_edge_count15;
        end
    endcase

    state <= COMPARE;
end

                COMPARE: begin
                    count_a <= freq_count_a;
                    count_b <= freq_count_b;

                    if (freq_count_a == freq_count_b) begin
                        response     <= 1'b0;
                        valid        <= 1'b0;
                        tie          <= 1'b1;
                        near_equal   <= 1'b0;
                        retry_active <= 1'b1;
                        state        <= RETRY;
                    end
                    else begin
                        if (difference > threshold) begin
                            near_equal   <= 1'b0;
                            tie          <= 1'b0;
                            valid        <= 1'b1;
                            retry_active <= 1'b0;
                            if (freq_count_a > freq_count_b)
                                response <= 1'b1;
                            else
                                response <= 1'b0;
                            state <= STORE;
                        end
                        else begin
                            response     <= 1'b0;
                            valid        <= 1'b0;
                            tie          <= 1'b0;
                            near_equal   <= 1'b1;
                            retry_active <= 1'b1;
                            state        <= RETRY;
                        end
                    end
                end

                RETRY: begin
                    if (retry_count < MAX_RETRIES) begin
                        retry_count <= retry_count + 1'b1;
                        state       <= CLEAR;
                    end
                    else begin
                        valid        <= 1'b0;
                        retry_active <= 1'b0;
                        state        <= DONE_ST;
                    end
                end

                STORE: begin
                    count_a      <= freq_count_a;
                    count_b      <= freq_count_b;
                    retry_active <= 1'b0;
                    state        <= DONE_ST;
                end

                DONE_ST: begin
                    done  <= 1'b1;
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule

// ============================================================
// SUPPORTING MODULE : RO MODEL (simulation only)
// ============================================================
/* verilator lint_off DECLFILENAME */
module ro_model #(
    parameter HALF_PERIOD = 2
)(
    input enable,
    output reg ro_out
);
    initial begin
        ro_out = 1'b0;
    end
    always begin
        if (enable) begin
            #(HALF_PERIOD);
            ro_out = ~ro_out;
        end
        else begin
            #1;
            ro_out = 1'b0;
        end
    end
endmodule
/* verilator lint_on DECLFILENAME */
// ============================================================
// AUTHENTICATOR
// ============================================================

module puf_authenticator #(
    parameter [7:0] GOLDEN_RESPONSE = 8'b10100010,
    parameter [7:0] EXPECTED_VALID_MASK = 8'b11110011,
    parameter [7:0] EXPECTED_TIE_MASK = 8'b00001000,
    parameter [7:0] EXPECTED_NEAR_EQUAL_MASK = 8'b00000100
)
(
    input [7:0] response_bits,
    input [7:0] valid_mask,
    input [7:0] tie_mask,
    input [7:0] near_equal_mask,
    output authenticated,
    output [3:0] hamming_distance
);
    wire [7:0] diff;

    assign diff = response_bits ^ GOLDEN_RESPONSE;

    assign hamming_distance =
        {3'b000, diff[0]} +
        {3'b000, diff[1]} +
        {3'b000, diff[2]} +
        {3'b000, diff[3]} +
        {3'b000, diff[4]} +
        {3'b000, diff[5]} +
        {3'b000, diff[6]} +
        {3'b000, diff[7]};

    assign authenticated =
        (hamming_distance == 4'd0) &&
        (valid_mask      == EXPECTED_VALID_MASK) &&
        (tie_mask        == EXPECTED_TIE_MASK) &&
        (near_equal_mask == EXPECTED_NEAR_EQUAL_MASK);
endmodule

// ============================================================================
// TOP MODULE : RO-PUF + AUTHENTICATOR  (integrated)
// ============================================================================
//
// final_ro_puf_8bit and puf_authenticator are used EXACTLY as they are.
// This file only adds the glue between them:
//
//   start_auth
//       |
//       v
//   +--------------------+   challenge(3b)   +-------------------+
//   |  Challenge         | ----------------> |  final_ro_puf_8bit|
//   |  Sequencer FSM     | <---------------- |  (unchanged)      |
//   |  (0 -> 7)          |  response/valid/  +-------------------+
//   |                    |  tie/near/done
//   |  stores each bit   |
//   |  into 4 registers  |   response_bits[7:0]
//   +--------------------+   valid_mask[7:0]       +-------------------+
//            |               tie_mask[7:0]     --> | puf_authenticator |--> authenticated
//            +-------------- near_equal_mask[7:0]  | (unchanged)       |--> hamming_distance
//                                                  +-------------------+
//
// Bit mapping (same as your original testbench):
//   challenge 000 -> bit 7   ...   challenge 111 -> bit 0
//
// Usage:
//   1. Pulse start_auth for one clock.
//   2. busy goes high; the 8 challenges run automatically.
//   3. auth_done goes high (and stays high until the next start_auth).
//   4. Read authenticated / hamming_distance.
// ============================================================================
module ro_puf_auth_top #(
    parameter MEASURE_CYCLES = 21,
    parameter MARGIN_PERCENT = 10,
    parameter MAX_RETRIES    = 2,

    parameter [7:0] GOLDEN_RESPONSE = 8'b10100010,
    parameter [7:0] EXPECTED_VALID_MASK = 8'b11110011,
    parameter [7:0] EXPECTED_TIE_MASK = 8'b00001000,
    parameter [7:0] EXPECTED_NEAR_EQUAL_MASK = 8'b00000100,

    parameter MAX_FREQ_COUNT = MEASURE_CYCLES * 12,
    parameter FREQ_COUNTER_WIDTH =
        (MAX_FREQ_COUNT <= 1) ? 1 : $clog2(MAX_FREQ_COUNT + 1)
)(
    input  wire        clk,
    input  wire        reset,
    input  wire        start_auth,

    // ---- run status --------------------------------------------------------
    output reg         busy,
    output reg         auth_done,

    // ---- authentication result --------------------------------------------
    output wire        authenticated,
    output wire [3:0]  hamming_distance,

    // ---- collected 8-bit response + masks ---------------------------------
    output reg  [7:0]  response_bits,
    output reg  [7:0]  valid_mask,
    output reg  [7:0]  tie_mask,
    output reg  [7:0]  near_equal_mask,

    // ---- per-challenge debug (bit_done pulses once per finished challenge) -
    output reg         bit_done,
    output reg  [2:0]  last_challenge,
    output reg         last_response,
    output reg         last_valid,
    output reg         last_tie,
    output reg         last_near_equal,
    output reg [FREQ_COUNTER_WIDTH-1:0] last_count_a,
    output reg [FREQ_COUNTER_WIDTH-1:0] last_count_b,
    output reg [FREQ_COUNTER_WIDTH-1:0] last_difference,
    output reg [FREQ_COUNTER_WIDTH-1:0] last_threshold,
    output reg [1:0] last_retry_count
);

    // ------------------------------------------------------------------------
    // Sequencer states
    // ------------------------------------------------------------------------
    localparam S_IDLE   = 2'd0;   // waiting for start_auth
    localparam S_LAUNCH = 2'd1;   // raise start for the RO-PUF
    localparam S_HOLD   = 2'd2;   // drop start (one-clock pulse)
    localparam S_WAIT   = 2'd3;   // wait for RO-PUF done, then capture

    reg [1:0] seq_state;
    reg [2:0] cur_challenge;
    reg       puf_start;

    // ------------------------------------------------------------------------
    // RO-PUF connections
    // ------------------------------------------------------------------------
    wire        puf_response;
    wire        puf_valid;
    wire        puf_tie;
    wire        puf_near_equal;
    wire        puf_done;
    wire        puf_ro_enable_unused;
   wire        puf_retry_active_unused;
    wire [FREQ_COUNTER_WIDTH-1:0] puf_count_a;
    wire [FREQ_COUNTER_WIDTH-1:0] puf_count_b;
    wire [FREQ_COUNTER_WIDTH-1:0] puf_difference;
    wire [FREQ_COUNTER_WIDTH-1:0] puf_threshold;
    wire [1:0]  puf_retry_count;

    final_ro_puf_8bit #(
        .FREQ_COUNTER_WIDTH(FREQ_COUNTER_WIDTH),
        .MEASURE_CYCLES(MEASURE_CYCLES),
        .MARGIN_PERCENT(MARGIN_PERCENT),
        .MAX_RETRIES   (MAX_RETRIES)
    ) u_ro_puf (
        .clk         (clk),
        .reset       (reset),
        .start       (puf_start),
        .challenge   (cur_challenge),
        .response    (puf_response),
        .valid       (puf_valid),
        .tie         (puf_tie),
        .near_equal  (puf_near_equal),
        .done        (puf_done),
        .ro_enable   (puf_ro_enable_unused),
        .retry_active(puf_retry_active_unused),
        .count_a     (puf_count_a),
        .count_b     (puf_count_b),
        .difference  (puf_difference),
        .threshold   (puf_threshold),
        .retry_count (puf_retry_count)
    );

    // ------------------------------------------------------------------------
    // Authenticator connection
    // ------------------------------------------------------------------------
   puf_authenticator #(
    .GOLDEN_RESPONSE(GOLDEN_RESPONSE),
    .EXPECTED_VALID_MASK(EXPECTED_VALID_MASK),
    .EXPECTED_TIE_MASK(EXPECTED_TIE_MASK),
    .EXPECTED_NEAR_EQUAL_MASK(EXPECTED_NEAR_EQUAL_MASK)
) u_auth (
    .response_bits(response_bits),
    .valid_mask(valid_mask),
    .tie_mask(tie_mask),
    .near_equal_mask(near_equal_mask),
    .authenticated(authenticated),
    .hamming_distance(hamming_distance)
);

    // ------------------------------------------------------------------------
    // Challenge sequencer
    //
    // The RO-PUF's done pulse lasts one clock, and valid/tie/near_equal are
    // still held on the edge where done is seen, so capturing in S_WAIT with
    // "if (puf_done)" reads the correct values.
    // ------------------------------------------------------------------------
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            seq_state        <= S_IDLE;
            cur_challenge    <= 3'd0;
            puf_start        <= 1'b0;
            busy             <= 1'b0;
            auth_done        <= 1'b0;
            response_bits    <= 8'd0;
            valid_mask       <= 8'd0;
            tie_mask         <= 8'd0;
            near_equal_mask  <= 8'd0;
            bit_done         <= 1'b0;
            last_challenge   <= 3'd0;
            last_response    <= 1'b0;
            last_valid       <= 1'b0;
            last_tie         <= 1'b0;
            last_near_equal  <= 1'b0;
            last_count_a     <= '0;
            last_count_b     <= '0;
            last_difference  <= '0;
            last_threshold   <= '0;
            last_retry_count <= 2'd0;
        end
        else begin
            bit_done <= 1'b0;   // default: one-clock pulse

            case (seq_state)

                S_IDLE: begin
                    puf_start <= 1'b0;
                    if (start_auth) begin
                        cur_challenge   <= 3'd0;
                        response_bits   <= 8'd0;
                        valid_mask      <= 8'd0;
                        tie_mask        <= 8'd0;
                        near_equal_mask <= 8'd0;
                        auth_done       <= 1'b0;
                        busy            <= 1'b1;
                        seq_state       <= S_LAUNCH;
                    end
                end

                S_LAUNCH: begin
                    puf_start <= 1'b1;
                    seq_state <= S_HOLD;
                end

                S_HOLD: begin
                    puf_start <= 1'b0;
                    seq_state <= S_WAIT;
                end

                S_WAIT: begin
                    if (puf_done) begin
                        // store this challenge's bit (000 -> bit7 ... 111 -> bit0)
                        response_bits  [3'd7 - cur_challenge] <= puf_response;
                        valid_mask     [3'd7 - cur_challenge] <= puf_valid;
                        tie_mask       [3'd7 - cur_challenge] <= puf_tie;
                        near_equal_mask[3'd7 - cur_challenge] <= puf_near_equal;

                        // debug snapshot
                        bit_done         <= 1'b1;
                        last_challenge   <= cur_challenge;
                        last_response    <= puf_response;
                        last_valid       <= puf_valid;
                        last_tie         <= puf_tie;
                        last_near_equal  <= puf_near_equal;
                        last_count_a     <= puf_count_a;
                        last_count_b     <= puf_count_b;
                        last_difference  <= puf_difference;
                        last_threshold   <= puf_threshold;
                        last_retry_count <= puf_retry_count;

                        if (cur_challenge == 3'd7) begin
                            busy      <= 1'b0;
                            auth_done <= 1'b1;
                            seq_state <= S_IDLE;
                        end
                        else begin
                            cur_challenge <= cur_challenge + 3'd1;
                            seq_state     <= S_LAUNCH;
                        end
                    end
                end

                default: seq_state <= S_IDLE;
            endcase
        end
    end

endmodule
