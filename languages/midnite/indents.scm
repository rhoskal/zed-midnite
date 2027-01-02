; Delimited lists and groups. Keep leading commas aligned with their opener.
(_ "(" @start ")" @end) @indent
(_ "[" @start "]" @end) @indent
(_ "<<" @start ">>" @end) @indent
(type_arguments "<" @start ">" @end) @indent
(type_parameters "<" @start ">" @end) @indent
(exposing_list "exposing" @start) @indent
(exposing_list "(" @start.exposing)
(list_expression "[" @start.list)
(list_pattern "[" @start.list)

; Start at the delimiter rather than the declaration: signatures can span
; several lines. Pipeline stages align with their input, not one level in.
[
  (function_declaration "=" @start)
  (value_declaration "=" @start)
  (type_declaration "=" @start)
  (implementation_declaration "=" @start)
  (pattern_binding "=" @start)
  (fallible_binding "<-" @start)
  (named_argument "=" @start)
  (field_argument "=" @start)
  (handler_state "=" @start)
  (lambda_expression "->" @start)
  (effect_declaration "=" @start "end" @end)
  (constraint_declaration "=" @start "end" @end)
] @indent

; Indent broken operators once per chain, not once per nested `<>` or `::`.
(_ body: [(binary_expression) (logical_expression) (comparison_expression)] @indent)
(if_expression [(binary_expression) (logical_expression) (comparison_expression)] @indent)

; Only bindings are nested under `let`. Its result aligns with `in`.
(let_expression "let" @start "in" @end) @indent
(if_expression "if" @start "then" @end) @indent
(if_expression "then" @start "else" @end) @indent
(if_expression "else" @start) @indent

; `with`, `|` and `end` align with `match` / `handle`. Indent a wrapped
; subject before `with`, and the body of each individual branch after it.
(match_expression "match" @start "with" @end) @indent
(handle_expression "handle" @start "with" @end) @indent
(match_branch "->" @start) @indent
(handler_branch "->" @start) @indent
