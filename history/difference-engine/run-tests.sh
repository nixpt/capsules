#!/usr/bin/env bash
# Zero-capability check, unit tests, and the CLI's default run.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
CRUSH_RUN="${CRUSH_RUN:-crush-run}"

for f in difference_engine main; do
    CAPS="$("$CRUSH_RUN" caps "$ROOT/src/$f.crush")"
    if echo "$CAPS" | grep -qE "needs these grants to run:"; then
        echo "FAIL: $f.crush must need no grants"
        echo "$CAPS"
        exit 1
    fi
    echo "OK: $f.crush needs no grants"
done

"$CRUSH_RUN" run -L "$ROOT/src" --max-steps unlimited "$ROOT/tests/test_difference_engine.crush" < /dev/null

out="$("$CRUSH_RUN" run -L "$ROOT/src" "$ROOT/src/main.crush" < /dev/null)"
echo "$out" | grep -q "checked 40 rows against direct evaluation: all agree" || { echo "FAIL: CLI default run"; echo "$out"; exit 1; }
echo "$out" | grep -qE "^ +39 +1601 +80 +2$" || { echo "FAIL: CLI row x=39"; exit 1; }
echo "OK: CLI default run (40 rows of x^2 + x + 41)"

set +e
"$CRUSH_RUN" run -L "$ROOT/src" "$ROOT/src/main.crush" -- --poly 0,0,0,1 --digits 3 --rows 12 > /dev/null < /dev/null
st=$?
set -e
[ "$st" = 1 ] || { echo "FAIL: overflow should exit 1, got $st"; exit 1; }
echo "OK: CLI overflow exits 1"
