(* Datatypes for Postscript instructions *)

open Lang

type instr =
  IVal of value
| IVar of int
| IOper of string
| IBloc of instr
| ISeq of instr list
| ILoop of instr
| IDef of fname * instr

(* Parentheses delimit strings in Postscript *)
let escape_string s =
  let escape = function
    | '(' | ')' | '\\' as c -> Printf.sprintf "\\%c" c
    | c -> String.make 1 c
  in
  String.concat "" (List.map escape (List.of_seq (String.to_seq s)))

let string_of_value = function
  | BoolV b -> string_of_bool b
  | FloatV f -> string_of_float f
  | IntV n -> string_of_int n
  | LitV l -> "/" ^ l
  | StringV s -> "(" ^ escape_string s ^ ")"

(* Longest block written on a single line *)
let max_width = 60

let rec string_of_instr ?(indent = "") instr =
  match instr with
  | IVal value -> string_of_value value
  | IVar n -> string_of_int n ^ " index"
  | IOper name -> name
  | IBloc body -> string_of_bloc indent body
  | ILoop body -> string_of_bloc indent body ^ " loop"
  | IDef (name, body) -> "/" ^ name ^ " " ^ string_of_bloc indent body ^ " def\n"
  | ISeq instrs -> string_of_seq indent instrs

and string_of_bloc indent body =
  let inner = indent ^ "  " in
  let text = string_of_instr ~indent:inner body in
  if text = "" then "{}"
  else if String.contains text '\n' || String.length text > max_width
  then "{\n" ^ inner ^ text ^ "\n" ^ indent ^ "}"
  else "{ " ^ text ^ " }"

(* Commands (ISeq, ILoop, IDef) are on their own line, the rest is separated by spaces *)
and string_of_seq indent instrs =
  let is_command = function ISeq _ | ILoop _ | IDef _ -> true | _ -> false in
  let rec aux = function
    | [] -> ""
    | [instr] -> string_of_instr ~indent instr
    | instr1 :: (instr2 :: _ as rest) ->
      let separator =
        if is_command instr1 || is_command instr2 then "\n" ^ indent else " "
      in
      string_of_instr ~indent instr1 ^ separator ^ aux rest
  in
  aux (List.filter (fun instr -> instr <> ISeq []) instrs)
