// ============================================================================
// Proyecto Final — TangSynth-8 (Secuenciador Musical en FPGA)
// Modulo: melody_seq.v (Memoria de 8 notas + FSM REC/PLAY + Melodia DEMO)
// ============================================================================

module melody_seq #(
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
    /* verilator lint_off UNUSEDSIGNAL */
    reg [3:0] mem [0:7];
    /* verilator lint_on UNUSEDSIGNAL */
    reg [2:0] wr_ptr;
    reg [3:0] rec_count;    // 0..8 notas grabadas
    reg [31:0] beep_cnt;
    reg [3:0]  beep_note;
    integer i;

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 8; i = i + 1)
                mem[i] <= 4'd0;
            wr_ptr      <= 3'd0;
            rec_count   <= 4'd0;
            beep_cnt    <= 32'd0;
            beep_note   <= 4'd0;
            active_note <= 4'd0;
            tone_en     <= 1'b0;
            led_count   <= 3'd0;
            led_beat    <= 1'b0;
        end else if (!demo_mode && !play_mode) begin
            // Modo REC (grabacion paso a paso con confirmacion audible)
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
endmodule
