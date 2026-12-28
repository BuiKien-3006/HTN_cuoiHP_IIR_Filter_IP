# Đề tài F – Khối IP Bộ lọc số IIR bậc 1 (`iir_ip`) trên Arty A7-35T

- **Học phần:** Thiết kế hệ thống nhúng – Học viện Kỹ thuật Mật mã
- **Giảng viên hướng dẫn:** ThS. Nguyễn Thanh Ngọc
- **Sinh viên thực hiện:** Bùi Trung Kiên (`DT070228`)
- **Nền tảng:** Digilent Arty A7-35T (`xc7a35ticsg324-1L`) • Vivado & Vitis 2025.2

## Tóm tắt kỹ thuật
- **Phương trình bộ lọc:** $y[n] = y[n-1] + 2^{-k}\big(x[n] - y[n-1]\big)$ với $k \in [0, 15]$, định dạng dấu phẩy tĩnh **Q16.16** (đường tính toán mở rộng **33-bit Q17.16** chống tràn phép trừ).
- **Tối ưu phần cứng (không dùng bộ nhân):** Riêng lõi `iir_ip_0` tiêu thụ **162 LUTs (0.78%)**, **110 FFs (0.26%)**, **0 DSP48E1**, tính toán trong **1 chu kỳ clock** ở **100 MHz** ($\text{WNS} = +2.121\text{ ns}$, công suất toàn hệ thống `0.196 W`).
- **Kiểm chứng:** Mô phỏng Vivado XSim đạt `KET QUA: TAT CA DUNG` (`0` lỗi); thực nghiệm trên Kit Arty A7-35T khớp mô hình `float` tới 3 chữ số thập phân qua UART (`9600 baud`, `144–145` chu kỳ AXI) và thay đổi hệ số $k$ trực tiếp bằng công tắc `SW0..SW3` hiển thị trên LED `LD4..LD7`.

## Video Demo chạy thực tế trên Kit Arty A7-35T

https://github.com/user-attachments/assets/abae8c1b-1503-475e-ba2d-c821224fa7e4
