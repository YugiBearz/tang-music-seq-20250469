// ============================================================================
// Proyecto Final — TangSynth-8 (Secuenciador Musical en FPGA)
// Modulo: tang_music_top.v (Top fisico para Sipeed Tang Primer 25K Dock)
// ============================================================================

module tang_music_top (
    input  wire       sys_clk,     // Pin E2: 50 MHz
    input  wire       btn_rst_n,   // Pin G5: Reset activo en bajo
    input  wire       btn_rec,     // Pin F5: Grabar nota
    input  wire       sw_play,     // Pin H8: 0=REC, 1=PLAY
    input  wire       sw_demo,     // Pin H7: 1=Melodia DEMO
    input  wire [3:0] sw_note,     // Pines C11, B11, D11, G11: Nota 0..15
    output wire [3:0] led_note,    // Pines A11, E11, K11, L5 (Verdes)
    output wire [2:0] led_count,   // Pines E10, L11, A10 (Rojos)
    output wire       led_beat,    // Pin C10 (Azul)
    output wire       buzzer_out   // Pin B10 (Salida hacia Buzzer Pasivo)
);
    wire rst_n_sync, rec_sync, play_sync, demo_sync;
    wire [3:0] note_sync;
    wire rst = ~rst_n_sync;
    wire rec_pulse;
    wire [3:0] active_note;
    wire tone_en;

    sync2ff #(.WIDTH(1), .INIT(1'b1)) u_sync_rst  (.clk(sys_clk), .din(btn_rst_n), .dout(rst_n_sync));
    sync2ff #(.WIDTH(1), .INIT(1'b0)) u_sync_rec  (.clk(sys_clk), .din(btn_rec),   .dout(rec_sync));
    sync2ff #(.WIDTH(1), .INIT(1'b0)) u_sync_play (.clk(sys_clk), .din(sw_play),   .dout(play_sync));
    sync2ff #(.WIDTH(1), .INIT(1'b0)) u_sync_demo (.clk(sys_clk), .din(sw_demo),   .dout(demo_sync));
    sync2ff #(.WIDTH(4), .INIT(4'b0)) u_sync_note (.clk(sys_clk), .din(sw_note),   .dout(note_sync));

    debounce #(.CNT_MAX(1_000_000)) u_deb_rec (
        .clk       (sys_clk),
        .rst       (rst),
        .din       (rec_sync),
        /* verilator lint_off PINCONNECTEMPTY */
        .level_out (),
        /* verilator lint_on PINCONNECTEMPTY */
        .pulse_out (rec_pulse)
    );

    melody_seq u_seq (
        .clk         (sys_clk),
        .rst         (rst),
        .rec_pulse   (rec_pulse),
        .play_mode   (play_sync),
        .demo_mode   (demo_sync),
        .sw_note     (note_sync),
        .active_note (active_note),
        .tone_en     (tone_en),
        .led_count   (led_count),
        .led_beat    (led_beat)
    );

    tone_gen u_tone (
        .clk        (sys_clk),
        .rst        (rst),
        .enable     (tone_en),
        .note       (active_note),
        .buzzer_out (buzzer_out)
    );

    assign led_note = active_note;
endmodule
