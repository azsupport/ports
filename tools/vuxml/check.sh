#!/bin/sh
# check.sh - the vuln.xml of tools/vuxml/build.py checked with pkg itself (FreeBSD), before it
# is published:
#   1. every version comparison build.py made (its --cmplog) against pkg version -t;
#   2. every case of its --tests: pkg audit -f <ours> must report for <name>-<version> the vids
#      that pkg audit -f <original> reports for the packages of its "as" (space separated: the
#      same version, or for a version of the new format of version-map.tsv the old version it
#      stands for; the FreeBSD names of an alias; a build of azsupport and its libraries), but
#      for the vids narrowings take away from our builds with the patches, with the vids it
#      gains (a CVE open for us past a revision of FreeBSD);
#   3. the same for the synthetic entries of its --selftest (every shape of range for each
#      package of version-map.tsv): <dir>/original.xml, <dir>/vuln.xml, <dir>/tests.tsv.
# The table of the cases goes to <out.md>: per package, each version, pkg version -t of it
# against the split of its formats and the vids of both files. Exit 1 on a mismatch.
#
# Usage: sh tools/vuxml/check.sh <original.xml> <vuln.xml> <tests.tsv> <cmplog.tsv> <selftest dir> <out.md>
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
[ $# -eq 6 ] || { echo "usage: sh tools/vuxml/check.sh <original.xml> <vuln.xml> <tests.tsv> <cmplog.tsv> <selftest dir> <out.md>" >&2; exit 2; }
orig="$1"; ours="$2"; tests="$3"; cmplog="$4"; st="$5"; out="$6"
w="$(mktemp -d "${TMPDIR:-/tmp}/vuxml-check.XXXXXX")"
bad=0

# 1. the comparisons of build.py
n=0; nbad=0
while IFS="$(printf '\t')" read -r a b r; do
    [ -n "$a" ] || continue
    n=$((n + 1))
    p="$(pkg version -t "$a" "$b")"
    if [ "$p" != "$r" ]; then
        nbad=$((nbad + 1))
        echo "pkg version -t $a $b: $p, build.py: $r" >> "$w/cmp-bad"
    fi
done < "$cmplog"
[ "$nbad" -eq 0 ] || bad=1

# vids <file> <file of name-version lines>: "<name-version> <vid>" a line, as pkg audit -f
# reports them. pkg audit keeps one package of a name from its arguments (a hash of their
# names: the others are not audited), so a call takes one version of each name: as many calls
# as the most versions of one name.
vids() {
    awk '{ n = $0; sub(/-[^-]*$/, "", n); print ++c[n], $0 }' "$2" > "$w/vids.idx"
    _max="$(awk '$1 > m { m = $1 } END { print m + 0 }' "$w/vids.idx")"
    _i=1
    while [ "$_i" -le "$_max" ]; do
        # shellcheck disable=SC2046
        pkg audit -f "$1" $(awk -v i="$_i" '$1 == i { print $2 }' "$w/vids.idx") 2>> "$w/audit.err" | awk '
            / is vulnerable:$/ { cur = $1; next }
            /WWW: / { v = $NF; sub(/.*\//, "", v); sub(/\.html$/, "", v); if (cur != "") print cur, tolower(v) }'
        _i=$((_i + 1))
    done
    return 0
}

# check <ours.xml> <original.xml> <tests.tsv> <label>: the cases of one file
check() {
    _o="$1"; _r="$2"; _t="$3"; _l="$4"
    grep -v '^#' "$_t" | awk -F '\t' '{ print $2 "-" $3 }' | sort -u > "$w/$_l.ours.names"
    grep -v '^#' "$_t" | awk -F '\t' '{ n = split($4, a, " "); for (i = 1; i <= n; i++) print a[i] }' | sort -u > "$w/$_l.orig.names"
    vids "$_o" "$w/$_l.ours.names" | sort -u > "$w/$_l.ours.vids"
    vids "$_r" "$w/$_l.orig.names" | sort -u > "$w/$_l.orig.vids"
    grep -v '^#' "$_t" | while IFS="$(printf '\t')" read -r _file _name _ver _as _gone _split _added; do
        _got="$(awk -v k="$_name-$_ver" '$1 == k { print $2 }' "$w/$_l.ours.vids" | sort -u | tr '\n' ' ')"
        # the vids of every version of the original it stands for, less those narrowings take
        # away, with those it gains (a CVE open for us past a revision of FreeBSD)
        _want="$({ awk -v k=" $_as " -v g=",$_gone," 'index(k, " " $1 " ") > 0 && index(g, "," $2 ",") == 0 { print $2 }' "$w/$_l.orig.vids"
            [ "${_added:--}" = - ] || printf '%s\n' "$_added" | tr ',' '\n'; } | sort -u | tr '\n' ' ')"
        _cmp="-"
        [ -n "${_split:-}" ] && [ "$_split" != "-" ] && _cmp="$(pkg version -t "$_ver" "$_split") $_split"
        if [ "$_got" = "$_want" ]; then _ok=OK; else _ok=FAIL; fi
        _show="$(printf '%s' "$_as" | awk '{ printf "%s", $1; if (NF > 1) printf " +%d", NF - 1 }')"
        printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$_l" "$_name" "$_ver" "$_show" "$_cmp" "${_got:-none}" "${_want:-none}" "$_ok"
    done > "$w/$_l.rows"
    grep -q 'FAIL$' "$w/$_l.rows" && bad=1
    return 0
}

check "$ours" "$orig" "$tests" published
check "$st/vuln.xml" "$st/original.xml" "$st/tests.tsv" selftest

{
    echo "### vuxml: the checks with pkg $(pkg -v)"
    echo
    echo "- pkg version -t on every comparison of build.py: $n, differing $nbad"
    [ -s "$w/cmp-bad" ] && sed 's/^/  - /' "$w/cmp-bad" | head -n 50
    for l in published selftest; do
        echo "- $l: $(wc -l < "$w/$l.rows" | tr -d ' ') cases, $(grep -c 'FAIL$' "$w/$l.rows") FAIL"
    done
    [ -s "$w/audit.err" ] && echo "- pkg audit said: $(head -n 3 "$w/audit.err" | tr '\n' ' ')"
    for l in published selftest; do
        echo
        echo "#### $l: pkg audit -f, ours against the original"
        echo
        echo "| package | version | judged as | pkg version -t against the split | vids, ours | vids, original | |"
        echo "|---|---|---|---|---|---|---|"
        awk -F '\t' '{ printf "| %s | %s | %s | %s | %s | %s | %s |\n", $2, $3, ($4 == $2 "-" $3 ? "itself" : $4), $5, $6, $7, $8 }' "$w/$l.rows"
    done
} > "$out"
echo "vuxml check: $n comparisons ($nbad differ); published $(wc -l < "$w/published.rows" | tr -d ' ') cases ($(grep -c 'FAIL$' "$w/published.rows") FAIL); selftest $(wc -l < "$w/selftest.rows" | tr -d ' ') cases ($(grep -c 'FAIL$' "$w/selftest.rows") FAIL)"
exit "$bad"
