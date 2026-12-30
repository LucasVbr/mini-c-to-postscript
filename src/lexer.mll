{
  open Lexing
  open Parser
  open Lang

  exception Lexerror of string

  (* '/' starts a literal (/Times-Roman), but is a division after an operand (a/b).
     So the lexer remembers whether the previous token ends an operand. *)
  let after_operand = ref false

  let operand tok = after_operand := true; tok
  let other tok = after_operand := false; tok

  (* Give back everything but the first character of the lexeme *)
  let keep_first_char lexbuf =
    let extra = lexeme_end lexbuf - lexeme_start lexbuf - 1 in
    lexbuf.lex_curr_pos <- lexbuf.lex_curr_pos - extra;
    lexbuf.lex_curr_p <- { lexbuf.lex_curr_p with pos_cnum = lexbuf.lex_curr_p.pos_cnum - extra }

  let keywords = [
    ("int", TP IntT); ("float", TP FloatT); ("bool", TP BoolT);
    ("string", TP StringT); ("lit", TP LitT); ("void", TP VoidT);
    ("and", BLAND); ("or", BLOR);
    ("if", IF); ("else", ELSE); ("while", WHILE); ("for", FOR);
    ("break", BREAK); ("return", RETURN);
  ]

  let word = function
    | "true" | "True" -> operand (BCONSTANT true)
    | "false" | "False" -> operand (BCONSTANT false)
    | s ->
      match List.assoc_opt s keywords with
      | Some keyword -> other keyword
      | None -> operand (IDENTIFIER s)
}

let digit   = ['0'-'9']
let alph    = ['a'-'z' 'A'-'Z']
let ident   = alph (alph | digit | '_')*
let literal = '/' alph (alph | digit | '-' | '_')*
let blancs  = [' ' '\t' '\r']+

rule token = parse
| blancs                    { token lexbuf }
| '\n'                      { new_line lexbuf; token lexbuf }
| '#' [^ '\n']*             { token lexbuf }    (* C include directives --> ignore *)
| "//" [^ '\n']*            { token lexbuf }
| "/*"                      { comment lexbuf; token lexbuf }

| '('   { other LPAREN }
| ')'   { operand RPAREN }
| '{'   { other LBRACE }
| '}'   { other RBRACE }
| ','   { other COMMA }
| ';'   { other SEMICOLON }
| ':'   { other COLON }
| '?'   { other QMARK }

| "+."  { other FPLUS }
| "-."  { other FMINUS }
| "*."  { other FTIMES }
| "/."  { other FDIV }
| '+'   { other PLUS }
| '-'   { other MINUS }
| '*'   { other TIMES }
| '/'   { other DIV }
| '%'   { other MOD }

| "=="  { other BCEQ }
| "!="  { other BCNE }
| "<="  { other BCLE }
| ">="  { other BCGE }
| '<'   { other BCLT }
| '>'   { other BCGT }
| "&&"  { other BLAND }
| "||"  { other BLOR }
| '='   { other EQ }

| digit+ '.' digit* as s    { operand (FLOATCONSTANT (float_of_string s)) }
| digit+ as s
    { match int_of_string_opt s with
      | Some n -> operand (INTCONSTANT n)
      | None -> raise (Lexerror "integer too large") }
| literal as l
    { if !after_operand
      then (keep_first_char lexbuf; other DIV)
      else operand (LITCONSTANT (String.sub l 1 (String.length l - 1))) }
| '"' ([^ '"' '\n']* as s) '"'  { operand (STRINGCONSTANT s) }
| ident as s                { word s }

| eof   { EOF }
| _     { raise (Lexerror "unrecognized symbol") }

and comment = parse
| "*/"  { () }
| '\n'  { new_line lexbuf; comment lexbuf }
| eof   { raise (Lexerror "unterminated comment") }
| _     { comment lexbuf }
