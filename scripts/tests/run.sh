#!/bin/sh
# Tests scan-secrets.sh against the two fixtures, each committed into a throwaway git repo.
#   leaky.txt must be BLOCKED (exit 1) with the AWS key and the password reported.
#   clean.txt must pass (exit 0).
# Run from anywhere: sh scripts/tests/run.sh

set -u
here=$(cd "$(dirname "$0")" && pwd)
scan="$here/../scan-secrets.sh"
fail=0

run_case() { # <name> <fixture> <expected exit> [expected output pattern...]
	name=$1 fixture=$2 want=$3
	shift 3
	repo=$(mktemp -d "${TMPDIR:-/tmp}/scan-test.XXXXXX")
	(
		cd "$repo" || exit 2
		git init -q
		git config user.name test
		git config user.email test
		cp "$here/fixtures/$fixture" .
		git add "$fixture"
		git commit -qm "add $fixture"
		sh "$scan" - HEAD > out.txt 2>&1
		echo $? > code.txt
	)
	got=$(cat "$repo/code.txt")
	echo "--- $name: $fixture (want exit $want, got $got)"
	cat "$repo/out.txt"
	ok=1
	[ "$got" = "$want" ] || ok=0
	for pat in "$@"; do
		grep -q -- "$pat" "$repo/out.txt" || { echo "    missing in output: $pat"; ok=0; }
	done
	rm -rf "$repo"
	if [ $ok = 1 ]; then echo "PASS $name"; else echo "FAIL $name"; fail=1; fi
}

run_case "catches fake secrets" leaky.txt 1 "secret-aws-key" "secret-password"
run_case "passes clean file"   clean.txt 0 "scan-secrets: OK"

[ $fail = 0 ] && echo "ALL TESTS PASSED" || echo "TESTS FAILED"
exit $fail
