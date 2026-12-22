(doc_comment) @annotation

(module_declaration "module" @context name: (module_name) @name) @item

; Include local helpers, but don't flood the outline with let-bound values.
(source_file (value_declaration name: (identifier) @name) @item)
(function_declaration
  "fun" @context name: (_) @name parameters: (parameters) @context.extra) @item
(foreign_function_declaration
  "foreign" @context "fun" @context name: (_) @name parameters: (parameters) @context.extra) @item

(type_declaration "type" @context name: (type_identifier) @name) @item
(constructor_declaration name: (constructor_identifier) @name) @item

(effect_declaration "effect" @context name: (effect_identifier) @name) @item
(foreign_effect_declaration
  "foreign" @context "effect" @context name: (effect_identifier) @name) @item
(constraint_declaration "constraint" @context name: (constraint_identifier) @name) @item
(function_signature
  "fun" @context name: (_) @name parameters: (parameters) @context.extra) @item
(implementation_declaration
  "implement" @context constraint: (constraint_name) @name
  "for" @context target: (_) @name) @item
