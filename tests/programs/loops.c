void printint(int n);

int sum(int n, int i, int total) {
  for (i = 1; i <= n; i = i + 1) total = total + i;
  return total;
}

/* Each parameter can be changed without touching the others */
int assign(int a, int b, int c) {
  a = a + 1;
  b = a + b;
  c = a * b - c;
  return a * 10000 + b * 100 + c;
}

int gcd(int a, int b, int r) {
  while (b != 0) {
    r = a % b;
    a = b;
    b = r;
  }
  return a;
}

int find(int n, int i) {
  while (true) {
    if (i * i >= n) break;
    i = i + 1;
  }
  return i;
}

void table(int i, int j) {
  while (i < 3) {
    j = 0;
    while (j < 2) {
      printint(i * 10 + j);
      j = j + 1;
    }
    i = i + 1;
  }
}

void main() {
  printint(sum(100, 0, 0));
  printint(assign(1, 2, 3));
  printint(gcd(84, 36, 0));
  printint(find(50, 0));
  table(0, 0);
}
