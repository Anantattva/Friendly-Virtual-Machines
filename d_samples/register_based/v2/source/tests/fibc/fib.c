// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 27th November, 2026

int fib(int i);

int main(int i) {
  int fibonacci = fib(i);
  __asm__ volatile("ebreak");
  return fibonacci;
}

int fib(int i) {
  if (i <= 1) {
    return i;
  } else {
    return fib(i - 1) + fib(i - 2);
  }
}