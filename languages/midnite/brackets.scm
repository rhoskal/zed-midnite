("(" @open ")" @close)
("[" @open "]" @close)
("<<" @open ">>" @close)

(type_arguments "<" @open ">" @close)
(type_parameters "<" @open ">" @close)
(constraint_declaration "<" @open ">" @close)

((string "\"" @open "\"" @close) (#set! rainbow.exclude))
((character "'" @open "'" @close) (#set! rainbow.exclude))
((multiline_string "\"\"\"" @open "\"\"\"" @close) (#set! rainbow.exclude))

((let_expression "let" @open "in" @close) (#set! rainbow.exclude))
((match_expression "match" @open "end" @close) (#set! rainbow.exclude))
((handle_expression "handle" @open "end" @close) (#set! rainbow.exclude))
((effect_declaration "effect" @open "end" @close) (#set! rainbow.exclude))
((constraint_declaration "constraint" @open "end" @close) (#set! rainbow.exclude))
