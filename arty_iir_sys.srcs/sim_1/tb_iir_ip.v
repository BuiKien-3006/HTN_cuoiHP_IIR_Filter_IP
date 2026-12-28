`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: tb_iir_ip
// Mo ta: Kiem tra chuc nang khoi IP bo loc so IIR bac 1 giao tiep AXI4-Lite
//        y[n] = y[n-1] + 2^(-k) * (x[n] - y[n-1]) (Dinh dang Q16.16)
//////////////////////////////////////////////////////////////////////////////////

module tb_iir_ip();

    localparam integer C_S00_AXI_DATA_WIDTH = 32;
    localparam integer C_S00_AXI_ADDR_WIDTH = 4;

    localparam [3:0] ADDR_X_IN   = 4'h0;
    localparam [3:0] ADDR_CTRL_K = 4'h4;
    localparam [3:0] ADDR_Y_INT  = 4'h8;
    localparam [3:0] ADDR_Y_Q16  = 4'hC;

    reg         aclk    = 1'b0;
    reg         aresetn = 1'b0;

    reg  [3:0]  awaddr  = 4'd0;
    reg  [2:0]  awprot  = 3'd0;
    reg         awvalid = 1'b0;
    wire        awready;

    reg  [31:0] wdata   = 32'd0;
    reg  [3:0]  wstrb   = 4'hF;
    reg         wvalid  = 1'b0;
    wire        wready;

    wire [1:0]  bresp;
    wire        bvalid;
    reg         bready  = 1'b0;

    reg  [3:0]  araddr  = 4'd0;
    reg  [2:0]  arprot  = 3'd0;
    reg         arvalid = 1'b0;
    wire        arready;

    wire [31:0] rdata;
    wire [1:0]  rresp;
    wire        rvalid;
    reg         rready  = 1'b0;

    integer errors = 0;
    integer n;
    reg signed [31:0] y_ref_q16;
    reg signed [32:0] x_ext_ref, y_ext_ref, diff_ref, y_next_ref;
    reg signed [15:0] x_in_sample;
    reg signed [31:0] rd_y_int, rd_y_q16;

    // Xung nhip he thong 100 MHz (chu ky 10 ns)
    always #5 aclk = ~aclk;

    // Khoi DUT: iir_ip
    iir_ip #(
        .C_S00_AXI_DATA_WIDTH(C_S00_AXI_DATA_WIDTH),
        .C_S00_AXI_ADDR_WIDTH(C_S00_AXI_ADDR_WIDTH)
    ) DUT (
        .s00_axi_aclk   (aclk),
        .s00_axi_aresetn(aresetn),
        .s00_axi_awaddr (awaddr),
        .s00_axi_awprot (awprot),
        .s00_axi_awvalid(awvalid),
        .s00_axi_awready(awready),
        .s00_axi_wdata  (wdata),
        .s00_axi_wstrb  (wstrb),
        .s00_axi_wvalid (wvalid),
        .s00_axi_wready (wready),
        .s00_axi_bresp  (bresp),
        .s00_axi_bvalid (bvalid),
        .s00_axi_bready (bready),
        .s00_axi_araddr (araddr),
        .s00_axi_arprot (arprot),
        .s00_axi_arvalid(arvalid),
        .s00_axi_arready(arready),
        .s00_axi_rdata  (rdata),
        .s00_axi_rresp  (rresp),
        .s00_axi_rvalid (rvalid),
        .s00_axi_rready (rready)
    );

    // Task ghi thanh ghi qua giao thuc AXI4-Lite
    task axi_write(input [3:0] addr, input [31:0] data);
        begin
            @(posedge aclk);
            awaddr  <= addr;
            awvalid <= 1'b1;
            wdata   <= data;
            wstrb   <= 4'hF;
            wvalid  <= 1'b1;
            bready  <= 1'b1;

            wait (awready && wready);
            @(posedge aclk);
            awvalid <= 1'b0;
            wvalid  <= 1'b0;

            wait (bvalid);
            @(posedge aclk);
            bready  <= 1'b0;
            @(posedge aclk); // Dam bao y_state cap nhat xong sau x_write_pulse
        end
    endtask

    // Task doc thanh ghi qua giao thuc AXI4-Lite
    task axi_read(input [3:0] addr, output [31:0] data_out);
        begin
            @(posedge aclk);
            araddr  <= addr;
            arvalid <= 1'b1;
            rready  <= 1'b1;

            wait (arready);
            @(posedge aclk);
            arvalid <= 1'b0;

            wait (rvalid);
            data_out = rdata;
            @(posedge aclk);
            rready  <= 1'b0;
        end
    endtask

    initial begin
        // 1. Kiem tra Reset phan cung
        aresetn = 1'b0;
        #100;
        aresetn = 1'b1;
        repeat (4) @(posedge aclk);

        // 2. Cau hinh k = 2 (alpha = 2^-2 = 0.25) va xoa trang thai mem
        axi_write(ADDR_CTRL_K, 32'h0000_0012);
        axi_write(ADDR_CTRL_K, 32'h0000_0002);
        y_ref_q16 = 32'sd0;

        $display("------------------------------------------------------------");
        $display(" MO PHONG KHOI IP BO LOC IIR BAC 1 (k = 2, alpha = 0.25)");
        $display("------------------------------------------------------------");

        // 3. Kiem tra chuoi 20 mau tin hieu (15 mau +1000, 5 mau -500)
        for (n = 0; n < 20; n = n + 1) begin
            x_in_sample = (n < 15) ? 16'sd1000 : -16'sd500;

            axi_write(ADDR_X_IN, {16'd0, x_in_sample[15:0]});
            axi_read(ADDR_Y_INT, rd_y_int);
            axi_read(ADDR_Y_Q16, rd_y_q16);

            // Tinh gia tri tham chieu Q16.16
            x_ext_ref  = {x_in_sample[15], x_in_sample, 16'd0};
            y_ext_ref  = {y_ref_q16[31], y_ref_q16};
            diff_ref   = x_ext_ref - y_ext_ref;
            y_next_ref = y_ext_ref + (diff_ref >>> 2);
            y_ref_q16  = y_next_ref[31:0];

            if ((rd_y_q16 !== y_ref_q16) || (rd_y_int !== {{16{y_ref_q16[31]}}, y_ref_q16[31:16]})) begin
                errors = errors + 1;
                $display("LOI tai mau n=%0d: HW_Q16=%0d, REF_Q16=%0d", n, rd_y_q16, y_ref_q16);
            end else begin
                $display("DUNG mau n=%2d | x=%5d | y_int=%5d | y_q16=%10d",
                         n, x_in_sample, rd_y_int, rd_y_q16);
            end
        end

        // 4. Kiem tra Soft-Reset va doi he so k = 3 (alpha = 0.125)
        axi_write(ADDR_CTRL_K, 32'h0000_0013);
        axi_write(ADDR_CTRL_K, 32'h0000_0003);
        axi_read(ADDR_Y_Q16, rd_y_q16);
        if (rd_y_q16 !== 32'sd0) begin
            errors = errors + 1;
            $display("LOI Soft-Reset: y_q16 = %0d (mong doi 0)", rd_y_q16);
        end

        axi_write(ADDR_X_IN, 32'd1000);
        axi_read(ADDR_Y_INT, rd_y_int);
        if (rd_y_int !== 32'sd125) begin
            errors = errors + 1;
            $display("LOI k=3: y_int = %0d (mong doi 125)", rd_y_int);
        end else begin
            $display("DUNG Soft-Reset & k=3: x=1000 -> y_int=%0d", rd_y_int);
        end

        if (errors == 0)
            $display("KET QUA: TAT CA DUNG");
        else
            $display("KET QUA: CO %0d LOI", errors);

        #50;
        $finish;
    end

endmodule
