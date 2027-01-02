#!/usr/bin/env bash
set -euo pipefail

language=languages/midnite
fixture=test/Editor.nite

check_config() {
  yq -oy -e "$2" "$1" > /dev/null || { echo "Check failed: $1" >&2; exit 1; }
}

check_config extension.toml '
  (.languages[0] == "languages/midnite") and (.languages[1] == "languages/midnite-doc") and
  (.language_servers.midnite.languages | length == 1) and
  (.language_servers.midnite.languages[0] == "Midnite") and
  (.language_servers.midnite.language_ids.Midnite == "midnite") and
  (.grammars.midnite.repository | test("^https://github[.]com/")) and
  (.grammars.midnite.rev | test("^[0-9a-f]{40}$")) and
  (.grammars.midnite_doc.path == "doc") and
  (.grammars.midnite_doc.repository == .grammars.midnite.repository) and
  (.grammars.midnite_doc.rev == .grammars.midnite.rev)
'

check_config languages/midnite-doc/config.toml '
  (.name == "Midnite Doc") and (.grammar == "midnite_doc") and
  (.hidden == true) and ((.path_suffixes // []) | length == 0)
'

# shellcheck disable=SC2016 # $cfg is a yq variable.
check_config "$language/config.toml" '. as $cfg | (
  (.name == "Midnite") and (.grammar == "midnite") and (.path_suffixes[0] == "nite") and
  (.tab_size == 4) and (.hard_tabs == false) and (.line_comments[0] == "# ") and
  (.auto_indent_on_paste == false) and
  (.brackets | all_c(.start != "<")) and
  (.brackets | any_c(.start == "<<" and .end == ">>" and .close and .newline and
    (.not_in | contains(["string", "comment"])))) and
  ("fun test() = # comment" | test($cfg.increase_indent_pattern)) and
  ("    | << # header" | test($cfg.increase_indent_pattern)) and
  ("    >> ->" | test($cfg.decrease_indent_pattern)) and
  ("    else" | test($cfg.decrease_indent_pattern))
)'

check_config settings.example.json '.languages.Midnite | (
  (.tab_size == 4) and (.hard_tabs == false) and (.preferred_line_length == 88) and
  (.remove_trailing_whitespace_on_save == false) and (.format_on_save == "on") and
  (.formatter == "language_server")
)'

# Build once. Loading this library explicitly prevents another registered
# .nite parser from taking precedence over the extension's pin.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
parser="$tmp/midnite.so"
tree-sitter build -o "$parser" "$MIDNITE_GRAMMAR"
tree-sitter parse -l "$parser" --quiet "$fixture"

# --test checks only the first overlapping capture. Keep the capture name and
# text from --captures so we can check nested @name, @item and @start too.
captures() {
  tree-sitter query --captures -l "$@" |
    awk -F'`' '/^ +pattern: / {
      sub(/^.* - /, "", $1); sub(/,.*/, "", $1); print $1, $2
    }'
}
for query in "$language"/*.scm; do
  captures "$parser" "$query" "$fixture" > "$tmp/${query##*/}"
done

# Require at least one matching capture, or an exact count when supplied.
expect() {
  local count
  count=$(grep -Fxc "$2" "$tmp/$1.scm" || true)
  if [[ $# == 3 ]]; then
    [[ $count == "$3" ]] && return
  elif (( count > 0 )); then
    return
  fi
  echo "$1.scm: expected ${3:-at least one} @$2, got $count" >&2
  exit 1
}

# Before the first type declaration, both exposing lists should have only
# @variable on value names. A second @function can leak through in some themes.
diff -u <(printf 'variable %s\n' example midpoint 'round_trip?' 'unit_vector?' 'close?' hypot) \
  <(awk '/^keyword type$/ { exit } /^(variable|function) /' "$tmp/highlights.scm")

expect highlights 'function midpoint'
expect highlights 'function unit_vector?'
expect highlights 'function close?'
expect highlights 'function hypot'
expect highlights 'type.builtin Dec'
expect highlights 'type.builtin Float'
expect highlights 'operator /'
expect highlights 'number 2.0'
expect highlights 'number 1f64'
expect highlights 'number 1.0e-6f64'
expect highlights 'function inside?'
expect highlights 'property value'
expect highlights 'boolean True'
expect highlights 'boolean False'
expect highlights 'comment.doc ## Editor smoke test.'

# The construction and pattern in round_trip? use the same formats. The
# first flag in `flag : flag` and both occurrences of size are variables.
expect highlights 'type.builtin Bytes'
expect highlights 'module Bytes'
expect highlights 'function length'
for format in i24_le flag bits u16_be bytes; do
  expect highlights "type.builtin $format" 2
done
expect highlights 'variable flag' 2
expect highlights 'variable size' 2
expect highlights 'number 7' 2
expect highlights 'punctuation.bracket <<' 2
expect highlights 'punctuation.bracket >>' 2

expect textobjects 'function.inside n > 0 and n < 3'
expect outline 'annotation ## Editor smoke test.'
expect outline 'item implement Show for Int = render'
# Include local functions but not let-bound values.
diff -u <(printf '%s\n' Editor Box Box Show show Show Int render Clock now \
  'live?' 'inside?' 'live_at_two?' parse describe midpoint 'unit_vector?' \
  'round_trip?' letter message example) \
  <(awk '$1 == "name" { print $2 }' "$tmp/outline.scm")

# Don't match ## inside a string as a comment, or comparisons as type brackets.
[[ $(grep -c '^comment\.inclusive ' "$tmp/overrides.scm") == 2 ]]
expect brackets 'open <' 4
expect brackets 'close >' 4
expect brackets 'open <<' 2
expect brackets 'close >>' 2
expect indents 'start <<' 2
expect indents 'end >>' 2
for token in let handle match '"""' '[' '('; do expect brackets "open $token"; done
expect indents 'indent instant = now()'
for token in '=' '<-' '->' 'let' 'then' 'else'; do expect indents "start $token"; done
for token in 'in' 'else' 'with' 'end'; do expect indents "end $token"; done
if grep -Fxq 'start |>' "$tmp/indents.scm"; then
  echo 'Pipeline stages should align with their input' >&2
  exit 1
fi

# A Dec.round signature, two calls and two examples from Bytes.EncodeError.
snippet="$tmp/midnite_doc.so"
tree-sitter build -o "$snippet" "$MIDNITE_GRAMMAR/doc"
tree-sitter parse -l "$snippet" --quiet test/*.nitedoc
captures "$snippet" languages/midnite-doc/highlights.scm test/*.nitedoc > "$tmp/doc.scm"
expect doc 'function round' 3
for name in places mode; do
  expect doc "variable.parameter $name" 1
  expect doc "property $name" 2
done
expect doc 'operator ==' 4
expect doc 'type.builtin u8' 4
expect doc 'type.builtin i24_le' 1

# Numeric literal and binary field hovers show the type, not a constructor.
for name in Int Dec Float Bool Bytes String; do
  printf '%s\n' "$name" > "$tmp/type.nitedoc"
  diff -u <(printf 'type %s\ntype.builtin %s\n' "$name" "$name") \
    <(captures "$snippet" languages/midnite-doc/highlights.scm "$tmp/type.nitedoc")
done

echo 'Midnite: config, formatter settings and language queries passed'
