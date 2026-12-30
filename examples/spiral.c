/* Loops, conditions and text */

float sin(float angle);
float cos(float angle);
void newpath();
void moveto(float x, float y);
void arc(float x, float y, float r, int from, int to);
void fill();
void sethsbcolor(float hue, float saturation, float brightness);
void setgray(float level);
void selectfont(lit font, float size);
void show(string text);

/* angle and r are local variables: they are given as extra parameters */
void spiral(float x, float y, float angle, float r) {
  for (angle = 0.; angle < 1440.; angle = angle +. 12.) {
    r = angle /. 7.;
    if (r > 200.) break;
    sethsbcolor(angle /. 1440., 0.7, 0.8);
    newpath();
    arc(x +. r *. cos(angle), y +. r *. sin(angle), 1. +. r /. 25., 0, 360);
    fill();
  }
}

void main() {
  spiral(300., 450., 0., 0.);
  setgray(0.2);
  selectfont(/Helvetica, 20.);
  moveto(215., 190.);
  show("Hello, Postscript!");
}
