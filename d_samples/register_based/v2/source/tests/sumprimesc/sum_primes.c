// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 27th November, 2026

int div(int q, int d);
int rem(int q, int d);
int is_prime(int num);
int sum_primes(int index);

int main(int n) {
  int sum = sum_primes(n);
  __asm__ volatile("ebreak");
  return sum;
}

// does: q / d
int div(int q, int d) {
  int di = 0;
  int temp = q;
  while (temp >= d) {
    temp -= d;
    di++;
  }
  return di;
}

// does: q % d
int rem(int q, int d) {
  int temp = q;
  while (temp >= d) {
    temp -= d;
  }
  return temp;
}

// 1 = true / 0 = false
int is_prime(int num) {
  if (num <= 1) {
    return 0;
  } else if (num <= 3) {
    return 1;
  } else {
    int limit = num / 2;
    for (int k = 2; k <= limit; k++) {
      if (rem(num, k) == 0) {
        return 0;
      }
    }
    return 1;
  }
}
int sum_primes(int index) {
  int sum = 0;
  int counter = 0;
  int candidate = 2;
  while (counter < index) {
    while (!is_prime(candidate)) {
      candidate++;
    }
    sum += candidate;
    candidate++;
    counter++;
  }
  return sum;
}
