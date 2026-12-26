#!/usr/bin/env bash
# Grants check, unit tests, the CLI's table and the animation's last frame.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
CRUSH_RUN="${CRUSH_RUN:-crush-run}"

for f in eniac trajectory main; do
    CAPS="$("$CRUSH_RUN" caps "$ROOT/src/$f.crush")"
    if echo "$CAPS" | grep -qE "needs these grants to run:"; then
        echo "FAIL: $f.crush must need no grants"
        echo "$CAPS"
        exit 1
    fi
    echo "OK: $f.crush needs no grants"
done
CAPS="$("$CRUSH_RUN" caps "$ROOT/src/animate.crush")"
GRANTS="$(echo "$CAPS" | sed -n '/needs these grants to run:/,$p' | grep -E '^ +--' || true)"
[ "$(echo "$GRANTS" | sed 's/^ *//')" = "--time: time.sleep" ] || { echo "FAIL: animate.crush must need only --time: time.sleep"; echo "$CAPS"; exit 1; }
echo "OK: animate.crush needs only --time (time.sleep)"

"$CRUSH_RUN" run -L "$ROOT/src" --max-steps unlimited "$ROOT/tests/test_eniac.crush" < /dev/null

out="$("$CRUSH_RUN" run --max-steps unlimited -L "$ROOT/src" "$ROOT/src/main.crush" < /dev/null)"
echo "$out" | grep -q "checked 46 rows against ordinary arithmetic: all agree" || { echo "FAIL: CLI table"; echo "$out"; exit 1; }
echo "$out" | grep -qE "^ +44\.1 +31183\.551 +-56\.889$" || { echo "FAIL: CLI landing row"; exit 1; }
echo "OK: CLI trajectory table (46 rows agree)"

anim="$("$CRUSH_RUN" run --time --max-steps unlimited -L "$ROOT/src" "$ROOT/src/animate.crush" -- --every 1000 --delay 0 < /dev/null)"
echo "$anim" | grep -q "addition time 1853" || { echo "FAIL: animation last frame"; exit 1; }
echo "OK: animation reaches the last addition time"
