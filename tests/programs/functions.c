void printint(int n);

int fact(int n) {
  if (n <= 1) {
    return 1;
  } else {
    return n * fact(n - 1);
  }
}

int fib(int n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }

/* Mutual recursion, with a function defined below */
int even(int n) { return n == 0 ? 1 : odd(n - 1); }
int odd(int n) { return n == 0 ? 0 : even(n - 1); }

int first(int a, int b, int c) { return a; }
int second(int a, int b, int c) { return b; }
int third(int a, int b, int c) { return c; }
int nothing() { return 42; }

void main() {
  printint(fact(6));
  printint(fib(12));
  printint(even(10));
  printint(first(1, 2, 3) * 100 + second(1, 2, 3) * 10 + third(1, 2, 3));
  printint(nothing());
}
