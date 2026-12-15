#!/bin/sh
# Requires pandaPIparser, pandaPIgrounder and a BDD-enabled pandaPIengine.
set -eu
cd "$(dirname "$0")"
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

check() {
    domain="$1-domain.hddl"
    problem="$2.hddl"
    expected=$3
    pandaPIparser "$domain" "$problem" "$out/input.htn"
    pandaPIgrounder -t -e "$out/input.htn" "$out/input.sas"
    pandaPIengine -b "$out/input.sas" > "$out/search.log"
    if [ "$expected" = none ]; then
        grep -q 'Problem is unsolvable' "$out/search.log"
    else
        grep -q "Goal reached! Length=$expected " "$out/search.log"
        sed -n '/^==>$/,/^<==$/p' "$out/search.log" > "$out/native"
        test -s "$out/native"
        pandaPIparser -c "$out/native" "$out/plan"
        pandaPIparser -v "$domain" "$problem" "$out/plan" > "$out/result"
        grep 'Plan verification result:' "$out/result" | grep -q 'true'
    fi
    echo "PASS $problem ($expected)"
}

# A visit returns to its starting colour, with length L(d) = 2 L(d-1) + 2.
check nested nested 22
check nested wrong-exit none
# Eight colour changes followed by a test of the selected exit colour.
check choices choices 9
