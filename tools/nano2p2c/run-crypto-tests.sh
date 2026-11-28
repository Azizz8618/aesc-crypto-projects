#!/bin/sh
# Regression corpus for the integer-only crypto primitives.
# Each case is (example name, expected output with \n escapes); every case
# must pass run-e2e.sh in both DUBNA and dispak.
set -u

HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
RUNNER="$HERE/run-e2e.sh"
LOGDIR=$(mktemp -d /tmp/nano2p2c-crypto.XXXXXX)

passed=0
failed=0

while IFS='|' read -r name expected_esc; do
    [ -n "$name" ] || continue
    expected=$(printf '%b' "$expected_esc")
    log="$LOGDIR/$name.log"
    if sh "$RUNNER" "$HERE/examples/$name.nano" "$expected" > "$log" 2>&1 \
       && grep -q '^PASS (DUBNA)' "$log" \
       && grep -q '^PASS (dispak)' "$log"; then
        echo "PASS $name"
        passed=$((passed + 1))
    else
        echo "FAIL $name"
        tail -20 "$log" >&2
        failed=$((failed + 1))
    fi
done <<'EOF'
crypto_modadd|44\n70
crypto_rotate|10\n9
crypto_sbox|3\n1
crypto_xor|13\n0
EOF

echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]
