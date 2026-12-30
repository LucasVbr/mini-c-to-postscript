(* Compilation functions *)

open Lang
open Instrs

(* Calling convention: the caller pushes the arguments from left to right, and the
   function finds its parameters on the stack. When it ends, a procedure has removed
   its arguments, and a function has replaced them with its result, exactly like the
   native Postscript operators. *)

(* Operators used by the generated code. A function of the program with one of these
   names is renamed, otherwise it would replace the operator. A dot cannot appear in
   the name of a function, so the new name is always free. *)
let used_operators = [
  "add"; "sub"; "mul"; "idiv"; "mod"; "div"; "eq"; "ge"; "gt"; "le"; "lt"; "ne"; "not";
  "index"; "roll"; "exch"; "pop"; "if"; "ifelse"; "loop"; "exit"; "def"; "showpage";
]

let gen_fname defined name =
  if List.mem name defined && List.mem name used_operators then name ^ ".cps" else name

(* What the generation needs to know about the current function *)
type context = {
  params: vname list;
  defined: fname list;   (* functions defined by the program *)
}

(* Number of parameters above the given one on the stack *)
let depth context name =
  let rec position i = function
    | [] -> failwith ("Variable undefined: " ^ name)
    | x :: rest -> if x = name then i else position (i + 1) rest
  in
  List.length context.params - 1 - position 0 context.params

(* ************************************************************ *)
(* **** Compilation of expressions / statements            **** *)
(* ************************************************************ *)

let gen_barith = function
  | BAadd | BAfadd -> "add"
  | BAsub | BAfsub -> "sub"
  | BAmul | BAfmul -> "mul"
  | BAdiv -> "idiv"
  | BAmod -> "mod"
  | BAfdiv -> "div"

let gen_bcompar = function
  | BCeq -> "eq"
  | BCge -> "ge"
  | BCgt -> "gt"
  | BCle -> "le"
  | BClt -> "lt"
  | BCne -> "ne"

(* n values and k positions, as in the Postscript operator roll *)
let roll n k = [IVal (IntV n); IVal (IntV k); IOper "roll"]

(* temps: number of temporary values pushed above the parameters *)
let rec gen_expr context temps = function
  | Const value -> [IVal value]
  | VarE name -> [IVar (depth context name + temps)]
  (* As in C, the second operand is only evaluated if it is needed *)
  | BinOp (BBool BBand, expr1, expr2) ->
    gen_expr context temps (CondE (expr1, expr2, Const (BoolV false)))
  | BinOp (BBool BBor, expr1, expr2) ->
    gen_expr context temps (CondE (expr1, Const (BoolV true), expr2))
  | BinOp (BArith op, expr1, expr2) -> gen_operands context temps expr1 expr2 (gen_barith op)
  | BinOp (BCompar op, expr1, expr2) -> gen_operands context temps expr1 expr2 (gen_bcompar op)
  | CondE (cond, expr1, expr2) ->
    gen_expr context temps cond
    @ [IBloc (ISeq (gen_expr context temps expr1));
       IBloc (ISeq (gen_expr context temps expr2));
       IOper "ifelse"]
  | CallE (name, args) -> gen_call context temps name args

and gen_operands context temps expr1 expr2 operator =
  gen_expr context temps expr1 @ gen_expr context (temps + 1) expr2 @ [IOper operator]

and gen_call context temps name args =
  List.concat (List.mapi (fun i arg -> gen_expr context (temps + i) arg) args)
  @ [IOper (gen_fname context.defined name)]

let rec gen_cmd context cmd =
  match cmd with
  | Skip -> ISeq []
  | Exit -> ISeq [IOper "exit"]
  | Assign (name, expr) ->
    let d = depth context name in
    (* Replace the old value, d places below the new one *)
    let store =
      if d = 0 then [IOper "exch"; IOper "pop"]
      else roll (d + 2) (-1) @ [IOper "pop"] @ roll (d + 1) 1
    in
    ISeq (gen_expr context 0 expr @ store)
  | Seq (cmd1, cmd2) -> ISeq [gen_cmd context cmd1; gen_cmd context cmd2]
  | CondC (cond, cmd1, Skip) ->
    ISeq (gen_expr context 0 cond @ [IBloc (gen_cmd context cmd1); IOper "if"])
  | CondC (cond, Skip, cmd2) ->
    ISeq (gen_expr context 0 cond @ [IOper "not"; IBloc (gen_cmd context cmd2); IOper "if"])
  | CondC (cond, cmd1, cmd2) ->
    ISeq (gen_expr context 0 cond
          @ [IBloc (gen_cmd context cmd1); IBloc (gen_cmd context cmd2); IOper "ifelse"])
  | Loop body -> ILoop (gen_cmd context body)
  | CallC (name, args) -> ISeq (gen_call context 0 name args)
  (* A return is always the last command of a function, see Typing.tp_cmd *)
  | Return expr -> ISeq (gen_expr context 0 expr)

let gen_fundefn defined (Fundefn (Fundecl (tp, name, vardecls), body)) =
  let params = List.map (fun (Vardecl (_, param)) -> param) vardecls in
  let n = List.length params in
  (* Move the result under the parameters, then remove them *)
  let clean =
    (if tp <> VoidT && n > 0 then roll (n + 1) 1 else [])
    @ List.map (fun _ -> IOper "pop") params
  in
  IDef (gen_fname defined name, ISeq [gen_cmd { params; defined } body; ISeq clean])

let gen_prog (Prog (_, fundefns)) =
  let defined = List.map (fun (Fundefn (Fundecl (_, name, _), _)) -> name) fundefns in
  ISeq (List.map (gen_fundefn defined) fundefns @ [ISeq [IOper "main"]; ISeq [IOper "showpage"]])
