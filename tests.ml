open types

(* Helper assertion function *)
let test name cond =
  if cond then Printf.printf "PASS: %s\n" name
  else Printf.printf "FAIL: %s\n" name

(* #1*)
let () =
  test "only_lowercase empty" (only_lowercase [] = []);
  test "only_lowercase mixed" (only_lowercase ["apple"; "Banana"; "cherry"; "Dog"] = ["apple"; "cherry"]);
  test "only_lowercase non-alpha prefix" (only_lowercase ["1apple"; "_test"; "Cat"] = []); (* Non-lowercase start *)
  test "only_lowercase all lower" (only_lowercase ["a"; "b"; "c"] = ["a"; "b"; "c"])

(* #2*)
let () =
  test "longest_string1 empty" (longest_string1 [] = "");
  test "longest_string1 unique" (longest_string1 ["a"; "abc"; "ab"] = "abc");
  test "longest_string1 tie resolution" (longest_string1 ["cat"; "dog"; "bird"; "fish"] = "bird")

(* #3*)
let () =
  test "longest_string2 empty" (longest_string2 [] = "");
  test "longest_string2 unique" (longest_string2 ["a"; "abc"; "ab"] = "abc");
  test "longest_string2 tie resolution" (longest_string2 ["cat"; "dog"; "bird"; "fish"] = "fish")

(* #4*)
let () =
  test "longest_string3 tie resolution" (longest_string3 ["cat"; "dog"; "bird"; "fish"] = "bird");
  test "longest_string4 tie resolution" (longest_string4 ["cat"; "dog"; "bird"; "fish"] = "fish")

(* #5*)
let () =
  test "longest_lowercase empty" (longest_lowercase [] = "");
  test "longest_lowercase mixed" (longest_lowercase ["Apple"; "banana"; "Cherry"; "date"] = "banana");
  test "longest_lowercase tie" (longest_lowercase ["cat"; "dog"] = "cat")

(* #6*)
let () =
  test "caps_no_X_string basic" (caps_no_X_string "aBcXdefXg" = "ABCDEFG");
  test "caps_no_X_string all X" (caps_no_X_string "XXXX" = "");
  test "caps_no_X_string no X" (caps_no_X_string "hello" = "HELLO")

(* #7*)
let () =
  let f x = if x > 10 then Some (x * 2) else None in
  test "first_answer found" (first_answer f [1; 5; 12; 20] = 24);
  test "first_answer raises NoAnswer" (
    try ignore (first_answer f [1; 2; 3]); false
    with NoAnswer -> true
  )

(* #8*)
let () =
  let f x = if x mod 2 = 0 then Some [x; x + 1] else None in
  test "all_answers success" (all_answers f [2; 4; 6] = Some [2; 3; 4; 5; 6; 7]);
  test "all_answers empty list" (all_answers f [] = Some []);
  test "all_answers failure" (all_answers f [2; 3; 4] = None)

(* #9*)
let () =
  let p = TupleP [WildcardP; VariableP "foo"; TupleP [WildcardP; VariableP "bar"]] in
  test "count_wildcards" (count_wildcards p = 2);
  test "count_wild_and_variable_lengths" (count_wild_and_variable_lengths p = 8); (* 1 + 3 + 1 + 3 *)
  test "count_a_var match" (count_a_var "foo" p = 1);
  test "count_a_var no match" (count_a_var "baz" p = 0)

(* #10*)
let () =
  test "check_pat unique" (check_pat (TupleP [VariableP "x"; VariableP "y"; VariableP "z"]) = true);
  test "check_pat duplicate" (check_pat (TupleP [VariableP "x"; VariableP "y"; VariableP "x"]) = false);
  test "check_pat nested duplicate" (check_pat (TupleP [ConstructorP("C", VariableP "x"); VariableP "x"]) = false)

(* #11*)
let () =
  test "matches wildcard" (matches (Constant 5) WildcardP = Some []);
  test "matches variable" (matches (Constant 5) (VariableP "x") = Some [("x", Constant 5)]);
  test "matches tuple pass" (
    matches (Tuple [Constant 1; Unit]) (TupleP [VariableP "a"; WildcardP]) = Some [("a", Constant 1)]
  );
  test "matches tuple mismatch length" (
    matches (Tuple [Constant 1]) (TupleP [WildcardP; WildcardP]) = None
  );
  test "matches constructor mismatch name" (
    matches (Constructor ("A", Constant 1)) (ConstructorP ("B", WildcardP)) = None
  )

(* #12*)
let () =
  let v = Constant 10 in
  let pats = [ConstructorP ("A", WildcardP); VariableP "x"; WildcardP] in
  test "first_match success" (first_match v pats = Some [("x", Constant 10)]);
  test "first_match no match" (first_match v [ConstructorP ("A", WildcardP)] = None)