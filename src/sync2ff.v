// ============================================================================
// Proyecto Final — TangSynth-8 (Secuenciador Musical en FPGA)
// Modulo: sync2ff.v (Sincronizador de 2 etapas contra metaestabilidad)
// ============================================================================

module sync2ff #(
    parameter integer WIDTH = 1,
    parameter [WIDTH-1:0] INIT = {WIDTH{1'b0}}
)(
    input  wire             clk,
    input  wire [WIDTH-1:0] din,
    output reg  [WIDTH-1:0] dout
);
    reg [WIDTH-1:0] stage1;

    initial begin
        stage1 = INIT;
        dout   = INIT;
    end

    always @(posedge clk) begin
        stage1 <= din;
        dout   <= stage1;
    end
endmodule
