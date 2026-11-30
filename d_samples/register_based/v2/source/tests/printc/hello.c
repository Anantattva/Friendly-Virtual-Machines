// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 28th November, 2026

// since <stdio.h> is not available in -ffreestanding & -nostdlib
// we added a custom tiny wrapper that provides basic printing functions
#include "io.h"

int main(void) {
  print_str("Hello from RV32I!\n");
  print_int(19);
  print_str("\n");
  print_int(-21);
  print_str("\n");
  const int nums[] = {0, 1, 8, 71, -66, -7171};
  print_int_array(nums, 6);
  print_str("\n");
  __asm__ volatile("ebreak");
  return 0;
}
