(function_declaration body: (_) @function.inside) @function.around
[(function_signature) (foreign_function_declaration)] @function.around

[
  (type_declaration)
  (constraint_declaration)
  (implementation_declaration)
  (effect_declaration)
  (foreign_effect_declaration)
] @class.around

(comment)+ @comment.around
(doc_comment)+ @comment.around
