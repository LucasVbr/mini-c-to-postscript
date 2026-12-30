/* Sierpinski triangle: each triangle is replaced by three smaller ones */

void newpath();
void moveto(float x, float y);
void rlineto(float x, float y);
void closepath();
void fill();
void setrgbcolor(float r, float g, float b);

void triangle(float x, float y, float side) {
  newpath();
  moveto(x, y);
  rlineto(side, 0.);
  rlineto(-. (side /. 2.), side *. 0.866);
  closepath();
  fill();
}

void sierpinski(int d, float x, float y, float side) {
  if (d == 0) {
    triangle(x, y, side);
  } else {
    side = side /. 2.;
    sierpinski(d - 1, x, y, side);
    sierpinski(d - 1, x +. side, y, side);
    sierpinski(d - 1, x +. side /. 2., y +. side *. 0.866, side);
  }
}

void main() {
  setrgbcolor(0.25, 0.38, 0.51);
  sierpinski(6, 50., 200., 500.);
}
