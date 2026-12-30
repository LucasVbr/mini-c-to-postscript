(* Command line *)

open Minic

let () =
  match Sys.argv with
  | [| _; infile; outfile |] ->
    (try Interf.run_test infile outfile with
     | Interf.Compile_error message | Sys_error message ->
       prerr_endline ("error: " ^ message);
       exit 1)
  | _ ->
    prerr_endline "Run with:\n minic <input_filename> <output_filename>";
    exit 2
