// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 28th November, 2026

/*
 * Always put #pragma once
 * (or include guards) at the top:
 *
 * If two .c files—or two headers—include
 * the same .h file, #pragma once prevents
 * the compiler from seeing duplicate
 * definitions in the same translation unit.
 */
#pragma once

// sys_write function
// emits RV32 assembly instructions per char
static inline long sys_write(int fd, const void *buf, unsigned long len) {
  register long a0 __asm__("a0") = fd;
  register long a1 __asm__("a1") = (long)buf;
  register long a2 __asm__("a2") = (long)len;
  register long a7 __asm__("a7") = 64;        // Linux RV32/RV64 write syscall
  __asm__ volatile("ecall"
                   : "+r"(a0)
                   : "r"(a1), "r"(a2), "r"(a7)
                   : "memory");
  return a0;
}

// the print_str function
// binds sys_write function with a while loop that terminates at null byte
static inline void print_str(const char *s) {
  unsigned long n = 0;
  while (s[n] != '\0') {
    n++;
  }
  sys_write(1, s, n);
}

// helper function
// does: division by subtraction
static inline unsigned int div_u(unsigned int a, unsigned int b) {
  unsigned int temp = a;
  unsigned int q = 0;
  while (temp >= b) {
    temp -= b;
    q++;
  }
  return q;
}

// does: remainder by subtraction
static inline unsigned int rem_u(unsigned int a, unsigned int b) {
  unsigned int out = a;
  while (out >= b) {
    out -= b;
  }
  return out;
}

// the print_int function
// wires up char arithmetic + sys_write to print integers
static inline void print_int(int val) {
  // allocate 16 bytes upfront as safety of margin (though for int max & min, we might need only 12)
  char buf[16];
  unsigned long i = 0;
  unsigned int u;

  if (val == 0) {
    print_str("0");
    return;
  }

  if (val < 0) {
    print_str("-");
    u = (unsigned int)(-(val + 1)) + 1U;  // SAFE: even for INT_MIN
  } else {
    u = (unsigned int)val;
  }

  while (u > 0) {
    buf[i] = (char)('0' + rem_u(u, 10));
    u = div_u(u, 10);
    i++;
  }

  // digits were collected backwards, so collect them back in reverse to print
  char out[16];
  for (unsigned long k = 0; k < i; k++) {
    out[k] = buf[i - k - 1];
  }

  sys_write(1, out, i);
}

// the print_int_array function
// prints an array of integers
static inline void print_int_array(const int *array, int len) {
  print_str("[");
  for (int i = 0; i < len; i++) {
    print_int(array[i]);
    if (i + 1 < len) {
      print_str(", ");
    }
  }
  print_str("]");
}
