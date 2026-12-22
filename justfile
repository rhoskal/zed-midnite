help:
    @just --list

# Test the assembled config and queries, including uncommitted grammar edits
test:
    python3 -B scripts/test.py

# Prepare dev/ for Zed's Install Dev Extension action
local: test
    python3 scripts/prepare.py

# Check the fixture and exercise the same stdin/stdout path as Zed
formatter:
    midnite check test/Editor.nite
    midnite fmt --stdin < test/Editor.nite | diff -u test/Editor.nite -
    printf 'text="""\n  keep  \n  """\n' | midnite fmt --stdin | grep -q 'keep  $'

check: test formatter
