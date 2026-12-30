(* Typechecking of source programs *)

open Lang

exception Type_error of string

let error fmt = Printf.ksprintf (fun message -> raise (Type_error message)) fmt

(* Environments *)
type environment = {
    localvars: (vname * tp) list;
    funbind: fundecl list
}

let string_of_tp = function
    | BoolT -> "bool"
    | FloatT -> "float"
    | IntT -> "int"
    | LitT -> "lit"
    | StringT -> "string"
    | VoidT -> "void"

let string_of_signature params =
    "(" ^ String.concat ", " (List.map string_of_tp params) ^ ")"

let tp_vardecl (Vardecl (tp, _)) = tp
let name_of_vardecl (Vardecl (_, name)) = name
let name_of_fundecl (Fundecl (_, name, _)) = name

(* First element found twice in a list *)
let rec find_duplicate = function
    | [] -> None
    | x :: rest -> if List.mem x rest then Some x else find_duplicate rest


(* Recherche dans l'environnement *)
let find_var (env: environment) (name: vname) =
    match List.assoc_opt name env.localvars with
    | Some tp -> tp
    | None -> error "unknown variable '%s'" name

let find_fun (env: environment) (name: fname) =
    match List.find_opt (fun decl -> name_of_fundecl decl = name) env.funbind with
    | Some decl -> decl
    | None -> error "unknown function '%s'" name


(* ----- Typage d'une expression ----- *)
let tp_const = function
    | BoolV _ -> BoolT
    | FloatV _ -> FloatT
    | IntV _ -> IntT
    | LitV _ -> LitT
    | StringV _ -> StringT

(* Type of the operands and of the result of an arithmetic operator *)
let tp_barith = function
    | BAadd | BAsub | BAmul | BAdiv | BAmod -> IntT
    | BAfadd | BAfsub | BAfmul | BAfdiv -> FloatT

let rec tp_expr (env: environment) (expression: expr) =
    match expression with
    | Const value -> tp_const value
    | VarE name -> find_var env name
    | BinOp (op, expr1, expr2) -> tp_binop op (tp_expr env expr1) (tp_expr env expr2)
    | CondE (cond, expr1, expr2) ->
        let tp1 = tp_expr env expr1 and tp2 = tp_expr env expr2 in
        if tp_expr env cond <> BoolT
        then error "the condition of '?' must be a bool"
        else if tp1 <> tp2
        then error "both sides of ':' must have the same type, not %s and %s"
            (string_of_tp tp1) (string_of_tp tp2)
        else tp1
    | CallE (name, args) ->
        let tp = tp_call env name args in
        if tp = VoidT
        then error "'%s' does not return a value" name
        else tp

and tp_binop op tp1 tp2 =
    let expect tp =
        if tp1 <> tp || tp2 <> tp
        then error "this operation expects two %ss, not %s and %s%s"
            (string_of_tp tp) (string_of_tp tp1) (string_of_tp tp2)
            (if tp = IntT && tp1 = FloatT && tp2 = FloatT
             then " (use +. -. *. /. for floats)" else "")
    in
    match op with
    | BArith barith -> let tp = tp_barith barith in expect tp; tp
    | BBool _ -> expect BoolT; BoolT
    | BCompar compar ->
        if tp1 <> tp2
        then error "cannot compare %s and %s" (string_of_tp tp1) (string_of_tp tp2)
        else if not (List.mem compar [BCeq; BCne]) && not (List.mem tp1 [IntT; FloatT; StringT])
        then error "values of type %s have no order" (string_of_tp tp1)
        else BoolT

(* Type returned by a function, or VoidT for a procedure *)
and tp_call env name args =
    let Fundecl (tp, _, params) = find_fun env name in
    let expected = List.map tp_vardecl params
    and given = List.map (tp_expr env) args in
    if given <> expected
    then error "'%s' expects %s, not %s" name
        (string_of_signature expected) (string_of_signature given)
    else tp


(* ----- Typage d'une commande ----- *)

(* A command that returns a value has the type of this value, the others have type VoidT *)
let rec tp_cmd ?(in_loop = false) (env: environment) (cmd: com) =
    match cmd with
    | Skip -> VoidT
    | Exit -> if in_loop then VoidT else error "'break' outside of a loop"
    | Assign (name, expr) ->
        let tp_var = find_var env name and tp = tp_expr env expr in
        if tp_var <> tp
        then error "'%s' is of type %s, not %s" name (string_of_tp tp_var) (string_of_tp tp)
        else VoidT
    | Seq (cmd1, cmd2) ->
        if tp_cmd ~in_loop env cmd1 <> VoidT
        then error "unreachable code after a return"
        else tp_cmd ~in_loop env cmd2
    | CondC (cond, cmd1, cmd2) ->
        let tp1 = tp_cmd ~in_loop env cmd1 and tp2 = tp_cmd ~in_loop env cmd2 in
        if tp_expr env cond <> BoolT
        then error "the condition of 'if' or of a loop must be a bool"
        else if tp1 <> tp2
        then error "both branches of 'if' must return the same type, not %s and %s"
            (string_of_tp tp1) (string_of_tp tp2)
        else tp1
    | Loop body ->
        if tp_cmd ~in_loop:true env body <> VoidT
        then error "'return' is not allowed inside a loop"
        else VoidT
    | CallC (name, args) ->
        if tp_call env name args <> VoidT
        then error "the value returned by '%s' is not used" name
        else VoidT
    | Return expr -> tp_expr env expr


(* ----- Typage d'une définition de fonction ----- *)
let check_fundecl (Fundecl (_, name, params)) =
    if List.exists (fun param -> tp_vardecl param = VoidT) params
    then error "in '%s': a parameter cannot be of type void" name;
    match find_duplicate (List.map name_of_vardecl params) with
    | Some param -> error "in '%s': two parameters are named '%s'" name param
    | None -> ()

let tp_fundefn (env: environment) (Fundefn (Fundecl (tp, name, params) as decl, body)) =
    check_fundecl decl;
    let localvars = List.map (fun (Vardecl (tp, name)) -> (name, tp)) params in
    let tp_body =
        try tp_cmd { env with localvars } body
        with Type_error message -> error "in '%s': %s" name message
    in
    if tp_body <> tp
    then error "'%s' must return %s, not %s" name (string_of_tp tp) (string_of_tp tp_body)
    else tp


(* ----- Typage d'un programme ----- *)

(* A function can be declared before its definition, with the same signature *)
let check_prototype defined (Fundecl (tp, name, params)) =
    match List.find_opt (fun decl -> name_of_fundecl decl = name) defined with
    | Some (Fundecl (tp', _, params'))
        when tp <> tp' || List.map tp_vardecl params <> List.map tp_vardecl params' ->
        error "the declaration and the definition of '%s' are different" name
    | _ -> ()

let check_unique kind decls =
    match find_duplicate (List.map name_of_fundecl decls) with
    | Some name -> error "'%s' is %s twice" name kind
    | None -> ()

(* Raises Type_error if the program is not correct *)
let check_prog (Prog (fundecls, fundefns)) =
    let defined = List.map (fun (Fundefn (decl, _)) -> decl) fundefns in
    check_unique "declared" fundecls;
    check_unique "defined" defined;
    List.iter check_fundecl fundecls;
    List.iter (check_prototype defined) fundecls;
    let env = { localvars = []; funbind = defined @ fundecls } in
    List.iter (fun fundefn -> ignore (tp_fundefn env fundefn)) fundefns;
    match List.find_opt (fun decl -> name_of_fundecl decl = "main") defined with
    | Some (Fundecl (VoidT, _, [])) -> ()
    | Some _ -> error "'main' must be declared as: void main()"
    | None -> error "the program has no 'main' function"
