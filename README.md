# Đề tài F – Khối IP Bộ lọc số IIR bậc 1 (`iir_ip`) trên Arty A7-35T

- **Học phần:** Thiết kế hệ thống nhúng – Học viện Kỹ thuật Mật mã
- **Giảng viên hướng dẫn:** ThS. Nguyễn Thanh Ngọc
- **Sinh viên thực hiện:** Bùi Trung Kiên (`DT070228`)
- **Nền tảng:** Digilent Arty A7-35T (`xc7a35ticsg324-1L`) • Vivado & Vitis 2025.2

## Tóm tắt kỹ thuật
- **Phương trình bộ lọc:** $y[n] = y[n-1] + 2^{-k}\big(x[n] - y[n-1]\big)$ với $k \in [0, 15]$, định dạng dấu phẩy tĩnh **Q16.16** (mở rộng **33 bit có dấu** khi trừ để chống tràn).
- **Tối ưu phần cứng (không dùng bộ nhân):** Riêng lõi `iir_ip_0` chiếm **162 LUT (0,78%)**, **110 Flip-Flop (0,26%)**, **0 DSP48E1**, **0 Latch**; toàn hệ thống chạy **100 MHz** đạt **Timing MET** (`WNS = +2,121 ns`, `WHS = +0,040 ns`), công suất **0,196 W**, **0 lỗi DRC**.
- **Kiểm chứng:** Mô phỏng Vivado XSim đạt `KET QUA: TAT CA DUNG` (`0` lỗi); chạy thực tế trên Kit Arty A7-35T khớp mô hình `float` tới 3 chữ số thập phân qua UART (`9600 baud`, `144–145` chu kỳ AXI) và đổi hệ số $k$ trực tiếp bằng công tắc `SW0..SW3` hiển thị trên LED `LD4..LD7`.

## Cấu trúc kho lưu trữ
| Thư mục | Nội dung chính |
| :--- | :--- |
| `arty_iir_sys.srcs/` | Mã nguồn Verilog IP (`iir_ip_1_0/`), Testbench (`sim_1/tb_iir_ip.v`), Block Design (`bd/design_1/`), phần mềm C Vitis (`vitis_app/main.c`), bitstream (`design_1_wrapper.bit`), firmware (`iir_app.elf`), `.xsa` và báo cáo tổng hợp Vivado (`impl_outputs/`) |
| `báo cáo Latex_PDF/` | Báo cáo hoàn chỉnh (`Bao_cao_De_tai_F_IIR_IP.pdf`), mã nguồn LaTeX (`main.tex` + thư mục `images/`) và Slide thuyết trình (`Slide_Bao_Cao_IIR_IP.pptx`) |
| `scripts/` | Script chạy nhanh mô phỏng XSim (`run_sim_xsim.ps1`) và đối chiếu số học Q16.16 (`verify_iir_q16.py`) |
| `Ảnh thử nghiệm/` | 13 ảnh chụp đầy đủ từ Vivado, Vitis, mô phỏng XSim, Terminal UART và bo mạch Arty A7-35T thực tế |
| `video thực tế/` | Video quay quá trình nạp và chạy thực tế trên kit (`demo_arty_a7_iir_ip.mp4`) |

## Video Demo chạy thực tế trên Kit Arty A7-35T

https://github.com/user-attachments/assets/abae8c1b-1503-475e-ba2d-c821224fa7e4
