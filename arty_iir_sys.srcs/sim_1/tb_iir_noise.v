`timescale 1ns / 1ps

// Testbench mo phong loc nhieu song sin tren chinh loi Verilog iir_ip (AXI4-Lite)
module tb_iir_noise;
    localparam integer N_SAMPLES = 120;
    reg         aclk = 0;
    reg         aresetn = 0;
    reg  [3:0]  awaddr = 0; reg [2:0] awprot = 0; reg awvalid = 0; wire awready;
    reg  [31:0] wdata = 0;  reg [3:0] wstrb = 4'hF; reg wvalid = 0; wire wready;
    wire [1:0]  bresp;      wire bvalid; reg bready = 0;
    reg  [3:0]  araddr = 0; reg [2:0] arprot = 0; reg arvalid = 0; wire arready;
    wire [31:0] rdata;      wire [1:0] rresp; wire rvalid; reg rready = 0;

    always #5 aclk = ~aclk; // 100 MHz

    iir_ip dut (
        .s00_axi_aclk(aclk), .s00_axi_aresetn(aresetn),
        .s00_axi_awaddr(awaddr), .s00_axi_awprot(awprot), .s00_axi_awvalid(awvalid), .s00_axi_awready(awready),
        .s00_axi_wdata(wdata), .s00_axi_wstrb(wstrb), .s00_axi_wvalid(wvalid), .s00_axi_wready(wready),
        .s00_axi_bresp(bresp), .s00_axi_bvalid(bvalid), .s00_axi_bready(bready),
        .s00_axi_araddr(araddr), .s00_axi_arprot(arprot), .s00_axi_arvalid(arvalid), .s00_axi_arready(arready),
        .s00_axi_rdata(rdata), .s00_axi_rresp(rresp), .s00_axi_rvalid(rvalid), .s00_axi_rready(rready)
    );

    task axi_write(input [3:0] addr, input [31:0] data);
        begin
            @(posedge aclk); awaddr <= addr; awvalid <= 1; wdata <= data; wvalid <= 1; bready <= 1;
            wait (awready && wready); @(posedge aclk); awvalid <= 0; wvalid <= 0;
            wait (bvalid); @(posedge aclk); bready <= 0;
        end
    endtask

    task axi_read(input [3:0] addr, output signed [31:0] data);
        begin
            @(posedge aclk); araddr <= addr; arvalid <= 1; rready <= 1;
            wait (arready); @(posedge aclk); arvalid <= 0;
            wait (rvalid); data = rdata; @(posedge aclk); rready <= 0;
        end
    endtask

    integer i, fd;
    reg signed [15:0] x_clean [0:N_SAMPLES-1];
    reg signed [15:0] x_noisy [0:N_SAMPLES-1];
    reg signed [31:0] y_k2    [0:N_SAMPLES-1];
    reg signed [31:0] y_k3    [0:N_SAMPLES-1];
    reg signed [31:0] rd_q16;

    initial begin
        x_clean[0] = 0; x_noisy[0] = 98;
        x_clean[1] = 84; x_noisy[1] = -110;
        x_clean[2] = 166; x_noisy[2] = 306;
        x_clean[3] = 247; x_noisy[3] = 109;
        x_clean[4] = 325; x_noisy[4] = 452;
        x_clean[5] = 400; x_noisy[5] = 235;
        x_clean[6] = 470; x_noisy[6] = 566;
        x_clean[7] = 535; x_noisy[7] = 357;
        x_clean[8] = 595; x_noisy[8] = 773;
        x_clean[9] = 647; x_noisy[9] = 455;
        x_clean[10] = 693; x_noisy[10] = 770;
        x_clean[11] = 731; x_noisy[11] = 554;
        x_clean[12] = 761; x_noisy[12] = 886;
        x_clean[13] = 783; x_noisy[13] = 642;
        x_clean[14] = 796; x_noisy[14] = 995;
        x_clean[15] = 800; x_noisy[15] = 606;
        x_clean[16] = 796; x_noisy[16] = 916;
        x_clean[17] = 783; x_noisy[17] = 690;
        x_clean[18] = 761; x_noisy[18] = 887;
        x_clean[19] = 731; x_noisy[19] = 645;
        x_clean[20] = 693; x_noisy[20] = 834;
        x_clean[21] = 647; x_noisy[21] = 448;
        x_clean[22] = 595; x_noisy[22] = 705;
        x_clean[23] = 535; x_noisy[23] = 443;
        x_clean[24] = 470; x_noisy[24] = 627;
        x_clean[25] = 400; x_noisy[25] = 271;
        x_clean[26] = 325; x_noisy[26] = 434;
        x_clean[27] = 247; x_noisy[27] = 102;
        x_clean[28] = 166; x_noisy[28] = 322;
        x_clean[29] = 84; x_noisy[29] = -90;
        x_clean[30] = 0; x_noisy[30] = 93;
        x_clean[31] = -84; x_noisy[31] = -187;
        x_clean[32] = -166; x_noisy[32] = -72;
        x_clean[33] = -247; x_noisy[33] = -356;
        x_clean[34] = -325; x_noisy[34] = -167;
        x_clean[35] = -400; x_noisy[35] = -533;
        x_clean[36] = -470; x_noisy[36] = -389;
        x_clean[37] = -535; x_noisy[37] = -618;
        x_clean[38] = -595; x_noisy[38] = -494;
        x_clean[39] = -647; x_noisy[39] = -751;
        x_clean[40] = -693; x_noisy[40] = -603;
        x_clean[41] = -731; x_noisy[41] = -856;
        x_clean[42] = -761; x_noisy[42] = -599;
        x_clean[43] = -783; x_noisy[43] = -934;
        x_clean[44] = -796; x_noisy[44] = -709;
        x_clean[45] = -800; x_noisy[45] = -989;
        x_clean[46] = -796; x_noisy[46] = -668;
        x_clean[47] = -783; x_noisy[47] = -909;
        x_clean[48] = -761; x_noisy[48] = -671;
        x_clean[49] = -731; x_noisy[49] = -872;
        x_clean[50] = -693; x_noisy[50] = -598;
        x_clean[51] = -647; x_noisy[51] = -750;
        x_clean[52] = -595; x_noisy[52] = -454;
        x_clean[53] = -535; x_noisy[53] = -619;
        x_clean[54] = -470; x_noisy[54] = -307;
        x_clean[55] = -400; x_noisy[55] = -559;
        x_clean[56] = -325; x_noisy[56] = -161;
        x_clean[57] = -247; x_noisy[57] = -357;
        x_clean[58] = -166; x_noisy[58] = -43;
        x_clean[59] = -84; x_noisy[59] = -216;
        x_clean[60] = 0; x_noisy[60] = 88;
        x_clean[61] = 84; x_noisy[61] = -73;
        x_clean[62] = 166; x_noisy[62] = 298;
        x_clean[63] = 247; x_noisy[63] = 88;
        x_clean[64] = 325; x_noisy[64] = 513;
        x_clean[65] = 400; x_noisy[65] = 297;
        x_clean[66] = 470; x_noisy[66] = 609;
        x_clean[67] = 535; x_noisy[67] = 391;
        x_clean[68] = 595; x_noisy[68] = 748;
        x_clean[69] = 647; x_noisy[69] = 461;
        x_clean[70] = 693; x_noisy[70] = 821;
        x_clean[71] = 731; x_noisy[71] = 539;
        x_clean[72] = 761; x_noisy[72] = 911;
        x_clean[73] = 783; x_noisy[73] = 685;
        x_clean[74] = 796; x_noisy[74] = 934;
        x_clean[75] = 800; x_noisy[75] = 616;
        x_clean[76] = 796; x_noisy[76] = 920;
        x_clean[77] = 783; x_noisy[77] = 663;
        x_clean[78] = 761; x_noisy[78] = 885;
        x_clean[79] = 731; x_noisy[79] = 658;
        x_clean[80] = 693; x_noisy[80] = 864;
        x_clean[81] = 647; x_noisy[81] = 564;
        x_clean[82] = 595; x_noisy[82] = 701;
        x_clean[83] = 535; x_noisy[83] = 402;
        x_clean[84] = 470; x_noisy[84] = 575;
        x_clean[85] = 400; x_noisy[85] = 263;
        x_clean[86] = 325; x_noisy[86] = 462;
        x_clean[87] = 247; x_noisy[87] = 156;
        x_clean[88] = 166; x_noisy[88] = 338;
        x_clean[89] = 84; x_noisy[89] = -24;
        x_clean[90] = 0; x_noisy[90] = 126;
        x_clean[91] = -84; x_noisy[91] = -249;
        x_clean[92] = -166; x_noisy[92] = 34;
        x_clean[93] = -247; x_noisy[93] = -321;
        x_clean[94] = -325; x_noisy[94] = -232;
        x_clean[95] = -400; x_noisy[95] = -588;
        x_clean[96] = -470; x_noisy[96] = -372;
        x_clean[97] = -535; x_noisy[97] = -696;
        x_clean[98] = -595; x_noisy[98] = -485;
        x_clean[99] = -647; x_noisy[99] = -739;
        x_clean[100] = -693; x_noisy[100] = -607;
        x_clean[101] = -731; x_noisy[101] = -833;
        x_clean[102] = -761; x_noisy[102] = -594;
        x_clean[103] = -783; x_noisy[103] = -864;
        x_clean[104] = -796; x_noisy[104] = -662;
        x_clean[105] = -800; x_noisy[105] = -998;
        x_clean[106] = -796; x_noisy[106] = -697;
        x_clean[107] = -783; x_noisy[107] = -915;
        x_clean[108] = -761; x_noisy[108] = -604;
        x_clean[109] = -731; x_noisy[109] = -903;
        x_clean[110] = -693; x_noisy[110] = -548;
        x_clean[111] = -647; x_noisy[111] = -736;
        x_clean[112] = -595; x_noisy[112] = -485;
        x_clean[113] = -535; x_noisy[113] = -619;
        x_clean[114] = -470; x_noisy[114] = -400;
        x_clean[115] = -400; x_noisy[115] = -533;
        x_clean[116] = -325; x_noisy[116] = -127;
        x_clean[117] = -247; x_noisy[117] = -402;
        x_clean[118] = -166; x_noisy[118] = 33;
        x_clean[119] = -84; x_noisy[119] = -257;
        aresetn = 0; repeat(10) @(posedge aclk); aresetn = 1; repeat(2) @(posedge aclk);
        // Luot 1: Loc voi k = 2 (alpha = 0.25)
        axi_write(4'h4, 32'h12); axi_write(4'h4, 32'h02);
        for (i = 0; i < N_SAMPLES; i = i + 1) begin
            axi_write(4'h0, {16'd0, x_noisy[i]});
            @(posedge aclk);
            axi_read(4'hC, rd_q16);
            y_k2[i] = rd_q16;
        end
        // Luot 2: Xoa mem va loc voi k = 3 (alpha = 0.125)
        axi_write(4'h4, 32'h13); axi_write(4'h4, 32'h03);
        for (i = 0; i < N_SAMPLES; i = i + 1) begin
            axi_write(4'h0, {16'd0, x_noisy[i]});
            @(posedge aclk);
            axi_read(4'hC, rd_q16);
            y_k3[i] = rd_q16;
        end
        fd = $fopen("iir_noise_xsim.csv", "w");
        $fwrite(fd, "n,x_clean,x_noisy,y_k2,y_k3\n");
        for (i = 0; i < N_SAMPLES; i = i + 1) begin
            $fwrite(fd, "%0d,%0d,%0d,%0d,%0d\n", i, x_clean[i], x_noisy[i], y_k2[i], y_k3[i]);
        end
        $fclose(fd);
        $display("NOISE_SIM_DONE: %0d samples logged", N_SAMPLES);
        $finish;
    end
endmodule
