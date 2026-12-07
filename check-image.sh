#!/bin/sh
# Compile every Therion sample project and fail if any of them fails.
#
# Usage: check-image.sh [samples-dir]    (default: /samples)
#
# Runs each thconfig / thconfig.<n> under the samples directory (the
# thconfig*.layout files are only included by those) in a temporary copy, so
# the source tree is left untouched. POSIX sh, so it runs on Ubuntu and Alpine.
set -u

SAMPLES=${1:-/samples}
[ -d "$SAMPLES" ] || { echo "samples directory not found: $SAMPLES" >&2; exit 2; }

therion --version || exit 1
therion --print-encoding | grep -q UTF-8 || { echo "therion lacks UTF-8 encoding support" >&2; exit 1; }

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -R "$SAMPLES/." "$work/"

pass=0
fail=0
failed=""
for cfg in $(cd "$work" && find . -type f \( -name thconfig -o -name 'thconfig.[0-9]*' \) | sort); do
    case "$cfg" in *.layout) continue ;; esac
    dir=$(dirname "$cfg")
    name=$(basename "$cfg")
    log="$work/$dir/$name.check.log"
    if (cd "$work/$dir" && therion --reproducible-output "$name") > "$log" 2>&1; then
        pass=$((pass + 1))
        echo "PASS ${cfg#./}"
    else
        fail=$((fail + 1))
        failed="$failed ${cfg#./}"
        echo "FAIL ${cfg#./}"
        tail -n 25 "$log" | sed 's/^/    /'
    fi
done

echo
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ] || { echo "Failed:$failed"; exit 1; }
[ "$pass" -gt 0 ] || { echo "no sample projects found in $SAMPLES" >&2; exit 1; }
