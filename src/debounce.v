// ============================================================================
// Proyecto Final — TangSynth-8 (Secuenciador Musical en FPGA)
// Modulo: debounce.v (Antirebote por hardware + detector de flanco positivo)
// ============================================================================

module debounce #(
    parameter integer CNT_MAX = 1_000_000  // 20 ms @ 50 MHz
)(
    input  wire clk,
    input  wire rst,
    input  wire din,
    output reg  level_out,
    output reg  pulse_out
);
    reg [31:0] cnt;
    reg        prev_level;

    always @(posedge clk) begin
        if (rst) begin
            cnt        <= 32'd0;
            level_out  <= 1'b0;
            prev_level <= 1'b0;
            pulse_out  <= 1'b0;
        end else begin
            prev_level <= level_out;
            pulse_out  <= 1'b0;

            if (din == level_out) begin
                cnt <= 32'd0;
            end else begin
                if (cnt >= CNT_MAX - 1) begin
                    level_out <= din;
                    cnt       <= 32'd0;
                    if (din == 1'b1 && prev_level == 1'b0)
                        pulse_out <= 1'b1;
                end else begin
                    cnt <= cnt + 32'd1;
                end
            end
        end
    end
endmodule
