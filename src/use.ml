#load "lang.cmo";;
#load "parser.cmo" ;;
#load "lexer.cmo" ;;
#load "typing.cmo";;
#load "instrs.cmo";;
#load "gen.cmo";;
#load "interf.cmo";;

open Interf;;
open Lang;;
open Instrs;;

(* For using the parser:

- Run make, then evaluate this file (use.ml) from the src folder
- parse "../examples/rectangles.c" ;;

* For code generation:

- Run make, then evaluate this file (use.ml) from the src folder
- run_test "../examples/rectangles.c" "../rectangles.ps";;
*)
