/* Fractal tree, with the native sin and cos functions (angles in degrees) */

float sin(float angle);
float cos(float angle);
void newpath();
void moveto(float x, float y);
void rlineto(float x, float y);
void stroke();
void setlinewidth(float w);
void setrgbcolor(float r, float g, float b);

void branch(int d, float x, float y, float angle, float length, float dx, float dy) {
  if (d > 0) {
    dx = length *. cos(angle);
    dy = length *. sin(angle);

    if (d > 3) setrgbcolor(0.35, 0.25, 0.18);
    else setrgbcolor(0.21, 0.45, 0.4);

    setlinewidth(length /. 12.);
    newpath();
    moveto(x, y);
    rlineto(dx, dy);
    stroke();

    branch(d - 1, x +. dx, y +. dy, angle +. 24., length *. 0.78, 0., 0.);
    branch(d - 1, x +. dx, y +. dy, angle -. 30., length *. 0.74, 0., 0.);
  }
}

void main() {
  branch(11, 310., 180., 90., 120., 0., 0.);
}
