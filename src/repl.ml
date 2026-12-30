(* Loaded by "make repl", to try the functions of the compiler:

   parse "examples/rectangles.c";;
   print_string (compile "examples/rectangles.c");;
   run_test "examples/rectangles.c" "build/rectangles.ps";;
*)

#load "lang.cmo";;
#load "parser.cmo";;
#load "lexer.cmo";;
#load "typing.cmo";;
#load "instrs.cmo";;
#load "gen.cmo";;
#load "interf.cmo";;

open Interf;;
open Lang;;
open Instrs;;
