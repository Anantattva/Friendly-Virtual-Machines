// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date 26th November, 2026

int add_test(int a, int b) {
  int sum = a + b;
  int diff = sum - 5;
  __asm__ volatile("ebreak");
  return diff;
}
