#!/bin/sh
# scan-secrets.sh <base> <head>
# scan-secrets.sh --staged
#
# A pre-push (or pre-commit) scan for secrets and personal data. It scans every non-merge commit in
# <base>..<head> for
#   - secrets: private keys, AWS / GitHub / Slack / Stripe / Anthropic / OpenAI tokens, literal password
#     assignments, and newly tracked .env files, database dumps, HAR files and cookie files
#   - e-mail addresses whose domain is not example.com (or a subdomain of it)
#   - diallable phone numbers, international (+ or 00 prefix) and national (leading 0)
# in the ADDED lines of each commit and in the NAMES of the files it adds. Removed lines are never scanned.
#
# It also reads the AUTHOR and COMMITTER e-mail address of every commit in the range, merge commits included,
# because those are published with a push too. An address is reported as "identity-email" unless it is a
# GitHub noreply address (anything @users.noreply.github.com), has the local part noreply or no-reply (the
# committer GitHub and coding agents use), or is on example.com. A value without an @ is not an address and
# passes. With --staged the check reads the identity the next commit would get. Fix a hit by setting a noreply
# address (git config user.email ...) and re-authoring: git commit --amend --reset-author --no-edit.
#
# Allowlist: an optional .scan-allowlist at the repo root, read from the committed tree of <head> (so an
# uncommitted edit changes nothing), holds one entry per line: <path><TAB><exact string>. Blank lines and lines
# starting with # are ignored; a line without a TAB, or with an empty path or string, is a configuration error
# (exit 2). An entry exempts that exact string, byte for byte (a fixed string, never a pattern), only in added
# lines of that exact file path, and only from the PHONE checks. Before the phone checks run, each allowed
# occurrence is overwritten with underscores of the same length and the rest of the line is scanned as usual.
# An occurrence only counts when it stands alone: a letter or digit directly before or after it, or a separator
# (space . / ( ) or hyphen) followed by a digit right after it, means it may be part of a longer number, and it
# is then NOT exempt. E-mail and secret checks never see the allowlist. .scan-allowlist's own added lines are
# scanned too, so each entry's string is allowed again in .scan-allowlist itself by a second line naming that file.
#
# <base> empty or "-" means every commit reachable from <head>.
# --staged scans the index before a commit exists: it writes the index as a tree, makes an unreferenced commit
# object on top of HEAD and scans HEAD..<that commit>. No ref, index or working-tree change.
#
# Exit 0: clean. Exit 1: at least one hit, printed as "file:line: category: match". Exit 2: cannot run.
# There is no environment bypass; the escape hatch is `git push --no-verify`.
# Dependencies: git, grep, sed, awk (BSD or GNU). POSIX sh.
#
# Limits: it does not catch personal names (in files or as the commit author's name), secrets split over
# lines, secrets in commit messages, or token formats it has no pattern for. Human review remains.

set -u
LC_ALL=C
export LC_ALL

base=${1:-}
head=${2:-}
if [ "$base" = "--staged" ] && [ -z "$head" ]; then
	tree=$(git write-tree) || exit 2
	if git rev-parse --verify -q HEAD >/dev/null; then
		base=$(git rev-parse HEAD) || exit 2
		head=$(git commit-tree "$tree" -p "$base" -m 'scan-secrets --staged') || exit 2
	else
		base=
		head=$(git commit-tree "$tree" -m 'scan-secrets --staged') || exit 2
	fi
fi
if [ -z "$head" ]; then
	echo "usage: scan-secrets.sh <base> <head> | --staged" >&2
	exit 2
fi
[ "$base" = "-" ] && base=

git rev-parse --show-toplevel >/dev/null || exit 2

TMP=$(mktemp -d "${TMPDIR:-/tmp}/scan-secrets.XXXXXX") || exit 2
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
HITS="$TMP/hits"
: > "$HITS"

# ---- allowlist (see the header). Malformed entries stop the run: a silently ignored line would hide a typo.
ALLOW="$TMP/allow.tsv"
: > "$ALLOW"
if git cat-file -e "$head:.scan-allowlist" 2>/dev/null; then
	git show "$head:.scan-allowlist" > "$TMP/allow.raw" || exit 2
	awk -v out="$ALLOW" '
		/^#/ { next }
		/^[ \t\r]*$/ { next }
		{
			t = index($0, "\t")
			s = substr($0, t + 1)
			if (t < 2 || s == "" || s ~ /^[ \t]+$/ || $0 ~ /\r/) { print "scan-secrets: .scan-allowlist line " NR " is not <path><TAB><exact string>" > "/dev/stderr"; bad = 1; next }
			print $0 > out
		}
		END { exit bad ? 2 : 0 }
	' "$TMP/allow.raw" || exit 2
