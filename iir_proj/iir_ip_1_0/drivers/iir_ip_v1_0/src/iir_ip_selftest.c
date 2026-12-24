/***************************** Include Files *******************************/
#include "iir_ip.h"
#include "xparameters.h"
#include "stdio.h"
#include "xil_io.h"

/************************** Function Definitions ***************************/
/**
 * Run a self-test on the first-order IIR filter IP (iir_ip).
 * Verifies soft-reset, k configuration (k = 2, alpha = 0.25), and single-step
 * Q16.16 filtering output for x[0] = 1000 -> y[0] = 250.0 (Q16.16 = 16384000).
 */
XStatus IIR_IP_Reg_SelfTest(void * baseaddr_p)
{
	u32 baseaddr;
	s32 y_int;
	s32 y_q16;

	baseaddr = (u32) baseaddr_p;

	xil_printf("******************************\n\r");
	xil_printf("* iir_ip Peripheral Self Test\n\r");
	xil_printf("******************************\n\n\r");

	/* Soft reset state y = 0 and set shift factor k = 2 */
	IIR_IP_mWriteReg(baseaddr, IIR_IP_REG_CTRL_K_OFFSET, (1U << 4) | 2U);
	IIR_IP_mWriteReg(baseaddr, IIR_IP_REG_CTRL_K_OFFSET, 2U);

	if (IIR_IP_mReadReg(baseaddr, IIR_IP_REG_Y_Q16_OFFSET) != 0U) {
		xil_printf("Error: y_state not cleared after soft reset\n\r");
		return XST_FAILURE;
	}

	/* Feed x[0] = 1000 -> expected y[0] = 250 (Q16.16 = 250 << 16) */
	IIR_IP_mWriteReg(baseaddr, IIR_IP_REG_X_IN_OFFSET, 1000U);
	y_int = (s32)IIR_IP_mReadReg(baseaddr, IIR_IP_REG_Y_INT_OFFSET);
	y_q16 = (s32)IIR_IP_mReadReg(baseaddr, IIR_IP_REG_Y_Q16_OFFSET);

	if (y_int != 250 || y_q16 != (250 << 16)) {
		xil_printf("Error: unexpected IIR output (y_int=%d, y_q16=%d)\n\r",
		           (int)y_int, (int)y_q16);
		return XST_FAILURE;
	}

	xil_printf("   - iir_ip Q16.16 filter self-test passed\n\n\r");
	return XST_SUCCESS;
}
