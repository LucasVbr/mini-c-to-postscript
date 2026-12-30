#include <nothing.h>
void printint(int n);
void f(int a, int b);     // a declaration, then the definition below

/* A comment
   on several lines: * / 1.5 é */
int div_vars(int a, int b) { return a/b; }

void f(int a, int b) {
  ;
  if (a == 1)
    if (b == 1) printint(11);
    else printint(12);
  if (a == 2) { } else printint(a);
}

void main() {
  printint(div_vars(12, 4));
  f(1, 1);
  f(1, 2);
  f(2, 0);
  { printint(0); { } }
}
