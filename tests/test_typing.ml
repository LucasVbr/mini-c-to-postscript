(* Tests of the typing functions, on abstract syntax *)

open Minic.Lang
open Minic.Typing

let is_correct prog =
    try check_prog prog; true
    with Type_error _ -> false

let test_tp_expr =
    let function_to_test = tp_expr {
        localvars=[
            ("i", IntT);
            ("f", FloatT);
            ("b", BoolT);
            ("l", LitT);
            ("s", StringT);
        ];
        funbind=[
            Fundecl(BoolT, "fun1", [Vardecl(IntT, "a"); Vardecl(FloatT, "b")])
        ]
    }
    and input_values = [
        Const(BoolV(true));
        Const(FloatV(10.98));
        Const(IntV(10));
        Const(LitV("l"));
        Const(StringV("Hello"));

        VarE("b");
        VarE("f");
        VarE("i");
        VarE("l");
        VarE("s");
        
        BinOp(BArith(BAadd), Const(IntV(5)), VarE("i"));
        BinOp(BArith(BAsub), Const(IntV(5)), VarE("i"));
        BinOp(BArith(BAmul), Const(IntV(5)), VarE("i"));
        BinOp(BArith(BAdiv), Const(IntV(5)), VarE("i"));
        BinOp(BArith(BAmod), Const(IntV(5)), VarE("i"));

        BinOp(BArith(BAfadd), Const(FloatV(5.)), VarE("f"));
        BinOp(BArith(BAfsub), Const(FloatV(5.)), VarE("f"));
        BinOp(BArith(BAfmul), Const(FloatV(5.)), VarE("f"));
        BinOp(BArith(BAfdiv), Const(FloatV(5.)), VarE("f"));
        
        BinOp(BCompar(BCeq), VarE("i"), VarE("i"));
        BinOp(BCompar(BCge), VarE("i"), VarE("i"));
        BinOp(BCompar(BCgt), VarE("i"), VarE("i"));
        BinOp(BCompar(BCle), VarE("i"), VarE("i"));
        BinOp(BCompar(BClt), VarE("i"), VarE("i"));
        BinOp(BCompar(BCne), VarE("i"), VarE("i"));

        BinOp(BBool(BBand), VarE("b"), VarE("b"));
        BinOp(BBool(BBor), VarE("b"), VarE("b"));

        (* (4 >= 5) ? 7 : 8 -> IntT *)
        CondE(
            BinOp(BCompar(BCge), Const(IntV(4)), Const(IntV(5))),
            Const(IntV(7)),
            Const(IntV(8))
        );

        CallE("fun1", [VarE("i"); VarE("f")]);
        (* CallE("fun2", [VarE("i"); VarE("f")]); *)
        (* CallE("fun1", [VarE("b"); VarE("f")]); *)
    ] and expected_result = [
        BoolT; FloatT; IntT; LitT; StringT;
        BoolT; FloatT; IntT; LitT; StringT;
        IntT; IntT; IntT; IntT; IntT;
        FloatT; FloatT; FloatT; FloatT;
        BoolT; BoolT; BoolT; BoolT; BoolT; BoolT;
        BoolT; BoolT;

        IntT;
        BoolT;
    ] in
    (List.map function_to_test input_values) = expected_result

let test_tp_cmd =
    let function_to_test = tp_cmd ~in_loop:false {
        localvars=[
            ("i", IntT);
            ("f", FloatT);
        ];
        funbind=[
            Fundecl(VoidT, "proc", [Vardecl(IntT, "a")])
        ]
    }
    and input_values = [
        Skip;
        Loop(Skip);
        Assign("i", Const(IntV(5)));
        Loop(Seq(Skip, Exit));
        Seq(Skip, Return(Const(FloatV(5.))));

        CondC(
            BinOp(BCompar(BCge), Const(IntV(4)), Const(IntV(5))),
            Skip, Skip
        );
        Loop(Exit);

        CallC("proc", [VarE("i")]);
        Return(Const(IntV(5)));
    ]
    and expected_result = [
        VoidT;
        VoidT;
        VoidT;
        VoidT; FloatT;
        VoidT;
        VoidT;
        VoidT;
        IntT;
    ] in
    (List.map function_to_test input_values) = expected_result

let test_tp_fundefn =
    let function_to_test = tp_fundefn {
        localvars=[];
        funbind=[
            Fundecl(BoolT, "fun1", [Vardecl(IntT, "x"); Vardecl(FloatT, "y")]);
            Fundecl(IntT, "fun2", [Vardecl(IntT, "x"); Vardecl(FloatT, "y")]);
        ]
    }
    and input_values = [
        Fundefn(
            Fundecl(BoolT, "fun1", [Vardecl(IntT, "a"); Vardecl(FloatT, "b")]),
            Return(BinOp(BCompar(BCeq), Const(IntV(4)), Const(IntV(5))))
        );
        Fundefn(
            Fundecl(IntT, "fun2", [Vardecl(IntT, "a"); Vardecl(FloatT, "b")]),
            Return(VarE("a"))
        );
    ]
    and expected_result = [
        BoolT;
        IntT;
    ] in
    (List.map function_to_test input_values) = expected_result

let test_tp_prog =
    let function_to_test = is_correct
    and input_values = [
        Prog(
            [
                Fundecl(BoolT, "fun1", [Vardecl(IntT, "x"); Vardecl(FloatT, "y")]);
                Fundecl(IntT, "fun2", [Vardecl(IntT, "x"); Vardecl(FloatT, "y")]);
            ],
            [
                Fundefn(
                    Fundecl(BoolT, "fun1", [Vardecl(IntT, "a"); Vardecl(FloatT, "b")]),
                    Return(BinOp(BCompar(BCeq), Const(IntV(4)), Const(IntV(5))))
                );
                Fundefn(
                    Fundecl(IntT, "fun2", [Vardecl(IntT, "a"); Vardecl(FloatT, "b")]),
                    Return(VarE("a"))
                );
                Fundefn(Fundecl(VoidT, "main", []), Skip);
            ]
        );
    ]
    and expected_result = [
        true;
    ] in
    (List.map function_to_test input_values) = expected_result

let () =
    let results = [
        ("tp_expr", test_tp_expr);
        ("tp_cmd", test_tp_cmd);
        ("tp_fundefn", test_tp_fundefn);
        ("tp_prog", test_tp_prog);
    ] in
    List.iter (fun (name, ok) -> if not ok then print_endline (name ^ " failed")) results;
    if not (List.for_all snd results) then exit 1
