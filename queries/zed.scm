; Zed-specific refinements, appended after the grammar's highlights.scm.
; Prefer @module when available; e.g. One uses @type instead.
(module_identifier) @type @module
(doc_comment) @comment.doc
(wildcard) @variable.special
((constructor_identifier) @boolean
  (#any-of? @boolean "True" "False"))
