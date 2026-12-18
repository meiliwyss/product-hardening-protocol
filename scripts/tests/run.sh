#!/bin/sh
# Tests scan-secrets.sh, committing each fixture into a throwaway git repo.
#   leaky.txt (built from leaky.txt.in) must be BLOCKED (exit 1) with the AWS key and the password reported.
#   clean.txt must pass (exit 0).
# The fake secrets are assembled here at run time from pieces, so no file in this repo holds one and the
# repo passes its own scan. AKIA + IOSFODNN7EXAMPLE is AWS's published documentation example key.
# Run from anywhere: sh scripts/tests/run.sh

set -u
here=$(cd "$(dirname "$0")" && pwd)
scan="$here/../scan-secrets.sh"
aws_tail=IOSFODNN7EXAMPLE
fake_pw=hunter2hunter2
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
		target=${fixture%.in}
		sed -e "s/@@AWS_TAIL@@/$aws_tail/" -e "s/@@PASSWORD@@/$fake_pw/" "$here/fixtures/$fixture" > "$target"
		git add "$target"
		git commit -qm "add $target"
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

run_case "catches fake secrets" leaky.txt.in 1 "secret-aws-key" "secret-password"
run_case "passes clean file"    clean.txt    0 "scan-secrets: OK"

[ $fail = 0 ] && echo "ALL TESTS PASSED" || echo "TESTS FAILED"
exit $fail
