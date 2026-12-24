/*
 * De tai F - Xu ly tin hieu so: Bo loc IIR bac 1 (iir_ip)
 * Phuong trinh sai phan: y[n] = y[n-1] + alpha * (x[n] - y[n-1]), alpha = 2^(-k)
 * Dinh dang diem co dinh trong phan cung: Q16.16 (32-bit signed)
 *
 * Ban do thanh ghi AXI4-Lite cua iir_ip:
 *   0x00 (X_IN)   - Ghi mau tin hieu vao x[n] (16-bit signed), tu dong cap nhat y[n]
 *   0x04 (CTRL_K) - Bit [3:0]: he so dich k (0..15); Bit [4]: xung xoa trang thai y = 0
 *   0x08 (Y_INT)  - Doc phan nguyen cua ngo ra y[n] (sign-extended y_state[31:16])
 *   0x0C (Y_Q16)  - Doc gia tri ngo ra y[n] dang Q16.16 day du 32-bit
 */

#include "xparameters.h"
#include "xil_printf.h"
#include "xil_io.h"
#include "xgpio.h"
#include "xtmrctr.h"

#if defined(XPAR_IIR_IP_0_BASEADDR)
  #define IIR_BASE XPAR_IIR_IP_0_BASEADDR
#elif defined(XPAR_IIR_IP_0_S00_AXI_BASEADDR)
  #define IIR_BASE XPAR_IIR_IP_0_S00_AXI_BASEADDR
#else
  #define IIR_BASE 0x44A00000U
#endif

#if defined(XPAR_AXI_GPIO_0_BASEADDR)
  #define GPIO_DEV XPAR_AXI_GPIO_0_BASEADDR
#else
  #define GPIO_DEV XPAR_AXI_GPIO_0_DEVICE_ID
#endif

#if defined(XPAR_AXI_TIMER_0_BASEADDR)
  #define TMR_DEV XPAR_AXI_TIMER_0_BASEADDR
#else
  #define TMR_DEV XPAR_AXI_TIMER_0_DEVICE_ID
#endif

#define IIR_REG_X_IN      0x00U
#define IIR_REG_CTRL_K    0x04U
#define IIR_REG_Y_INT     0x08U
#define IIR_REG_Y_Q16     0x0CU

#define LED_CHANNEL       1
#define SW_CHANNEL        2

XGpio gpio;
XTmrCtr tmr;

/* Xoa trang thai bo loc y[n-1] = 0 va nap he so dich k moi */
static void iir_reset(u32 k)
{
    Xil_Out32(IIR_BASE + IIR_REG_CTRL_K, (1U << 4) | (k & 0x0FU));
    Xil_Out32(IIR_BASE + IIR_REG_CTRL_K, (k & 0x0FU));
}

/* In gia tri Q16.16 ra UART voi 3 chu so thap phan (khong dung %f cua printf) */
static void print_fixed_q16(s32 val_q16)
{
    if (val_q16 < 0) {
        s32 abs_val = -val_q16;
        xil_printf("-%4d.%03d", (int)(abs_val >> 16), (int)(((abs_val & 0xFFFF) * 1000) >> 16));
    } else {
        xil_printf(" %4d.%03d", (int)(val_q16 >> 16), (int)(((val_q16 & 0xFFFF) * 1000) >> 16));
    }
}

int main(void)
{
    /* Khoi tao GPIO: Kenh 1 = 4 LED don (LD4..LD7), Kenh 2 = 4 Switch (SW0..SW3) */
    XGpio_Initialize(&gpio, GPIO_DEV);
    XGpio_SetDataDirection(&gpio, LED_CHANNEL, 0x0U);
    XGpio_SetDataDirection(&gpio, SW_CHANNEL, 0xFU);

    /* Khoi tao AXI Timer 0 de do so chu ky giao tiep AXI4-Lite */
    XTmrCtr_Initialize(&tmr, TMR_DEV);
    XTmrCtr_SetOptions(&tmr, 0, XTC_AUTO_RELOAD_OPTION);
    XTmrCtr_Start(&tmr, 0);

    /* Doc gia tri SW0..SW3; neu SW = 0 thi chon he so mac dinh k = 2 (alpha = 0.25) */
    u32 sw_val = XGpio_DiscreteRead(&gpio, SW_CHANNEL) & 0x0FU;
    u32 k = (sw_val == 0U) ? 2U : sw_val;
    XGpio_DiscreteWrite(&gpio, LED_CHANNEL, k);

    iir_reset(k);

    xil_printf("\r\n============================================================\r\n");
    xil_printf("   KIEM THU PHAN CUNG BO LOC IIR BAC 1 (iir_ip - Q16.16)\r\n");
    xil_printf("============================================================\r\n");
    xil_printf("He so dich k = %u (alpha = 2^-%u)\r\n\r\n", k, k);
    xil_printf("Mau n |  x[n] | HW y_int | HW y_real |  SW ref   | Chu ky AXI\r\n");
    xil_printf("------+-------+----------+-----------+-----------+-----------\r\n");

    float y_sw = 0.0f;
    float alpha = 1.0f / (float)(1U << k);

    /* Kiem thu dap ung qua do voi chuoi xung vuong: 15 mau +1000 va 5 mau -500 */
    for (int n = 0; n < 20; n++) {
        s16 x_sample = (n < 15) ? 1000 : -500;

        u32 t_start = XTmrCtr_GetValue(&tmr, 0);
        Xil_Out32(IIR_BASE + IIR_REG_X_IN, (u32)((u16)x_sample));
        s32 y_hw_int = (s32)Xil_In32(IIR_BASE + IIR_REG_Y_INT);
        s32 y_hw_q16 = (s32)Xil_In32(IIR_BASE + IIR_REG_Y_Q16);
        u32 t_end = XTmrCtr_GetValue(&tmr, 0);

        /* Mo hinh tham chieu dau phay dong chay tren CPU MicroBlaze */
        y_sw = y_sw + alpha * ((float)x_sample - y_sw);
        s32 sw_q16 = (s32)(y_sw * 65536.0f);

        xil_printf("  %2d  | %5d |   %5d  |", n, x_sample, y_hw_int);
        print_fixed_q16(y_hw_q16);
        xil_printf(" |");
        print_fixed_q16(sw_q16);
        xil_printf(" |    %u\r\n", (t_end - t_start));
    }

    xil_printf("\r\nHoan tat! Gat SW0..SW3 tren kit de doi k va xem tren LED.\r\n");

    /* Vong lap giam sat Switch thoi gian thuc, hien thi nhi phan tren LED LD4..LD7 */
    u32 prev_sw = sw_val;
    while (1) {
        u32 cur_sw = XGpio_DiscreteRead(&gpio, SW_CHANNEL) & 0x0FU;
        XGpio_DiscreteWrite(&gpio, LED_CHANNEL, cur_sw);
        if (cur_sw != prev_sw) {
            prev_sw = cur_sw;
            u32 new_k = (cur_sw == 0U) ? 2U : cur_sw;
            iir_reset(new_k);
            xil_printf("Da cap nhat he so moi: k = %u (SW = 0x%X)\r\n", new_k, cur_sw);
        }
    }

    return 0;
}