fi

# ---- awk programs -------------------------------------------------------------------

# Splits a unified=0 diff into CONTENT (added lines only) and META (file:line, same line count).
cat > "$TMP/collect.awk" <<'AWK_COLLECT'
BEGIN { inhdr = 0; file = ""; ln = 0 }
/^diff --git / { inhdr = 1; file = ""; next }
inhdr && /^\+\+\+ / {
	f = substr($0, 5)
	sub(/\t.*$/, "", f)
	if (f == "/dev/null") { file = "" } else { sub(/^b\//, "", f); file = f }
	next
}
/^@@ / {
	inhdr = 0
	if (match($0, /\+[0-9]+/)) { ln = substr($0, RSTART + 1, RLENGTH - 1) + 0 }
	next
}
inhdr { next }
/^\+/ {
	print substr($0, 2) > content
	print file ":" ln > meta
	ln++
	next
}
AWK_COLLECT

# Reads "n:match" lines from grep -no, maps n to file:line through META and filters by category.
cat > "$TMP/post.awk" <<'AWK_POST'
function mask(s) { if (length(s) <= 8) return s; return substr(s, 1, 8) "..." "(" length(s) " chars)" }
function digits(s,   d) { d = s; gsub(/[^0-9]/, "", d); return length(d) }
NR == FNR { meta[FNR] = $0; next }
{
	i = index($0, ":")
	n = substr($0, 1, i - 1)
	m = substr($0, i + 1)
	out = m
	if (cat == "email") {
		d = tolower(substr(m, index(m, "@") + 1))
		if (d ~ /(^|\.)example\.com$/) next
		if (d ~ /\.(png|jpe?g|gif|svg|webp|avif|ico|css|js|php|json)$/) next
	} else if (cat == "phone-intl") {
		if (substr(m, 1, 1) !~ /[+0]/) m = substr(m, 2)
		sub(/[^0-9]$/, "", m)
		# A country code followed by a 000 group is a placeholder, not a diallable number.
		if (m ~ /^(\+|00)[0-9]+[ .\/()-]+([(]0[)][ .\/()-]*)?000([^0-9]|$)/) next
		if (m ~ /[ ]-[0-9]/) next
		if (digits(m) < 8) next
		out = m
	} else if (cat == "phone-national") {
		if (substr(m, 1, 1) !~ /[0(]/) m = substr(m, 2)
		sub(/[^0-9]$/, "", m)
		if (digits(m) < 9) next
		out = m
	} else if (cat == "secret-password") {
		low = tolower(m)
		if (!match(low, /(password|passwd|smtp_pass)[a-z_]*/)) next
		key = substr(m, 1, RSTART + RLENGTH - 1)
		rest = substr(m, RSTART + RLENGTH)
		if (key ~ /^[$]/ && rest !~ /^[ \t]*=[ \t]*['"]/) next
		sub(/^['"]?[ \t]*(=>|=|:|,[ \t]*['"])[ \t]*['"]?/, "", rest)
		val = rest
		sub(/[^A-Za-z0-9]+$/, "", val)
		if (val !~ /^[A-Za-z0-9]/ || length(val) < 4) next
		lv = tolower(val)
		if (lv ~ /^(root|password|passwd|secret|changeme|example|test|dummy|null|true|false|none|string|required|empty)$/) next
		if (lv ~ /^(your|xxx|x+$)/) next
		out = key " = " substr(val, 1, 1) "***"
	} else if (cat == "secret-token") {
		sub(/^[^A-Za-z0-9]/, "", m)
		out = mask(m)
	}
	print meta[n] ": " label ": " out
}
AWK_POST

# Copies CONTENT with every allowlisted occurrence for its file overwritten by underscores of equal length
# (columns and line count stay). Fixed-string matching with index(), no regex, no gawk-only functions.
cat > "$TMP/mask.awk" <<'AWK_MASK'
function isalnum(c) { return c != "" && c ~ /[0-9A-Za-z]/ }
function issep(c) { return c != "" && c ~ /[ .\/()-]/ }
function isdigit(c) { return c != "" && c ~ /[0-9]/ }
BEGIN {
	while ((getline al < allow) > 0) {
		t = index(al, "\t")
		f = substr(al, 1, t - 1)
		n[f]++
		ent[f, n[f]] = substr(al, t + 1)
	}
}
NR == FNR { meta[FNR] = $0; next }
{
	line = $0
	m = meta[FNR]
	i = length(m)
	while (i > 0 && substr(m, i, 1) != ":") i--
	f = substr(m, 1, i - 1)
	if (!(f in n)) { print line; next }
	L = length(line)
	for (k = 1; k <= L; k++) mk[k] = 0
	for (e = 1; e <= n[f]; e++) {
		s = ent[f, e]
		sl = length(s)
		pos = 1
		while (pos <= L && (p = index(substr(line, pos), s)) > 0) {
			st = pos + p - 1
			pos = st + 1
			b = (st > 1) ? substr(line, st - 1, 1) : ""
			bb = (st > 2) ? substr(line, st - 2, 1) : ""
			a = substr(line, st + sl, 1)
			a2 = substr(line, st + sl + 1, 1)
			if (isalnum(b) || isalnum(a)) continue
			if (issep(a) && isdigit(a2)) continue
			if (substr(s, 1, 1) ~ /[0-9(]/) {
				if (b == "+") continue
				if (issep(b) && isdigit(bb)) continue
			}
			for (k = st; k < st + sl; k++) mk[k] = 1
		}
	}
	out = ""
	for (k = 1; k <= L; k++) out = out (mk[k] ? "_" : substr(line, k, 1))
	print out
}
AWK_MASK

# ---- grep patterns -------------------------------------------------------------------

B='(^|[^0-9A-Za-z])'
RE_PRIVKEY='-----BEGIN ([A-Z0-9]+ )*PRIVATE KEY( BLOCK)?-----'
RE_AWS="${B}(AKIA|ASIA)[0-9A-Z]{16}"
RE_GITHUB="${B}(gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{22,})"
RE_SLACK="${B}xox[abprs]-[A-Za-z0-9-]{10,}"
RE_STRIPE="${B}([sr]k_(live|test)_[A-Za-z0-9]{16,}|whsec_[A-Za-z0-9]{16,})"
RE_ANTHROPIC="${B}sk-ant-[A-Za-z0-9_-]{20,}"
RE_OPENAI="${B}sk-(proj-|svcacct-)?[A-Za-z0-9_-]{32,}"
RE_PASSWORD="[$]?[A-Za-z_]*(password|passwd|smtp_pass)[A-Za-z_]*['\"]?[[:space:]]*(=>|=|:|,[[:space:]]*['\"])[[:space:]]*['\"]?[^[:space:]'\",;)]+"
RE_EMAIL='[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}'
RE_PHONE_PLUS="${B}\\+[1-9][0-9]{0,2}[ ./()-]*[0-9]([ ./()-]{0,2}[0-9])+(\$|[^0-9A-Za-z])"
RE_PHONE_ZERO="${B}00[1-9][0-9]{0,2}[ ()-]*[0-9]([ ()-]{0,2}[0-9])+(\$|[^0-9A-Za-z])"
RE_PHONE_NATIONAL="${B}\\(?0[1-9][0-9]{1,4}\\)?[ /-]?[0-9]{3,9}([ -][0-9]{1,6}){0,3}(\$|[^0-9A-Za-z/-]|[/-][^0-9])"
RE_FILENAME='(^|/)\.env($|\.)|\.sql$|\.sql\.gz$|\.sqlite3?$|\.har$|(^|/)cookies?(\.[A-Za-z0-9]+)?$|(^|/)[^/]*cookies?[^/]*\.(txt|json|sqlite)$'

# scan_cat <label> <awk-cat> <grep-flag-or-empty> <regex> [input file, default: CONTENT]
scan_cat() {
	grep -nEo $3 -e "$4" "${5:-$TMP/content}" 2>/dev/null \
		| awk -v cat="$2" -v label="$1" -f "$TMP/post.awk" "$TMP/meta" - >> "$TMP/commit-hits"
}

total_lines=0
ncommits=0

scan_commit() {
	c=$1
	short=$(git rev-parse --short "$c")
	: > "$TMP/commit-hits"
	: > "$TMP/content"
	: > "$TMP/meta"

	git -c core.quotepath=false diff-tree --root --no-commit-id -r --no-renames --diff-filter=A --name-only "$c" \
		| grep -Ei -e "$RE_FILENAME" \
		| awk '{ print $0 ":1: secret-filename: newly tracked file" }' >> "$TMP/commit-hits"

	git -c core.quotepath=false diff-tree -p --root --no-commit-id --unified=0 --no-renames --no-color --no-ext-diff "$c" \
		| awk -v content="$TMP/content" -v meta="$TMP/meta" -f "$TMP/collect.awk"
	[ -f "$TMP/content" ] || : > "$TMP/content"
	[ -f "$TMP/meta" ] || : > "$TMP/meta"

	nl=$(wc -l < "$TMP/content" | tr -d ' ')
	total_lines=$((total_lines + nl))

	if [ "$nl" -gt 0 ]; then
		scan_cat secret-private-key secret-line ""    "$RE_PRIVKEY"
		scan_cat secret-aws-key secret-token ""       "$RE_AWS"
		scan_cat secret-github-token secret-token ""  "$RE_GITHUB"
		scan_cat secret-slack-token secret-token ""   "$RE_SLACK"
		scan_cat secret-stripe-key secret-token ""    "$RE_STRIPE"
		scan_cat secret-anthropic-key secret-token "" "$RE_ANTHROPIC"
		scan_cat secret-openai-key secret-token ""    "$RE_OPENAI"
		scan_cat secret-password secret-password -i   "$RE_PASSWORD"
		scan_cat email email ""                       "$RE_EMAIL"
		# Only the phone checks read the allowlist-masked copy (see the header).
		awk -v allow="$ALLOW" -f "$TMP/mask.awk" "$TMP/meta" "$TMP/content" > "$TMP/content-phone"
		scan_cat phone phone-intl ""                  "$RE_PHONE_PLUS"     "$TMP/content-phone"
		scan_cat phone phone-intl ""                  "$RE_PHONE_ZERO"     "$TMP/content-phone"
		scan_cat phone phone-national ""              "$RE_PHONE_NATIONAL" "$TMP/content-phone"
	fi

	sort -u "$TMP/commit-hits" | sed "s/\$/  [commit $short]/" >> "$HITS"
}

if [ -n "$base" ]; then
	range="$base..$head"
else
	range="$head"
fi

commits=$(git rev-list --reverse --no-merges "$range") || { echo "scan-secrets: cannot list commits for $range" >&2; exit 2; }

for c in $commits; do
	ncommits=$((ncommits + 1))
	scan_commit "$c"
done

# ---- commit identities: the author and committer address of every commit in the range (see the header).
# Merge commits are included here: they add no lines of their own, but they carry an identity.
git log --format='%h%x09%ae%x09%ce' "$range" > "$TMP/idents" || { echo "scan-secrets: cannot read commit identities for $range" >&2; exit 2; }
awk -F'\t' '
	function personal(e,   at, l, d) {
		e = tolower(e)
		at = index(e, "@")
		if (at < 2 || at == length(e)) return 0
		l = substr(e, 1, at - 1)
		d = substr(e, at + 1)
		if (d ~ /(^|\.)users\.noreply\.github\.com$/) return 0
		if (d ~ /(^|\.)example\.com$/) return 0
		if (l == "noreply" || l == "no-reply") return 0
		return 1
	}
	{
		if (personal($2)) print "(commit author): identity-email: " $2 "  [commit " $1 "]"
		if (personal($3)) print "(commit committer): identity-email: " $3 "  [commit " $1 "]"
	}
' "$TMP/idents" > "$TMP/ident-hits"
nident=$(wc -l < "$TMP/ident-hits" | tr -d ' ')
cat "$TMP/ident-hits" >> "$HITS"

if [ -s "$HITS" ]; then
	cat "$HITS"
	nh=$(wc -l < "$HITS" | tr -d ' ')
	[ "$nident" -gt 0 ] && echo "scan-secrets: identity-email means a commit would publish that address. Set a noreply address with 'git config user.email', then re-author the commit(s), for one commit: git commit --amend --reset-author --no-edit" >&2
	echo "scan-secrets: BLOCKED - $nh hit(s) in $ncommits commit(s). Fix them, or push with 'git push --no-verify' if you are sure." >&2
	exit 1
fi

echo "scan-secrets: OK - $ncommits commit(s), $total_lines added line(s) scanned, no secrets, real e-mail addresses, diallable phone numbers or personal commit e-mail addresses"
exit 0
