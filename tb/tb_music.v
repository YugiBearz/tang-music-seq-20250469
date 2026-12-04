`timescale 1ns/1ps

module tb_music;
    reg        clk = 1'b0;
    reg        rst = 1'b1;
    reg        rec_pulse = 1'b0;
    reg        play_mode = 1'b0;
    reg        demo_mode = 1'b0;
    reg  [3:0] sw_note = 4'd0;
    wire [3:0] active_note;
    wire       tone_en;
    wire [2:0] led_count;
    wire       led_beat;
    wire       buzzer_out;

    integer errs = 0;
    integer buzzer_edges = 0;
    reg     prev_buzz = 1'b0;

    always #10 clk = ~clk; // 50 MHz

    melody_seq #(
        .NOTE_TICKS(100),
        .GAP_TICKS (10),
        .BEEP_TICKS(20)
    ) dut_seq (
        .clk         (clk),
        .rst         (rst),
        .rec_pulse   (rec_pulse),
        .play_mode   (play_mode),
        .demo_mode   (demo_mode),
        .sw_note     (sw_note),
        .active_note (active_note),
        .tone_en     (tone_en),
        .led_count   (led_count),
        .led_beat    (led_beat)
    );

    tone_gen #(.DIV_SCALE(10000)) dut_tone (
        .clk        (clk),
        .rst        (rst),
        .enable     (tone_en),
        .note       (active_note),
        .buzzer_out (buzzer_out)
    );

    always @(posedge clk) begin
        prev_buzz <= buzzer_out;
        if (buzzer_out !== prev_buzz)
            buzzer_edges = buzzer_edges + 1;
    end

    task record_note;
        input [3:0] n;
        begin
            @(negedge clk);
            sw_note   = n;
            rec_pulse = 1'b1;
            @(posedge clk);
            @(negedge clk);
            rec_pulse = 1'b0;
        end
    endtask

    initial begin
        repeat (3) @(posedge clk);
        @(negedge clk) rst = 1'b0;

        // 1. Grabar 3 notas: C4(1), E4(3), G4(5)
        record_note(4'd1);
        repeat (5) @(posedge clk);
        if (led_count !== 3'd1) begin $display("FAIL: led_count != 1"); errs = errs + 1; end

        record_note(4'd3);
        repeat (5) @(posedge clk);
        if (led_count !== 3'd2) begin $display("FAIL: led_count != 2"); errs = errs + 1; end

        record_note(4'd5);
        repeat (5) @(posedge clk);
        if (led_count !== 3'd3) begin $display("FAIL: led_count != 3"); errs = errs + 1; end

        // 2. Activar PLAY y verificar secuencia C4 -> E4 -> G4 -> C4 y audio
        @(negedge clk) play_mode = 1'b1;
        buzzer_edges = 0;

        @(posedge clk); #1;
        if (active_note !== 4'd1) begin $display("FAIL: step 0 expected 1 got %d", active_note); errs = errs + 1; end

        repeat (100) @(posedge clk); #1;
        if (active_note !== 4'd3) begin $display("FAIL: step 1 expected 3 got %d", active_note); errs = errs + 1; end

        repeat (100) @(posedge clk); #1;
        if (active_note !== 4'd5) begin $display("FAIL: step 2 expected 5 got %d", active_note); errs = errs + 1; end

        repeat (100) @(posedge clk); #1;
        if (active_note !== 4'd1) begin $display("FAIL: wrap expected 1 got %d", active_note); errs = errs + 1; end

        if (buzzer_edges < 10) begin $display("FAIL: buzzer did not toggle (%d)", buzzer_edges); errs = errs + 1; end

        // 3. Activar DEMO y verificar nota inicial E5 (10)
        @(negedge clk) demo_mode = 1'b1;
        @(posedge clk); #1;
        if (active_note !== 4'd10) begin $display("FAIL: demo step 0 expected 10 got %d", active_note); errs = errs + 1; end

        if (errs == 0)
            $display("PASS: TangSynth-8 simulation passed 100%% (buzzer_edges=%0d)", buzzer_edges);
        else
            $display("FAIL: %0d errors", errs);

        $finish;
    end
endmodule
