void printint(int n);
void printfloat(float x);
void printbool(bool b);
void printstring(string s);
float sqrt(float x);

/* Divides by zero if both operands are evaluated */
bool safe(int n) { return n != 0 && 10 / n > 1; }
bool safe_or(int n) { return n == 0 || 10 / n > 1; }

int opposite(int n) { return -n; }

/* Same name as an operator of the generated code */
int sub(int a, int b) { return a * 1000 - b; }

void main() {
  printint(2 + 3 * 4 - 10 / 3 - 1);
  printint((2 + 3) * 4 % 7);
  printbool(2 + 3 < 5 && 3 * 1 + 4 >= 5);
  printint(false ? 1 : true ? 2 : 3);
  printfloat(1.5 +. 2.5 *. 3.);
  printfloat(sqrt(16.) -. 1. /. 4.);
  printfloat(-2.5);
  printbool(safe(0));
  printbool(safe(3));
  printbool(safe_or(0));
  printint(opposite(5) + 1);
  printint(sub(2, 1) - 1);
  printstring("hello (world) \ :)");
  printbool("a" == "b");
}
