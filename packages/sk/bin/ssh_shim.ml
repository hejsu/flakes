(* Strip Determinate Nix's trailing `-S */nix-*/ssh.sock` before `--` so
   ssh-ng:// reuses sk deploy's ControlMaster; pass everything else through. *)

open Sk

let is_nix_sock p =
  Filename.basename p = "ssh.sock"
  && String.starts_with ~prefix:"nix-" (Filename.basename (Filename.dirname p))

let rec strip = function
  | ("--" :: _) as rest -> rest
  | "-S" :: p :: rest when is_nix_sock p -> strip rest
  | a :: rest
    when String.starts_with ~prefix:"-S" a
         && is_nix_sock (String.sub a 2 (String.length a - 2)) ->
      strip rest
  | a :: rest -> a :: strip rest
  | [] -> []

let () =
  let self = Filename.dirname (Unix.realpath Sys.executable_name) in
  let path =
    Option.value (Env.var "PATH") ~default:"/usr/bin:/bin"
    |> String.split_on_char ':'
    |> List.filter (fun d -> try Unix.realpath (if d = "" then "." else d) <> self with Unix.Unix_error _ -> true)
    |> String.concat ":"
  in
  let real = Sh.resolve ~env:["PATH", path] "ssh" in
  (* Sk.Sh ignores SIGPIPE at module init; restore default before execv. *)
  Sys.set_signal Sys.sigpipe Sys.Signal_default;
  Unix.execv real (Array.of_list (Sys.argv.(0) :: strip (List.tl (Array.to_list Sys.argv))))
