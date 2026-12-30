%{
open Lang

(* The language has no unary minus: -e is read as 0 - e *)
let negate = function
  | Const (IntV n) -> Const (IntV (-n))
  | Const (FloatV f) -> Const (FloatV (-. f))
  | e -> BinOp (BArith BAsub, Const (IntV 0), e)

(* while (e) c: leave the loop as soon as e is false *)
let while_loop cond body = Loop (Seq (CondC (cond, Skip, Exit), body))
%}

%token <string> IDENTIFIER
%token <string> LITCONSTANT
%token <string> STRINGCONSTANT
%token <Lang.tp> TP
%token <bool> BCONSTANT
%token <int> INTCONSTANT
%token <float> FLOATCONSTANT
%token PLUS MINUS TIMES DIV MOD FPLUS FMINUS FTIMES FDIV
%token LPAREN RPAREN LBRACE RBRACE
%token EQ COMMA SEMICOLON COLON QMARK
%token IF ELSE WHILE FOR BREAK RETURN
%token BCEQ BCGE BCGT BCLE BCLT BCNE BLAND BLOR
%token EOF

/* An else belongs to the closest if */
%nonassoc THEN
%nonassoc ELSE

/* From the lowest to the highest priority, as in C */
%right QMARK COLON
%left BLOR
%left BLAND
%left BCEQ BCNE
%left BCGE BCGT BCLE BCLT
%left PLUS MINUS FPLUS FMINUS
%left TIMES DIV FDIV FTIMES MOD
%nonassoc UMINUS

%start start
%type <Lang.prog> start

%%

start: program EOF { $1 }
;

/* Declarations and definitions, in any order */
program:
  | /* empty */ { Prog ([], []) }
  | fundecl SEMICOLON program { let Prog (decls, defns) = $3 in Prog ($1 :: decls, defns) }
  | fundefn program { let Prog (decls, defns) = $2 in Prog (decls, $1 :: defns) }
;

fundefn: fundecl compound_statement { Fundefn ($1, $2) }
;

fundecl: TP IDENTIFIER LPAREN vardecl_list_opt RPAREN { Fundecl ($1, $2, $4) }
;

vardecl_list_opt:
  | /* empty */ { [] }
  | vardecl_list { $1 }
;

vardecl_list:
  | vardecl { [$1] }
  | vardecl COMMA vardecl_list { $1 :: $3 }
;

vardecl: TP IDENTIFIER { Vardecl ($1, $2) }
;


/* Expressions */

constant:
  | LITCONSTANT { LitV $1 }
  | STRINGCONSTANT { StringV $1 }
  | BCONSTANT { BoolV $1 }
  | INTCONSTANT { IntV $1 }
  | FLOATCONSTANT { FloatV $1 }
;

expression:
  | constant { Const $1 }
  | IDENTIFIER { VarE $1 }
  | IDENTIFIER LPAREN expr_list_opt RPAREN { CallE ($1, $3) }
  | LPAREN expression RPAREN { $2 }

  | expression PLUS expression { BinOp (BArith BAadd, $1, $3) }
  | expression MINUS expression { BinOp (BArith BAsub, $1, $3) }
  | expression TIMES expression { BinOp (BArith BAmul, $1, $3) }
  | expression DIV expression { BinOp (BArith BAdiv, $1, $3) }
  | expression MOD expression { BinOp (BArith BAmod, $1, $3) }
  | expression FPLUS expression { BinOp (BArith BAfadd, $1, $3) }
  | expression FMINUS expression { BinOp (BArith BAfsub, $1, $3) }
  | expression FTIMES expression { BinOp (BArith BAfmul, $1, $3) }
  | expression FDIV expression { BinOp (BArith BAfdiv, $1, $3) }
  | MINUS expression %prec UMINUS { negate $2 }
  | FMINUS expression %prec UMINUS { BinOp (BArith BAfsub, Const (FloatV 0.), $2) }

  | expression BCEQ expression { BinOp (BCompar BCeq, $1, $3) }
  | expression BCNE expression { BinOp (BCompar BCne, $1, $3) }
  | expression BCLT expression { BinOp (BCompar BClt, $1, $3) }
  | expression BCGT expression { BinOp (BCompar BCgt, $1, $3) }
  | expression BCLE expression { BinOp (BCompar BCle, $1, $3) }
  | expression BCGE expression { BinOp (BCompar BCge, $1, $3) }
  | expression BLAND expression { BinOp (BBool BBand, $1, $3) }
  | expression BLOR expression { BinOp (BBool BBor, $1, $3) }

  | expression QMARK expression COLON expression { CondE ($1, $3, $5) }
;

expr_list_opt:
  | /* empty */ { [] }
  | expr_list { $1 }
;

expr_list:
  | expression { [$1] }
  | expression COMMA expr_list { $1 :: $3 }
;


/* Statements */

compound_statement: LBRACE statement_list RBRACE { $2 }
;

/* No Skip after the last statement: a function must end with its return */
statement_list:
  | /* empty */ { Skip }
  | statements { $1 }
;

statements:
  | statement { $1 }
  | statement statements { Seq ($1, $2) }
;

statement:
  | compound_statement { $1 }
  | SEMICOLON { Skip }
  | assignation SEMICOLON { $1 }
  | IDENTIFIER LPAREN expr_list_opt RPAREN SEMICOLON { CallC ($1, $3) }
  | RETURN expression SEMICOLON { Return $2 }
  | BREAK SEMICOLON { Exit }
  | IF LPAREN expression RPAREN statement %prec THEN { CondC ($3, $5, Skip) }
  | IF LPAREN expression RPAREN statement ELSE statement { CondC ($3, $5, $7) }
  | WHILE LPAREN expression RPAREN statement { while_loop $3 $5 }
  | FOR LPAREN assignation SEMICOLON expression SEMICOLON assignation RPAREN statement
      { Seq ($3, while_loop $5 (Seq ($9, $7))) }
;

assignation: IDENTIFIER EQ expression { Assign ($1, $3) }
;
