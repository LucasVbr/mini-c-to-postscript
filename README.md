# Mini-C to PostScript

A compiler written in OCaml that turns Mini-C, a small C-like language, into [PostScript](https://en.wikipedia.org/wiki/PostScript), the stack-based language of printers.

<p align="center">
  <img src="docs/images/tree.png" alt="Fractal tree" width="200">
  <img src="docs/images/sierpinski.png" alt="Sierpinski triangle" width="200">
  <img src="docs/images/spiral.png" alt="Colored spiral with text" width="200">
  <img src="docs/images/rectangles.png" alt="Nested and chained squares" width="200">
</p>

It started as a university project (third year of a computer science degree, 2023). The [assignment](docs/sujet.pdf) is in French. The original version is available in the [`rendu-2023`](https://github.com/LucasVbr/mini-c-to-postscript/releases/tag/rendu-2023) release. The code generation, missing at the time, was completed in December 2026.

## Example

```c
/* Native PostScript procedures are declared, not defined */
void newpath();
void moveto(float x, float y);
void rlineto(float x, float y);
void closepath();
void stroke();

void square(float x, float y, float a) {
  newpath();
  moveto(x, y);
  rlineto(a, 0.);
  rlineto(0., a);
  rlineto(-. a, 0.);
  closepath();
  stroke();
}

void main() {
  square(100., 100., 200.);
}
```

becomes:

```postscript
%!PS-Adobe-2.0
/square {
  newpath
  2 index 2 index moveto
  0 index 0. rlineto
  0. 1 index rlineto
  0. 1 index sub 0. rlineto
  closepath
  stroke
  pop pop pop
} def

/main { 100. 100. 200. square } def

main
showpage
```

## Getting started

You need [OCaml](https://ocaml.org/install) and [Dune](https://dune.build/). [Ghostscript](https://ghostscript.com/) is needed to view the result and to run the tests.

```bash
brew install ocaml dune ghostscript            # macOS
sudo apt install ocaml ocaml-dune ghostscript  # Debian, Ubuntu
```

```bash
dune build                                    # build the compiler
dune exec minic -- examples/tree.c tree.ps    # compile a program
ps2pdf tree.ps                                # convert the drawing to PDF
```

| Command | Description |
|---|---|
| `dune build` | Build the compiler |
| `dune test` | Run the tests |
| `dune build @examples` | Draw the examples as PDF files in `_build/default/examples/` |
| `dune utop src` | Try the functions of the compiler (needs [utop](https://github.com/ocaml-community/utop)) |
| `dune clean` | Remove the generated files |

## The language

Mini-C is called "Cps" in the assignment.

- **Types**: `int`, `float`, `bool`, `string`, `lit` (PostScript names such as `/Helvetica`) and `void`.
- **Operators**: as in OCaml, `+ - * / %` are for integers and `+. -. *. /.` for floats. There is no implicit conversion. Comparisons, `&&`, `||` and `? :` work as in C.
- **Statements**: assignment, function call, `if`, `else`, `while`, `for`, `break` and `return`.
- **Functions** can be recursive and defined in any order. A function that is only declared is a native PostScript operator.
- The program starts with `void main()`.

Limits:

- There are no local variables: add a parameter instead, as in [`spiral.c`](examples/spiral.c).
- `return` must be the last statement of a branch, and is not allowed inside a loop.

Errors are reported before anything is written:

```
error: program.c: in 'f': 'a' is of type int, not float
```

## How it works

| Step | File |
|---|---|
| Command line | `bin/main.ml` |
| Whole compilation | `src/interf.ml` |
| Lexical analysis (ocamllex) | `src/lexer.mll` |
| Parsing (ocamlyacc) | `src/parser.mly` |
| Syntax tree of the source | `src/lang.ml` |
| Type checking | `src/typing.ml` |
| Code generation | `src/gen.ml` |
| PostScript instructions | `src/instrs.ml` |

```
bin/        the command line
src/        the compiler, as a library
examples/   programs to compile
tests/      typing tests, programs with a known result, programs with an error
docs/       assignment and images
```

PostScript has no named parameters, only a stack. The compiler tracks the position of each parameter, so that `x` becomes `2 index`: copy the value found two places below the top. At the end, each function removes its parameters from the stack and leaves its result, just like native operators.

## Authors

- **Laurian Dufrechou** ([@Laurian-Dufrechou](https://github.com/Laurian-Dufrechou))
- **Gaël Brugues** ([@Gagl08](https://github.com/Gagl08))
- **Lucàs Vabre** ([@LucasVbr](https://github.com/LucasVbr))
