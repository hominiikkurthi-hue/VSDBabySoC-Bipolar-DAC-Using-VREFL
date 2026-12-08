
module avsddac (
    OUT,
    D,
    VREFH,
    VREFL
);

    output wire real OUT;
    input [9:0] D;
    input real VREFH;
    input real VREFL;

    real OUT_reg;
    real NaN;

    wire EN;
    wire [10:0] Dext;

    assign Dext = {1'b0, D};
    assign EN = 1'b1;

    assign OUT = OUT_reg;

    initial begin
        OUT_reg = 0.0;
        NaN = 0.0 / 0.0;
    end

    always @(D or VREFH or VREFL) begin
        if (EN == 1'b0) begin
            OUT_reg = 0.0;
        end
        else begin
            OUT_reg = VREFL +
                      ($itor(Dext) / 1023.0) *
                      (VREFH - VREFL);
        end
    end

endmodule

