// ============================================================================
// Proyecto Final — TangSynth-8 (Secuenciador Musical en FPGA)
// Modulo: tone_gen.v (Generador de frecuencias musicales reales @ 50 MHz)
// ============================================================================

module tone_gen #(
    parameter integer DIV_SCALE = 1  // 1 en hardware 50 MHz; mayor en simulacion
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       enable,
    input  wire [3:0] note,
    output reg        buzzer_out
);
    localparam [16:0] SCALE = DIV_SCALE[16:0];

    reg [16:0] half_period;
    reg [16:0] cnt;

    // Semi-periodos en ciclos de 50 MHz: N = 50_000_000 / (2 * f_nota)
    always @(*) begin
        case (note)
            4'd0:  half_period = 17'd0;              // Silencio
            4'd1:  half_period = 17'd95556 / SCALE;  // C4  (261.63 Hz)
            4'd2:  half_period = 17'd85131 / SCALE;  // D4  (293.66 Hz)
            4'd3:  half_period = 17'd75843 / SCALE;  // E4  (329.63 Hz)
            4'd4:  half_period = 17'd71586 / SCALE;  // F4  (349.23 Hz)
            4'd5:  half_period = 17'd63776 / SCALE;  // G4  (392.00 Hz)
            4'd6:  half_period = 17'd56818 / SCALE;  // A4  (440.00 Hz)
            4'd7:  half_period = 17'd50619 / SCALE;  // B4  (493.88 Hz)
            4'd8:  half_period = 17'd47778 / SCALE;  // C5  (523.25 Hz)
            4'd9:  half_period = 17'd42566 / SCALE;  // D5  (587.33 Hz)
            4'd10: half_period = 17'd37922 / SCALE;  // E5  (659.25 Hz)
            4'd11: half_period = 17'd35793 / SCALE;  // F5  (698.46 Hz)
            4'd12: half_period = 17'd31888 / SCALE;  // G5  (783.99 Hz)
            4'd13: half_period = 17'd28409 / SCALE;  // A5  (880.00 Hz)
            4'd14: half_period = 17'd25310 / SCALE;  // B5  (987.77 Hz)
            4'd15: half_period = 17'd23889 / SCALE;  // C6  (1046.50 Hz)
        endcase
    end

    always @(posedge clk) begin
        if (rst || !enable || half_period == 17'd0) begin
            cnt        <= 17'd0;
            buzzer_out <= 1'b0;
        end else if (cnt >= half_period - 17'd1) begin
            cnt        <= 17'd0;
            buzzer_out <= ~buzzer_out;
        end else begin
            cnt <= cnt + 17'd1;
        end
    end
endmodule
