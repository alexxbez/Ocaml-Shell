open Unix

let rec concatenate l =
  match l with
  | [] -> ""
  | [ str ] -> str
  | str :: t -> str ^ " " ^ concatenate t

let get_path () = String.split_on_char ':' (Sys.getenv "PATH")

let get_commands_in_path () =
  let path = get_path () in
  let is_executable (full_file, _) =
    try
      let stats = stat full_file in
      stats.st_perm land 0o100 <> 0
    with Unix_error _ -> false
  in
  let rec iter paths_to_do =
    match paths_to_do with
    | [] -> []
    | p :: rest ->
        let files = Array.to_list (Sys.readdir p) in
        let full_files = List.map (fun x -> (p ^ "/" ^ x, x)) files in
        let filtered_files = List.filter is_executable full_files in
        filtered_files @ iter rest
  in
  iter path

let rec command_type args =
  let shell_builtin = "is a shell builtin" in
  match args with
  | [] -> ()
  | "exit" :: rest ->
      let () = Printf.printf "exit %s\n" shell_builtin in
      command_type rest
  | "echo" :: rest ->
      let () = Printf.printf "echo %s\n" shell_builtin in
      command_type rest
  | "type" :: rest ->
      let () = Printf.printf "type %s\n" shell_builtin in
      command_type rest
  | cmd :: rest ->
      let () =
        let path =
          List.filter (fun (_, file) -> file = cmd) (get_commands_in_path ())
        in
        if path <> [] then Printf.printf "%s is %s\n" cmd (fst (List.hd path))
        else Printf.printf "%s not found\n" cmd
      in
      command_type rest

let parse_args input =
  let read_input_again () =
    let () = print_string ". " in
    read_line () ^ "\n"
  in

  let input = ref (concatenate input ^ "\n") in
  let len = ref (String.length !input) in
  let buffer = ref "" in
  let in_quote = ref false in
  let args = ref [] in
  let i = ref 0 in

  while !i < !len do
    let current_character = !input.[!i] in
    if !in_quote then (
      match current_character with
      | '\'' ->
          args := !buffer :: !args;
          buffer := "";
          in_quote := false;
          i := !i + 1
      | '\n' ->
          i := 0;
          input := read_input_again ();
          len := String.length !input;
          args := (!buffer ^ "\n") :: !args;
          buffer := ""
      | '\\' ->
          if !i + 1 <> !len then (
            buffer := !buffer ^ String.make 1 !input.[!i + 1];
            i := !i + 2)
          else i := !i + 1
      | c ->
          buffer := !buffer ^ String.make 1 c;
          i := !i + 1)
    else
      match current_character with
      | '\'' ->
          args := !buffer :: !args;
          buffer := "";
          in_quote := true;
          i := !i + 1
      | ' ' ->
          args := !buffer :: !args;
          buffer := "";
          i := !i + 1
      | '\n' ->
          args := !buffer :: !args;
          buffer := "";
          i := !i + 1
      | '\\' ->
          if !i + 1 <> !len then (
            buffer := !buffer ^ String.make 1 !input.[!i + 1];
            i := !i + 2)
          else i := !i + 1
      | c ->
          buffer := !buffer ^ String.make 1 c;
          i := !i + 1
  done;

  List.rev !args

let change_directory args =
  try Sys.chdir args with _ -> Printf.printf "cd: no match found\n"

let print_working_directory _ = Printf.printf "%s\n" (Sys.getcwd ())

let try_execute_command cmd args =
  let path =
    List.filter (fun (_, file) -> file = cmd) (get_commands_in_path ())
  in
  if path = [] then Printf.printf "shell: command not found: %s\n" cmd
  else
    let full_cmd = fst (List.hd path) in
    let pid =
      create_process full_cmd
        (Array.of_list (full_cmd :: args))
        stdin stdout stderr
    in
    let _, status = waitpid [] pid in
    match status with _ -> ()

let execute_command input =
  match input with
  | "exit" :: _ -> exit 0
  | "echo" :: rest -> Printf.printf "%s\n" (concatenate (parse_args rest))
  | "type" :: rest -> command_type rest
  | "cd" :: rest -> change_directory (concatenate (parse_args rest))
  | "pwd" :: rest -> print_working_directory (concatenate (parse_args rest))
  | cmd :: rest -> try_execute_command cmd (parse_args rest)
  | _ -> ()

let rec loop () =
  print_string "$ ";
  let input = read_line () in
  let () = execute_command (String.split_on_char ' ' input) in
  loop ()

let () = loop ()
