`timescale 1ns/1ps
// ============================================================================
// TESTBENCH : 8-BIT ROBUST RO-PUF + AUTHENTICATOR TOP
// ============================================================================
//
// PART 1 - Main report (same output format as the original testbench)
//          TEST 1..8 : one line per challenge
//          masks, expected values, authentication check, RESULT = PASS/FAIL
//
// PART 2 - Additional system tests (compact PASS/FAIL lines)
//          A : reset state
//          B : repeatability (10 runs)
//          C : extra start_auth while busy is ignored
//          D : reset in the middle of a run, then recover
//          E : authenticator rejects wrong / cloned responses
//
// Run:
//   iverilog -g2012 -Wall -s tb_ro_puf_auth_top -o sim ropuf.v ropuf_tb.v
//   vvp sim
//   gtkwave ro_puf_auth_top.vcd
// ============================================================================
module tb_ro_puf_auth_top;

    // ------------------------------------------------------------------------
    // Parameters / golden values
    // ------------------------------------------------------------------------
    localparam MEASURE_CYCLES = 21;
    localparam MARGIN_PERCENT = 10;
    localparam MAX_RETRIES    = 2;

    localparam MAX_FREQ_COUNT = MEASURE_CYCLES * 12;

    localparam FREQ_COUNTER_WIDTH =
    (MAX_FREQ_COUNT <= 1) ? 1 : $clog2(MAX_FREQ_COUNT + 1);

    localparam TIMEOUT_CYCLES = 3000;

  localparam [7:0] GOLDEN_RESPONSE = 8'b10100010;
localparam [7:0] EXP_VALID_MASK  = 8'b11110011;
localparam [7:0] EXP_TIE_MASK    = 8'b00001000;
localparam [7:0] EXP_NEAR_MASK   = 8'b00000100;

    // ------------------------------------------------------------------------
    // DUT signals
    // ------------------------------------------------------------------------
    reg         clk;
    reg         reset;
    reg         start_auth;

    wire        busy;
    wire        auth_done;
    wire        authenticated;
    wire [3:0]  hamming_distance;
    wire [7:0]  response_bits;
    wire [7:0]  valid_mask;
    wire [7:0]  tie_mask;
    wire [7:0]  near_equal_mask;

    wire        bit_done;
    wire [2:0]  last_challenge;
    wire        last_response;
    wire        last_valid;
    wire        last_tie;
    wire        last_near_equal;
    wire [FREQ_COUNTER_WIDTH-1:0] last_count_a;
    wire [FREQ_COUNTER_WIDTH-1:0] last_count_b;
    wire [FREQ_COUNTER_WIDTH-1:0] last_difference;
    wire [FREQ_COUNTER_WIDTH-1:0] last_threshold;
    wire [1:0]  last_retry_count;

  
   ro_puf_auth_top #(
    .MEASURE_CYCLES(MEASURE_CYCLES),
    .MARGIN_PERCENT(MARGIN_PERCENT),
    .MAX_RETRIES(MAX_RETRIES),
    .GOLDEN_RESPONSE(GOLDEN_RESPONSE),
    .EXPECTED_VALID_MASK(EXP_VALID_MASK),
    .EXPECTED_TIE_MASK(EXP_TIE_MASK),
    .EXPECTED_NEAR_EQUAL_MASK(EXP_NEAR_MASK)
) DUT (
        .clk             (clk),
        .reset           (reset),
        .start_auth      (start_auth),
        .busy            (busy),
        .auth_done       (auth_done),
        .authenticated   (authenticated),
        .hamming_distance(hamming_distance),
        .response_bits   (response_bits),
        .valid_mask      (valid_mask),
        .tie_mask        (tie_mask),
        .near_equal_mask (near_equal_mask),
        .bit_done        (bit_done),
        .last_challenge  (last_challenge),
        .last_response   (last_response),
        .last_valid      (last_valid),
        .last_tie        (last_tie),
        .last_near_equal (last_near_equal),
        .last_count_a    (last_count_a),
        .last_count_b    (last_count_b),
        .last_difference (last_difference),
        .last_threshold  (last_threshold),
        .last_retry_count(last_retry_count)
    );

    // ------------------------------------------------------------------------
    // Stand-alone authenticator instance (for SYS TEST E - driven by the TB)
    // ------------------------------------------------------------------------
    reg  [7:0] u_resp, u_valid, u_tie, u_near;
    wire       u_auth;
    wire [3:0] u_hd;

    puf_authenticator #(
    .GOLDEN_RESPONSE(GOLDEN_RESPONSE),
    .EXPECTED_VALID_MASK(EXP_VALID_MASK),
    .EXPECTED_TIE_MASK(EXP_TIE_MASK),
    .EXPECTED_NEAR_EQUAL_MASK(EXP_NEAR_MASK)
) U_AUTH (
        .response_bits   (u_resp),
        .valid_mask      (u_valid),
        .tie_mask        (u_tie),
        .near_equal_mask (u_near),
        .authenticated   (u_auth),
        .hamming_distance(u_hd)
    );

    // ------------------------------------------------------------------------
    // Clock, VCD
    // ------------------------------------------------------------------------
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("ro_puf_auth_top.vcd");
        $dumpvars(0, tb_ro_puf_auth_top);
    end

    // ------------------------------------------------------------------------
    // Expected per-challenge values
    // ------------------------------------------------------------------------
    reg [FREQ_COUNTER_WIDTH-1:0] exp_a [0:7];
reg [FREQ_COUNTER_WIDTH-1:0] exp_b [0:7];
reg [FREQ_COUNTER_WIDTH-1:0] exp_d [0:7];
reg [FREQ_COUNTER_WIDTH-1:0] exp_t [0:7];
    reg        exp_resp  [0:7];
    reg        exp_valid [0:7];
    reg        exp_tie   [0:7];
    reg        exp_near  [0:7];
    reg [1:0]  exp_retry [0:7];

    task set_exp;
        input [2:0]  ch;
        input [FREQ_COUNTER_WIDTH-1:0] a, b, d, t;
        input        r, v, ti, ne;
        input [1:0]  rt;
        begin
            exp_a[ch] = a;    exp_b[ch] = b;    exp_d[ch] = d;    exp_t[ch] = t;
            exp_resp[ch] = r; exp_valid[ch] = v; exp_tie[ch] = ti; exp_near[ch] = ne;
            exp_retry[ch] = rt;
        end
    endtask

    initial begin
        //      ch    A    B    D   T   R  V  Tie Near Retry
               //      ch    A    B    D   T   R  V  Tie Near Retry
        set_exp(0, 53, 35, 18, 5, 1, 1, 0, 0, 0);
set_exp(1, 35, 53, 18, 5, 0, 1, 0, 0, 0);
set_exp(2, 53, 35, 18, 5, 1, 1, 0, 0, 0);
set_exp(3, 35, 53, 18, 5, 0, 1, 0, 0, 0);
set_exp(4, 53, 53,  0, 5, 0, 0, 1, 0, MAX_RETRIES);
set_exp(5, 53, 50,  3, 5, 0, 0, 0, 1, MAX_RETRIES);
set_exp(6, 53, 35, 18, 5, 1, 1, 0, 0, 0);
set_exp(7, 35, 53, 18, 5, 0, 1, 0, 0, 0);          // strong A < B
    end

    // ------------------------------------------------------------------------
    // Bookkeeping
    // ------------------------------------------------------------------------
    integer bit_errors;      // per-challenge mismatches
    integer sys_errors;      // failures in the main flow / additional tests
    integer early_errors;    // authenticated seen while a run was still busy
    integer bit_count;       // bit_done pulses in the current run
    reg     verbose;         // 1 = print TEST n / CHALLENGE lines
    reg check_expected;

    // Per-system-test PASS flags (declare before any procedural use)
    reg sys_a_pass, sys_b_pass, sys_c_pass, sys_d_pass, sys_e_pass;
    
    initial begin
        bit_errors   = 0;
        sys_errors   = 0;
        early_errors = 0;
        sys_a_pass = 1'b0;
        sys_b_pass = 1'b0;
        sys_c_pass = 1'b0;
        sys_d_pass = 1'b0;
        sys_e_pass = 1'b0;
        bit_count    = 0;
        verbose      = 1'b0;
        check_expected = 1'b0;
    end

    // ------------------------------------------------------------------------
    // Per-challenge monitor : prints (in the original format) and checks
    // ------------------------------------------------------------------------
  /* verilator lint_off BLKSEQ */
    always @(posedge clk) begin
        if (bit_done) begin
            bit_count = bit_count + 1;

            if (verbose) begin
                $display("TEST %0d : CHALLENGE %03b", last_challenge + 1, last_challenge);
                if (last_challenge == 3'b100) $display("NOTE : RO8 == RO9");
                if (last_challenge == 3'b101) $display("NOTE : RO10 / RO11 DIFFERENCE = 3 (ABOVE THRESHOLD)");
                $display("CHALLENGE = %03b | A = %0d | B = %0d | D = %0d | T = %0d | RESPONSE = %b | VALID = %b | TIE = %b | NEAR_EQUAL = %b | RETRY = %0d",
                         last_challenge, last_count_a, last_count_b, last_difference,
                         last_threshold, last_response, last_valid, last_tie,
                         last_near_equal, last_retry_count);
            end

           if (check_expected && ((last_count_a !== exp_a[last_challenge]) ||
                 (last_count_b     !== exp_b    [last_challenge]) ||
                 (last_difference  !== exp_d    [last_challenge]) ||
                 (last_threshold   !== exp_t    [last_challenge]) ||
                 (last_response    !== exp_resp [last_challenge]) ||
                 (last_valid       !== exp_valid[last_challenge]) ||
                 (last_tie         !== exp_tie  [last_challenge]) ||
                 (last_near_equal  !== exp_near [last_challenge]) ||
                 (last_retry_count !== exp_retry[last_challenge]))) begin
                $display("   ^^^ MISMATCH on challenge %03b", last_challenge);
                bit_errors = bit_errors + 1;
            end
        end
    end

    // ------------------------------------------------------------------------
    // Safety monitor : authenticated must NEVER be high while a run is busy
    // ------------------------------------------------------------------------
    always @(posedge clk) begin
        if ((busy === 1'b1) && (authenticated === 1'b1)) begin
            $display("ERROR : authenticated asserted while run still busy (t=%0t)", $time);
            early_errors = early_errors + 1;
        end
    end
  /* verilator lint_on BLKSEQ */
    // ------------------------------------------------------------------------
    // Helper tasks
    // ------------------------------------------------------------------------
    // Pulse start_auth for one clock and wait for auth_done (with timeout)
    task run_auth;
        integer cyc;
        begin
            bit_count = 0;
            @(negedge clk); start_auth = 1'b1;
            @(negedge clk); start_auth = 1'b0;
            cyc = 0;
            while ((auth_done !== 1'b1) && (cyc < TIMEOUT_CYCLES)) begin
                @(negedge clk);
                cyc = cyc + 1;
            end
            if (auth_done !== 1'b1) begin
                $display("ERROR : timeout waiting for auth_done");
                sys_errors = sys_errors + 1;
            end
            @(negedge clk);   // let the monitor see the last bit_done
        end
    endtask

    // Evaluate a completed run -> run_ok
    reg run_ok;
    task eval_run;
        begin
            run_ok = (auth_done        === 1'b1)            &&
                     (busy             === 1'b0)            &&
                     (bit_count        == 8)                &&
                     (response_bits    === GOLDEN_RESPONSE) &&
                     (valid_mask       === EXP_VALID_MASK)  &&
                     (tie_mask         === EXP_TIE_MASK)    &&
                     (near_equal_mask  === EXP_NEAR_MASK)   &&
                     (hamming_distance === 4'd0)            &&
                     (authenticated    === 1'b1);
        end
    endtask

    // One compact PASS/FAIL line
    task check;
        input [8*48-1:0] label;
        input            cond;
        begin
            if (cond)
                $display("[PASS] %0s", label);
            else begin
                $display("[FAIL] %0s", label);
                sys_errors = sys_errors + 1;
            end
        end
    endtask

    // Drive the stand-alone authenticator and compare
    task auth_unit;
        input [8*48-1:0] label;
        input [7:0] resp, vm, tm, nm;
        input       exp_auth;
        input [3:0] exp_hd;
        begin
            u_resp = resp; u_valid = vm; u_tie = tm; u_near = nm;
            #1;
            if ((u_auth === exp_auth) && (u_hd === exp_hd))
                $display("[PASS] %0s (authenticated = %b, HD = %0d)", label, u_auth, u_hd);
            else begin
                $display("[FAIL] %0s (authenticated = %b expected %b, HD = %0d expected %0d)",
                         label, u_auth, exp_auth, u_hd, exp_hd);
                sys_errors = sys_errors + 1;
            end
        end
    endtask

    // ------------------------------------------------------------------------
    // Variables for the report
    // ------------------------------------------------------------------------
    integer   i;
    integer   n_runs, n_auth_ok, n_same;
    integer   total_attempts, successful_attempts;
    real      accuracy, reliability, efficiency;
    reg [7:0] ref_response;
    reg       rs_ok;
    reg       main_pass;
    integer   errors_before;

    // ------------------------------------------------------------------------
    // MAIN TEST
    // ------------------------------------------------------------------------
    initial begin
        reset      = 1'b1;
        start_auth = 1'b0;
        u_resp = 8'd0; u_valid = 8'd0; u_tie = 8'd0; u_near = 8'd0;

        repeat (4) @(negedge clk);
        reset = 1'b0;
        repeat (2) @(negedge clk);

        // snapshot of the post-reset state (reported in SYS TEST A)
        rs_ok = (busy            === 1'b0) && (auth_done     === 1'b0) &&
                (response_bits   === 8'd0) && (valid_mask    === 8'd0) &&
                (tie_mask        === 8'd0) && (near_equal_mask === 8'd0) &&
                (authenticated   === 1'b0);

        // =====================================================================
        // PART 1 : MAIN REPORT
        // =====================================================================
        $display("");
        $display("============================================================");
        $display("         8-BIT ROBUST RO-PUF COMPLETE TEST");
        $display("============================================================");
        $display("");

       verbose = 1'b1;
       check_expected = 1'b1;
        run_auth;
        check_expected = 1'b0;
        verbose = 1'b0;
        $display("");
        $display("------------------------------------------------------------");
        $display("RESPONSE BITS    = %b", response_bits);
        $display("VALID MASK       = %b", valid_mask);
        $display("TIE MASK         = %b", tie_mask);
        $display("NEAR-EQUAL MASK  = %b", near_equal_mask);
        $display("------------------------------------------------------------");

        $display("");
        $display("EXPECTED:");
        $display("");
        $display("000 -> RESPONSE 1 -> VALID");
        $display("001 -> RESPONSE 0 -> VALID");
        $display("010 -> RESPONSE 1 -> VALID");
        $display("011 -> RESPONSE 0 -> VALID");
        $display("100 -> INVALID    -> A == B");
        $display("101 -> RESPONSE 1 -> VALID");
        $display("110 -> RESPONSE 1 -> VALID");
        $display("111 -> RESPONSE 0 -> VALID");
        $display("");
        $display("EXPECTED VALID MASK      = 11110011");
$display("EXPECTED TIE MASK        = 00001000");
$display("EXPECTED NEAR-EQUAL MASK = 00000100");

        $display("");
        $display("AUTHENTICATION CHECK");
        $display("--------------------");
        $display("Golden Response    = %b", GOLDEN_RESPONSE);
        $display("Generated Response = %b", response_bits);
        $display("XOR Difference     = %b", response_bits ^ GOLDEN_RESPONSE);
        $display("Hamming Distance   = %0d", hamming_distance);

        total_attempts      = 1;
        successful_attempts = (authenticated === 1'b1) ? 1 : 0;
        accuracy    = ((8.0 - hamming_distance) / 8.0) * 100.0;
        reliability = ((8.0 - hamming_distance) / 8.0) * 100.0;
        efficiency  = (successful_attempts * 100.0) / total_attempts;

        $display("Accuracy           = %0.2f %%", accuracy);
        $display("Reliability        = %0.2f %%", reliability);
        $display("Efficiency         = %0.2f %%", efficiency);

        if (authenticated === 1'b1)
            $display("DEVICE AUTHENTICATED");
        else
            $display("DEVICE NOT AUTHENTICATED");

        eval_run;
        main_pass = run_ok && (bit_errors == 0);
        if (!main_pass) sys_errors = sys_errors + 1;
        ref_response = response_bits;

        $display("");
        $display("");
        if (main_pass)
            $display("RESULT = PASS");
        else
            $display("RESULT = FAIL");
        $display("");
        $display("============================================================");
        $display("         8-BIT ROBUST RO-PUF TEST COMPLETED");
        $display("============================================================");

        // =====================================================================
        // PART 2 : ADDITIONAL SYSTEM TESTS
        // =====================================================================
        $display("");
        $display("============================================================");
        $display("         ADDITIONAL SYSTEM TESTS");
        $display("============================================================");

        // ---------------- SYS TEST A ----------------
        $display("");
        $display("SYS TEST A : Reset state");
        errors_before = sys_errors;
        check("busy, auth_done, masks and authenticated all 0", rs_ok);
        sys_a_pass = (sys_errors == errors_before);

        // ---------------- SYS TEST B ----------------
        $display("");
        $display("SYS TEST B : Repeatability (10 runs)");
        errors_before = sys_errors;
        n_runs = 10; n_auth_ok = 0; n_same = 0; accuracy = 0.0;
        for (i = 0; i < n_runs; i = i + 1) begin
            run_auth;
            if (authenticated === 1'b1)         n_auth_ok = n_auth_ok + 1;
            if (response_bits === ref_response) n_same    = n_same + 1;
            accuracy = accuracy + ((8.0 - hamming_distance) / 8.0) * 100.0;
            if (bit_count != 8) begin
                $display("ERROR : run %0d completed %0d/8 challenges", i, bit_count);
                sys_errors = sys_errors + 1;
            end
        end
        accuracy    = accuracy / n_runs;
        reliability = (n_same    * 100.0) / n_runs;
        efficiency  = (n_auth_ok * 100.0) / n_runs;
        $display("Accuracy    = %0.2f %%   (average bits matching golden)", accuracy);
        $display("Reliability = %0.2f %%   (runs identical to the first run)", reliability);
        $display("Efficiency  = %0.2f %%   (runs authenticated)", efficiency);
        check("accuracy, reliability, efficiency all 100%",
              (accuracy == 100.0) && (reliability == 100.0) && (efficiency == 100.0));
        sys_b_pass = (sys_errors == errors_before);

        // ---------------- SYS TEST C ----------------
        $display("");
        $display("SYS TEST C : Extra start_auth while busy is ignored");
        errors_before = sys_errors;
        bit_count = 0;
        @(negedge clk); start_auth = 1'b1;
        @(negedge clk); start_auth = 1'b0;
        repeat (40) @(negedge clk);
        check("DUT is busy before the extra start", busy === 1'b1);
        @(negedge clk); start_auth = 1'b1;       // must be ignored
        @(negedge clk); start_auth = 1'b0;
        i = 0;
        while ((auth_done !== 1'b1) && (i < TIMEOUT_CYCLES)) begin
            @(negedge clk); i = i + 1;
        end
        @(negedge clk);
        eval_run;
        check("8 challenges, golden response, authenticated", run_ok);
        sys_c_pass = (sys_errors == errors_before);

        // ---------------- SYS TEST D ----------------
        $display("");
        $display("SYS TEST D : Reset in the middle of a run, then recover");
        errors_before = sys_errors;
        @(negedge clk); start_auth = 1'b1;
        @(negedge clk); start_auth = 1'b0;
        repeat (60) @(negedge clk);
        check("DUT is busy before reset", busy === 1'b1);
        reset = 1'b1;
        repeat (2) @(negedge clk);
        check("reset clears busy, auth_done and masks",
              (busy === 1'b0) && (auth_done === 1'b0) &&
              (response_bits === 8'd0) && (valid_mask === 8'd0));
        reset = 1'b0;
        repeat (2) @(negedge clk);
        run_auth;
        eval_run;
        check("clean run after reset authenticates", run_ok);
        sys_d_pass = (sys_errors == errors_before);

        // ---------------- SYS TEST E ----------------
        $display("");
        $display("SYS TEST E : Authenticator rejects wrong / cloned responses");
        errors_before = sys_errors;
        auth_unit("golden response accepted",         GOLDEN_RESPONSE,         EXP_VALID_MASK, EXP_TIE_MASK, EXP_NEAR_MASK, 1'b1, 4'd0);
        auth_unit("1-bit flip rejected",              GOLDEN_RESPONSE ^ 8'h01, EXP_VALID_MASK, EXP_TIE_MASK, EXP_NEAR_MASK, 1'b0, 4'd1);
        auth_unit("3-bit flip rejected",              GOLDEN_RESPONSE ^ 8'h07, EXP_VALID_MASK, EXP_TIE_MASK, EXP_NEAR_MASK, 1'b0, 4'd3);
        auth_unit("all bits flipped rejected (HD = 8)", ~GOLDEN_RESPONSE,      EXP_VALID_MASK, EXP_TIE_MASK, EXP_NEAR_MASK, 1'b0, 4'd8);
        auth_unit("wrong valid_mask rejected",        GOLDEN_RESPONSE,         8'hFF,          EXP_TIE_MASK, EXP_NEAR_MASK, 1'b0, 4'd0);
        auth_unit("wrong tie_mask rejected",          GOLDEN_RESPONSE,         EXP_VALID_MASK, 8'h00,        EXP_NEAR_MASK, 1'b0, 4'd0);
               auth_unit("wrong near_equal_mask rejected", GOLDEN_RESPONSE, EXP_VALID_MASK, EXP_TIE_MASK, 8'h00, 1'b0, 4'd0);
        auth_unit("all-zero (blank clone) rejected", 8'h00, 8'h00, 8'h00, 8'h00, 1'b0, 4'd3);

        sys_e_pass = (sys_errors == errors_before);

      
        // ---------------- FINAL SUMMARY ----------------
        $display("");
        $display("============================================================");
        $display("              FINAL AUTHENTICATION SUMMARY");
        $display("============================================================");
        $display("RO-PUF GENERATION       : %s", main_pass ? "PASS" : "FAIL");
        $display("CHALLENGE VALIDATION    : %s", main_pass ? "PASS" : "FAIL");
        $display("TIE DETECTION           : %s", main_pass ? "PASS" : "FAIL");
        $display("NEAR-EQUAL DETECTION    : %s", main_pass ? "PASS" : "FAIL");
        $display("AUTHENTICATOR CHECK     : %s",
                 ((authenticated === 1'b1) && (hamming_distance == 0)) ? "PASS" : "FAIL");
        $display("REPEATABILITY           : %s", sys_b_pass ? "PASS" : "FAIL");
        $display("BUSY PROTECTION         : %s", sys_c_pass ? "PASS" : "FAIL");
        $display("RESET RECOVERY          : %s", sys_d_pass ? "PASS" : "FAIL");
        $display("CLONE / ERROR REJECTION : %s", sys_e_pass ? "PASS" : "FAIL");
        $display("RESET INITIAL STATE     : %s", sys_a_pass ? "PASS" : "FAIL");
        $display("------------------------------------------------------------");
        $display("GOLDEN RESPONSE         : %b", GOLDEN_RESPONSE);
        $display("GENERATED RESPONSE      : %b", response_bits);
        $display("HAMMING DISTANCE        : %0d", hamming_distance);
        $display("------------------------------------------------------------");
        if ((main_pass) && (authenticated === 1'b1) &&
            (hamming_distance == 0) && sys_a_pass && sys_b_pass &&
            sys_c_pass && sys_d_pass && sys_e_pass &&
            (bit_errors == 0) && (sys_errors == 0) && (early_errors == 0))
            $display("AUTHENTICATION STATUS   : PASS");
        else
            $display("AUTHENTICATION STATUS   : FAIL");

        $display("per-challenge mismatches  : %0d", bit_errors);
        $display("test failures             : %0d", sys_errors);
        $display("early-authenticated flags : %0d", early_errors);
        if ((bit_errors == 0) && (sys_errors == 0) && (early_errors == 0))
            $display("OVERALL REGRESSION      : PASS");
        else
            $display("OVERALL REGRESSION      : FAIL");
        $display("============================================================");
        $display("");
        #20;
        $finish;
    end

    // ------------------------------------------------------------------------
    // Global watchdog
    // ------------------------------------------------------------------------
    initial begin
        #1000000;
        $display("");
        $display("ERROR : GLOBAL SIMULATION TIMEOUT");
        $display("");
        $finish;
    end

endmodule
