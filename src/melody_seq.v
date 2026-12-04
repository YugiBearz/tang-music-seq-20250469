// ============================================================================
// Proyecto Final — TangSynth-8 (Secuenciador Musical en FPGA)
// Modulo: melody_seq.v (Memoria de 8 notas + FSM REC/PLAY + Melodia DEMO)
// ============================================================================

module melody_seq #(
    parameter integer NOTE_TICKS = 15_000_000, // 300 ms por nota @ 50 MHz
    parameter integer GAP_TICKS  =  1_500_000, // 30 ms de silencio entre notas
    parameter integer BEEP_TICKS =  7_500_000  // 150 ms de confirmacion al grabar
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       rec_pulse,
    input  wire       play_mode,
    input  wire       demo_mode,
    input  wire [3:0] sw_note,
    output reg  [3:0] active_note,
    output reg        tone_en,
    output reg  [2:0] led_count,
    output reg        led_beat
);
    reg [3:0] mem [0:7];
    reg [2:0] wr_ptr;
    reg [3:0] rec_count;    // 0..8 notas grabadas
    reg [2:0] play_idx;     // 0..7 en modo PLAY
    reg [3:0] demo_idx;     // 0..15 en modo DEMO
    reg [31:0] tempo_cnt;
    reg [31:0] beep_cnt;
    reg [3:0]  beep_note;
    integer i;

    // Melodia DEMO de 16 pasos (Intro Super Mario Bros)
    function [3:0] demo_rom;
        input [3:0] idx;
        begin
            case (idx)
                4'd0:  demo_rom = 4'd10; // E5
                4'd1:  demo_rom = 4'd10; // E5
                4'd2:  demo_rom = 4'd0;  // silencio
                4'd3:  demo_rom = 4'd10; // E5
                4'd4:  demo_rom = 4'd0;  // silencio
                4'd5:  demo_rom = 4'd8;  // C5
                4'd6:  demo_rom = 4'd10; // E5
                4'd7:  demo_rom = 4'd0;  // silencio
                4'd8:  demo_rom = 4'd12; // G5
                4'd9:  demo_rom = 4'd0;  // silencio
                4'd10: demo_rom = 4'd0;  // silencio
                4'd11: demo_rom = 4'd0;  // silencio
                4'd12: demo_rom = 4'd5;  // G4
                4'd13: demo_rom = 4'd0;  // silencio
                4'd14: demo_rom = 4'd0;  // silencio
                4'd15: demo_rom = 4'd0;  // silencio
            endcase
        end
    endfunction

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 8; i = i + 1)
                mem[i] <= 4'd0;
            wr_ptr      <= 3'd0;
            rec_count   <= 4'd0;
            play_idx    <= 3'd0;
            demo_idx    <= 4'd0;
            tempo_cnt   <= 32'd0;
            beep_cnt    <= 32'd0;
            beep_note   <= 4'd0;
            active_note <= 4'd0;
            tone_en     <= 1'b0;
            led_count   <= 3'd0;
            led_beat    <= 1'b0;
        end else begin
            // 1. Modo DEMO (prioridad maxima de reproduccion)
            if (demo_mode) begin
                beep_cnt    <= 32'd0;
                active_note <= demo_rom(demo_idx);
                tone_en     <= (demo_rom(demo_idx) != 4'd0) && (tempo_cnt < (NOTE_TICKS - GAP_TICKS));
                led_count   <= demo_idx[2:0];
                led_beat    <= (tempo_cnt < (NOTE_TICKS >> 1));

                if (tempo_cnt >= NOTE_TICKS - 1) begin
                    tempo_cnt <= 32'd0;
                    demo_idx  <= demo_idx + 4'd1;
                end else begin
                    tempo_cnt <= tempo_cnt + 32'd1;
                end
            end
            // 2. Modo PLAY (reproduce la melodia grabada en bucle)
            else if (play_mode) begin
                beep_cnt <= 32'd0;
                demo_idx <= 4'd0;

                if (rec_count == 4'd0) begin
                    active_note <= 4'd0;
                    tone_en     <= 1'b0;
                    led_count   <= 3'd0;
                    led_beat    <= 1'b0;
                    tempo_cnt   <= 32'd0;
                    play_idx    <= 3'd0;
                end else begin
                    active_note <= mem[play_idx];
                    tone_en     <= (mem[play_idx] != 4'd0) && (tempo_cnt < (NOTE_TICKS - GAP_TICKS));
                    led_count   <= play_idx;
                    led_beat    <= (tempo_cnt < (NOTE_TICKS >> 1));

                    if (tempo_cnt >= NOTE_TICKS - 1) begin
                        tempo_cnt <= 32'd0;
                        if ({1'b0, play_idx} >= rec_count - 4'd1)
                            play_idx <= 3'd0;
                        else
                            play_idx <= play_idx + 3'd1;
                    end else begin
                        tempo_cnt <= tempo_cnt + 32'd1;
                    end
                end
            end
            // 3. Modo REC (grabacion paso a paso con confirmacion audible)
            else begin
                play_idx  <= 3'd0;
                demo_idx  <= 4'd0;
                tempo_cnt <= 32'd0;
                led_beat  <= 1'b0;
                led_count <= (rec_count == 4'd8) ? 3'd7 : rec_count[2:0];

                if (rec_pulse) begin
                    mem[wr_ptr] <= sw_note;
                    wr_ptr      <= wr_ptr + 3'd1;
                    if (rec_count < 4'd8)
                        rec_count <= rec_count + 4'd1;
                    beep_note <= sw_note;
                    beep_cnt  <= BEEP_TICKS;
                end else if (beep_cnt > 32'd0) begin
                    beep_cnt <= beep_cnt - 32'd1;
                end

                active_note <= (beep_cnt > 32'd0) ? beep_note : sw_note;
                tone_en     <= (beep_cnt > 32'd0) && (beep_note != 4'd0);
            end
        end
    end
endmodule
