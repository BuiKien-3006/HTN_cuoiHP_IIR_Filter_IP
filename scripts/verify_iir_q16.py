"""Kiem chung toan hoc bo loc IIR bac 1 Q16.16 (alpha = 2^-k) so voi float."""

def run_iir_q16(k: int = 2) -> None:
    y_q16 = 0
    y_sw = 0.0
    alpha = 1.0 / (1 << k)

    print(f"Kiem chung IIR bac 1 (k = {k}, alpha = 2^-{k} = {alpha})")
    print("Mau n |  x[n] | HW y_int | HW y_real |  SW ref")
    print("------+-------+----------+-----------+----------")
    for n in range(20):
        x = 1000 if n < 15 else -500
        x_q16 = x << 16
        diff = x_q16 - y_q16
        y_q16 = y_q16 + (diff >> k)
        y_int = y_q16 >> 16
        y_real = y_q16 / 65536.0
        y_sw = y_sw + alpha * (x - y_sw)
        print(f"  {n:2d}  | {x:5d} |   {y_int:5d}  | {y_real:9.3f} | {y_sw:9.3f}")

if __name__ == "__main__":
    run_iir_q16(k=2)
