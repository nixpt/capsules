#!/usr/bin/env bash
# Zero-capability check, unit tests, and the CLI's default and as-published runs.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
CRUSH_RUN="${CRUSH_RUN:-crush-run}"

for f in analytical_engine note_g main; do
    CAPS="$("$CRUSH_RUN" caps "$ROOT/src/$f.crush")"
    if echo "$CAPS" | grep -qE "needs these grants to run:"; then
        echo "FAIL: $f.crush must need no grants"
        echo "$CAPS"
        exit 1
    fi
    echo "OK: $f.crush needs no grants"
done

"$CRUSH_RUN" run -L "$ROOT/src" --max-steps unlimited "$ROOT/tests/test_analytical_engine.crush" < /dev/null

out="$("$CRUSH_RUN" run -L "$ROOT/src" "$ROOT/src/main.crush" < /dev/null)"
echo "$out" | grep -q "all values agree with the known Bernoulli numbers" || { echo "FAIL: CLI default run"; echo "$out"; exit 1; }
echo "$out" | grep -qE "^  B8 = -1/30 +engine" || { echo "FAIL: CLI B8"; exit 1; }
echo "OK: CLI default run (B1..B8 agree)"

set +e
pub_out=$("$CRUSH_RUN" run -L "$ROOT/src" "$ROOT/src/main.crush" -- --as-published < /dev/null)
st=$?
set -e
[ "$st" = 1 ] || { echo "FAIL: --as-published should exit 1, got $st"; exit 1; }
echo "OK: CLI --as-published exits 1 (the 1843 operation 4 gives wrong numbers)"
echo "$pub_out" | grep -qE "^  B8 = -25621/630 +engine" || { echo "FAIL: --as-published B8 value runs into the source column"; echo "$pub_out" | grep B8; exit 1; }
echo "OK: CLI --as-published keeps a gap after a long value"
