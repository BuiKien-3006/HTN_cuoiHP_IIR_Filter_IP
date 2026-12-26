# Đề tài F – Xử lý tín hiệu số: Khối IP Bộ lọc số IIR bậc 1 (`iir_ip`) trên Arty A7-35T

- **Học phần:** Thiết kế hệ thống nhúng – Học viện Kỹ thuật Mật mã
- **Giảng viên hướng dẫn:** ThS. Nguyễn Thanh Ngọc
- **Sinh viên thực hiện:** Bùi Trung Kiên – `DT070228`
- **Kit phần cứng:** Digilent Arty A7-35T (`xc7a35ticsg324-1L`)
- **Công cụ thiết kế:** AMD Xilinx Vivado 2025.2 & Vitis Unified IDE 2025.2

---

## 1. Giới thiệu bài toán

Thiết kế, đóng gói và tích hợp khối IP ngoại vi chuẩn **AXI4-Lite Slave** (`iir_ip`) thực hiện bộ lọc thông thấp IIR bậc 1 (EMA) theo phương trình sai phân:

$$y[n] = y[n-1] + \alpha \cdot \big(x[n] - y[n-1]\big), \qquad \alpha = 2^{-k}\; (k \in \{0, 1, \dots, 15\})$$

### Điểm nổi bật của thiết kế phần cứng
- **Định dạng dấu phẩy tĩnh `Q16.16` (32-bit có dấu)** với đường dữ liệu trung gian **33-bit `Q17.16`** đảm bảo không bao giờ tràn số khi tính hiệu $(x - y)$.
- **Thay thế bộ nhân bằng phép dịch phải số học (`>>> k`)**: tiêu thụ **0 khối DSP48E1**, chỉ sử dụng **162 Slice LUTs (0.78%)** và **110 Flip-Flops (0.26%)** cho riêng lõi `iir_ip_0`.
- **Đạt chuẩn định thời ở 100 MHz:** $\text{WNS} = +2.121\text{ ns}$, $\text{WHS} = +0.040\text{ ns}$ (`0` lỗi timing, `0` lỗi DRC).

---

## 2. Bản đồ thanh ghi AXI4-Lite (`iir_ip_0` – Base `0x44A0_0000`)

| Offset | Tên thanh ghi | Truy cập | Mô tả |
| :---: | :---: | :---: | :--- |
| `0x00` | `X_IN` | R/W | Bit `[15:0]`: mẫu tín hiệu vào có dấu $x[n]$. Ghi vào `0x00` tự động kích hoạt tính $y[n]$ mới sau 1 chu kỳ clock. |
| `0x04` | `CTRL_K` | R/W | Bit `[3:0]`: hệ số dịch $k$ (`0..15`); Bit `[4]`: xóa mềm trạng thái tích lũy `y_state = 0`. |
| `0x08` | `Y_INT` | R | Phần nguyên 16-bit mở rộng dấu lên 32-bit (`{{16{y_state[31]}}, y_state[31:16]}`). |
| `0x0C` | `Y_Q16` | R | Giá trị ngõ ra đầy đủ 32-bit định dạng `Q16.16`. |

---

## 3. Cấu trúc thư mục dự án

```text
HTN_cuoiHP/
├── iir_proj/iir_ip_1_0/                # Khối IP tùy chỉnh iir_ip (Verilog RTL, Driver C, component.xml)
│   ├── hdl/
│   │   ├── iir_ip.v
│   │   └── iir_ip_slave_lite_v1_0_S00_AXI.v
│   └── drivers/iir_ip_v1_0/src/
├── arty_iir_sys.xpr                    # Project Vivado 2025.2 (MicroBlaze + AXI SmartConnect + iir_ip_0)
├── arty_iir_sys.srcs/
│   ├── sources_1/bd/design_1/          # Block Design hệ thống nhúng
│   └── sim_1/new/tb_iir_ip.v           # Testbench mô phỏng hành vi (Vivado XSim: KET QUA: TAT CA DUNG)
├── arty_iir_sys.runs/impl_1/           # Bitstream (.bit) & báo cáo Utilization / Timing / IO / DRC
├── design_1_wrapper.xsa                # Gói phần cứng xuất sang Vitis
├── iir_app/src/main.c                  # Chương trình kiểm thử C trên Vitis (UART, Timer, GPIO Switch/LED)
├── demo/
│   └── demo_arty_a7_iir_ip.mp4         # Video demo chạy thực tế trên Kit Arty A7-35T (đã tách tiếng)
└── bao_cao_latex/                      # Báo cáo đề tài LaTeX (Overleaf) + ảnh Vivado & chạy Kit
    ├── main.tex
    └── images/
```

---

## 4. Kết quả kiểm thử thực tế trên Kit Arty A7-35T

- **UART (`COM20`, 9600 baud):** Toàn bộ 20 mẫu thử ($k = 2$, $x[0..14] = +1000$, $x[15..19] = -500$) trùng khớp tới 3 chữ số thập phân so với mô hình tham chiếu `float`; chu kỳ giao tiếp AXI ổn định ở `144–145` clock ($\approx 1.45\,\mu\text{s}$).
- **Ngoại vi GPIO (`SW3..SW0` $\rightarrow$ `LD7..LD4`):** Thay đổi công tắc gạt cập nhật tức thời hệ số $k$ và hiển thị mã nhị phân chính xác trên 4 LED đơn xanh lá.

### Video Demo chạy thực tế trên Kit Arty A7-35T (đã tách tiếng)

> Nhấn vào ảnh hoặc đường dẫn bên dưới để xem / tải video chạy thực tế nạp từ Vitis xuống Kit Digilent Arty A7-35T (kiểm thử bảng 20 mẫu $k = 2$ qua `COM20` và gạt công tắc `SW0..SW3` đổi hệ số $k$ quan sát trên LED `LD4..LD7`):
>
> - **[Xem / Tải Video Demo (`demo/demo_arty_a7_iir_ip.mp4`)](https://github.com/BuiKien-3006/HTN_cuoiHP_IIR_Filter_IP/blob/main/demo/demo_arty_a7_iir_ip.mp4)**
> - **[Tải trực tiếp tệp MP4 (`raw`)](https://github.com/BuiKien-3006/HTN_cuoiHP_IIR_Filter_IP/raw/main/demo/demo_arty_a7_iir_ip.mp4)**

<p align="center">
  <a href="https://github.com/BuiKien-3006/HTN_cuoiHP_IIR_Filter_IP/blob/main/demo/demo_arty_a7_iir_ip.mp4">
    <img src="bao_cao_latex/images/uart_sw_update.jpg" width="68%" alt="Nhấn để xem video demo chạy thực tế trên Kit Arty A7-35T"/>
  </a>
</p>
<p align="center">
  <img src="bao_cao_latex/images/kit_sw_9.jpg" width="38%" alt="Kit Arty A7-35T SW=1001 (k=9)"/>
  &nbsp;&nbsp;
  <img src="bao_cao_latex/images/kit_sw_13.jpg" width="38%" alt="Kit Arty A7-35T SW=1101 (k=13)"/>
</p>
