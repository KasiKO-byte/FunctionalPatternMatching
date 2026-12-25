#mod_use "types.ml";;



open types

(* #1 *) 
let only_lowercase =
  List.filter (fun s -> String.length s > 0 && Char.lowercase_ascii s.[0] = s.[0])

(* #2 *)
let longest_string1 =
  (*Use List.fold_left, String.length, and no recursion (other than the fact that the
implementation of List.fold_left is recursive)*)
  List.fold_left(fun acc x-> if String.length x > String.length acc then x else acc) ""

(* #3 *)
let longest_string2 =
  (*use List.fold_left and String.length*)
  List.fold_left (fun acc x -> if String.length x >= String.length acc then x else acc) ""

(* #4 *)
let longest_string_helper f =
  List.fold_left (fun acc x-> if f (String.length x) (String.length acc) then x else acc) ""
let longest_string3 = longest_string_helper(>)

let longest_string4 = longest_string_helper(>=)
  
(* #5 *)
let longest_lowercase = longest_string1 % only_lowercase
  (*Use the % operator from the starter code for composing functions. Resolve ties like
in problem 2.*)  

(* #6 *)
let caps_no_X_string = 
  (*use the % operator and 3 library functions in the String module. Browse the module
documentation to find the most useful functions*)
  String.concat "" % String.split_on_char 'X' % String.uppercase_ascii
(* #7 *)
let rec first_answer f xs=
  match xs with
  |[] -> raise NoAnswer
  |x :: xs' ->
    match f x with
    |Some v -> v
    |None -> first_answer f xs'

(* #8 *)
let all_answers f xs = 
  let rec helper acc = function
    | [] -> Some acc
    | x :: xs' ->
        match f x with
        | None -> None
        | Some lst -> helper (acc @ lst) xs'
  in
  helper [] xs

(* #9 *)
let count_wildcards = g (fun () -> 1) (fun _ -> 0)

let count_wild_and_variable_lengths = g (fun () -> 1) String.length

let count_a_var s = g (fun () -> 0) (fun x -> if x = s then 1 else 0)

(* #10 *)
let check_pat pat = 
  let rec get_vars = function
    | WildcardP | UnitP | ConstantP _ -> []
    | VariableP x -> [x]
    | TupleP ps -> List.fold_left (fun acc p' -> acc @ get_vars p') [] ps
    | ConstructorP (_, p') -> get_vars p'
  in
  let rec has_duplicates = function
    | [] -> false
    | x :: xs -> List.mem x xs || has_duplicates xs
  in
  not (has_duplicates (get_vars pat))

(* #11 *)
let rec matches v pat = 
  match (pat, v) with
  | WildcardP, _ -> Some []
  | VariableP s, _ -> Some [(s, v)]
  | UnitP, Unit -> Some []
  | ConstantP i, Constant j when i = j -> Some []
  | ConstructorP (s1, p'), Constructor (s2, v') when s1 = s2 -> matches v' p'
  | TupleP ps, Tuple vs when List.length ps = List.length vs ->
      all_answers (fun (p', v') -> matches v' p') (List.combine ps vs)
  | _ -> None

(*12*)
let first_match v pats = 
  try Some (first_answer (matches v) pats) with
  | NoAnswer -> None

