(* Interface with parser *)

exception Compile_error of string

let error fmt = Printf.ksprintf (fun message -> raise (Compile_error message)) fmt

let parse infile =
  let channel = open_in infile in
  let lexbuf = Lexing.from_channel channel in
  Lexer.after_operand := false;
  let fail message =
    let start = lexbuf.Lexing.lex_start_p in
    error "%s:%d:%d: %s" infile start.Lexing.pos_lnum
      (start.Lexing.pos_cnum - start.Lexing.pos_bol + 1) message
  in
  Fun.protect ~finally:(fun () -> close_in channel) (fun () ->
    try Parser.start Lexer.token lexbuf with
    | Lexer.Lexerror message -> fail message
    | Parsing.Parse_error ->
      match Lexing.lexeme lexbuf with
      | "" -> fail "syntax error at the end of the file"
      | lexeme -> fail (Printf.sprintf "syntax error near '%s'" lexeme))

let compile infile =
  let prog = parse infile in
  (try Typing.check_prog prog
   with Typing.Type_error message -> error "%s: %s" infile message);
  "%!PS-Adobe-2.0\n" ^ Instrs.string_of_instr (Gen.gen_prog prog) ^ "\n"

(* The output file is only written if the compilation succeeds *)
let run_test infile outfile =
  let code = compile infile in
  let outf = open_out outfile in
  output_string outf code;
  close_out outf;
  print_endline ("generated " ^ outfile)
