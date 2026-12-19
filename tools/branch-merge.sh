#!/bin/sh
# branch-merge.sh - main merged into a check of a branch, here only: a run of build-jail.yml
# that checks a branch (the input ports, no publish, no plan) checks it with main of
# azsupport/ports as main is when the run starts, and with the tests of its tests_ref with
# main of azsupport/azsupport in them: this script merges the two mains, into the checkout
# and into the files of azsupport/azsupport the build reads, and pushes nothing; only a
# conflict stops the check, its files named (aZ, 19.12.2026 15:45: the checks 50486873454
# and 50487705321 stopped at their start as main had moved while they waited for a runner;
# until then a check of a branch behind main stopped so, and land-branch.py merged main into
# the branch and started the check again). The second part of the checks of such a run
# (checks-jail.yml, the input split_checks) makes the same merges from the commits the
# request of the build names (tools/jail-checks.sh compares the trees and the tests).
#
# Usage (from the top of a checkout of this tree):
#   sh tools/branch-merge.sh ports [<commit>]
#       main of azsupport/ports (the commit given: that one, as the build merged it) into
#       the checkout: its history fetched (actions/checkout fetches one commit), the merge by
#       git merge-tree into a commit made of the two commits alone (author, committer and
#       time of the bot and of the commit of main, the message of their hashes: the same
#       commit wherever it is made), the checkout moved to it (fast forward); a checkout
#       with main in it: nothing; one that main has in it: moved to main
#   sh tools/branch-merge.sh tests <commit of tests_ref> <commit of main> <level> <archive>
#       main of azsupport/azsupport into the commit of tests_ref, in a clone without blobs
#       (RUNS_TOKEN): when the merge changes what the build reads of azsupport/azsupport
#       (tests/ports/, freebsd/<level>/src.conf, freebsd/world-obj, distfiles/), those files
#       of the merge into <archive> (tar.gz with the paths under one directory, as the
#       tarballs of the API of GitHub; git get-tar-commit-id gives the commit of the merge,
#       made as above); else no archive: the commit of tests_ref has those files as the
#       merge would. A conflict outside those files stops nothing: the build reads none of them
# The lines of what it did go to stdout (the step "A check of a branch with main merged into
# it": branch-check.txt, the report), the last a line for the scripts:
#   merged: <repository> main=<commit> head=<commit> commit=<commit> commits=<n>
# (commit: the tree the check takes; commits: those of main not in head, 0: nothing merged).
# Nothing of the commits of the private azsupport/azsupport but their hashes, and of its files
# only the names of the tests, src.conf and world-obj, the others counted (this log is public:
# a path there may name a server). A conflict: "branch: FAIL (... a conflict in <files> ...)".
# Environment: RUNS_TOKEN (tests); GITHUB_REF_NAME, TESTS_REF: the names in the lines;
# AZBSD_MERGE_TESTS_URL: the repository of the tests instead of azsupport/azsupport (a path,
# for a test).
# Exit status: 0 merged, or nothing to merge; 1 a conflict; 2 git or the network failed.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
top="$(cd "$(dirname "$0")/.." && pwd -P)"
cmd="${1:-}"
[ $# -gt 0 ] && shift
tmp="$(mktemp -d "${TMPDIR:-/tmp}/branch-merge.XXXXXX")" || exit 2
trap 'rm -rf "$tmp"' EXIT
bot_name='github-actions[bot]'
bot_mail='41898282+github-actions[bot]@users.noreply.github.com'

err() { echo "branch-merge: $*" >&2; }
hide() { sed 's#x-access-token:[^@]*@#x-access-token:***@#g'; }
is_sha() { printf '%s\n' "$1" | grep -q -x -E '[0-9a-f]{40}'; }
s8() { printf '%.8s' "$1"; }

# fetch <git fetch arguments>: three tries, 10 and 20 seconds apart; FETCH_IN: the file of
# its standard input (--stdin), read again by each try
fetch() {
    _i=0
    while :; do
        # shellcheck disable=SC2086
        if timeout 900 git ${FETCH_NEGOTIATION:+-c fetch.negotiationAlgorithm=$FETCH_NEGOTIATION} fetch -q --no-tags "$@" \
            < "${FETCH_IN:-/dev/null}" 2> "$tmp/fetch.err"; then
            return 0
        fi
        _i=$((_i + 1))
        if [ "$_i" -ge 3 ]; then
            err "git fetch failed: $(hide < "$tmp/fetch.err" | tail -n 2 | tr '\n' ' ')"
            return 1
        fi
        sleep $((_i * 10))
    done
}

# merge_tree <first> <second>: the merge of second into first by git merge-tree (no
# worktree, nothing written but objects): the tree into $tmp/tree and 0; a conflict: the
# files into $tmp/conflicts and 1; an error: 2
merge_tree() {
    : > "$tmp/conflicts"
    git merge-tree --write-tree --name-only --no-messages "$1" "$2" > "$tmp/mt.out" 2> "$tmp/mt.err"
    _rc=$?
    case "$_rc" in
        0|1)
            sed -n 1p "$tmp/mt.out" > "$tmp/tree"
            is_sha "$(cat "$tmp/tree")" || { err "git merge-tree printed no tree"; return 2; }
            sed -n '2,$p' "$tmp/mt.out" | sed '/^$/,$d' | LC_ALL=C sort -u > "$tmp/conflicts"
            [ "$_rc" = 0 ] && return 0
            [ -s "$tmp/conflicts" ] || { err "git merge-tree: a conflict without files"; return 2; }
            return 1
            ;;
    esac
    err "git merge-tree failed: $(hide < "$tmp/mt.err" | tail -n 2 | tr '\n' ' ')"
    return 2
}

# mk_commit <tree> <first parent> <second parent>: the merge commit, made of these alone
mk_commit() {
    _t="$(git log -1 --format=%ct "$3")" || return 1
    _m="Merge main $(printf '%.12s' "$3") into $(printf '%.12s' "$2") for a check, here only (tools/branch-merge.sh)"
    env GIT_AUTHOR_NAME="$bot_name" GIT_AUTHOR_EMAIL="$bot_mail" GIT_AUTHOR_DATE="@$_t +0000" \
        GIT_COMMITTER_NAME="$bot_name" GIT_COMMITTER_EMAIL="$bot_mail" GIT_COMMITTER_DATE="@$_t +0000" \
        git commit-tree --no-gpg-sign "$1" -p "$2" -p "$3" -m "$_m"
}

# names <file> <most>: the lines of a file on one line, the first <most> of them
names() {
    _n="$(grep -c . "$1")"
    _l="$(head -n "$2" "$1" | tr '\n' ' ')"
    _l="${_l% }"
    [ "$_n" -le "$2" ] || _l="$_l and $((_n - $2)) more"
    printf '%s' "$_l"
}
# pub <file> <most>: the files of azsupport/azsupport in a file, as this public log may name
# them: the tests (tests/ports/<name>-test.sh), freebsd/<level>/src.conf and
# freebsd/world-obj by name, the others only counted (their paths may name servers)
pub() {
    _n="$(grep -c . "$1")"
    _l="$(grep -E '^(tests/ports/[A-Za-z0-9._-]+-test\.sh|freebsd/[A-Za-z0-9._-]+/src\.conf|freebsd/world-obj)$' "$1" |
        head -n "$2" | tr '\n' ' ')"
    _l="${_l% }"
    _k="$(printf '%s\n' "$_l" | wc -w | tr -d ' ')"
    if [ -z "$_l" ]; then
        _l="$_n files"
    elif [ "$_k" -lt "$_n" ]; then
        _l="$_l and $((_n - _k)) more"
    fi
    printf '%s' "$_l"
}

cmd_ports() {
    want="${1:-}"
    [ -z "$want" ] || is_sha "$want" || { err "not a commit: $want"; return 2; }
    cd "$top" || return 2
    ref="${GITHUB_REF_NAME:-HEAD}"
    head="$(git rev-parse HEAD)" || return 2
    un=""
    [ "$(git rev-parse --is-shallow-repository)" != true ] || un=--unshallow
    if [ -n "$want" ]; then
        fetch $un origin "$want" || return 2
        main="$want"
    else
        fetch $un origin "+refs/heads/main:refs/remotes/origin/main" || return 2
        main="$(git rev-parse refs/remotes/origin/main)" || return 2
    fi
    if git merge-base --is-ancestor "$main" "$head"; then
        echo "branch: $ref $(s8 "$head") has main $(s8 "$main") of azsupport/ports in it: nothing to merge"
        echo "merged: azsupport/ports main=$main head=$head commit=$head commits=0"
        return 0
    fi
    n="$(git rev-list --count "$head..$main")"
    git log --first-parent --format='%h %s' "$head..$main" > "$tmp/log"
    k="$(grep -c . "$tmp/log")"
    if git merge-base --is-ancestor "$head" "$main"; then
        git merge -q --ff-only "$main" || { err "git merge --ff-only $main failed"; return 2; }
        new="$main"
        echo "branch: $ref $(s8 "$head") has no commit of its own beyond main: main $(s8 "$main") of azsupport/ports taken for this check (fast forward, $n commits), nothing pushed:"
    else
        merge_tree "$head" "$main"
        case $? in
            0) ;;
            1)
                echo "branch: FAIL (main $(s8 "$main") of azsupport/ports does not merge into $ref $(s8 "$head"): a conflict in $(names "$tmp/conflicts" 20): merge main into the branch by hand)"
                return 1
                ;;
            *) return 2 ;;
        esac
        new="$(mk_commit "$(cat "$tmp/tree")" "$head" "$main")" && is_sha "$new" || { err "git commit-tree failed"; return 2; }
        git merge -q --ff-only "$new" || { err "git merge --ff-only of the merge failed"; return 2; }
        echo "branch: main $(s8 "$main") of azsupport/ports merged into $ref $(s8 "$head") for this check (the commit $(s8 "$new") here, nothing pushed): $n commits of main not in the branch, $k on its first parent:"
    fi
    head -n 20 "$tmp/log" | cut -c1-200 | sed 's/^/branch:   /'
    [ "$k" -le 20 ] || echo "branch:   ... and $((k - 20)) more"
    echo "merged: azsupport/ports main=$main head=$head commit=$new commits=$n"
}

cmd_tests() {
    ts="${1:-}"; tm="${2:-}"; level="${3:-}"; out="${4:-}"
    is_sha "$ts" && is_sha "$tm" || { err "not commits: $ts $tm"; return 2; }
    printf '%s\n' "$level" | grep -q -x -E '[A-Za-z0-9._-]+' || { err "not a level: $level"; return 2; }
    [ -n "$out" ] || { err "no archive given"; return 2; }
    tref="${TESTS_REF:-tests_ref}"
    url="${AZBSD_MERGE_TESTS_URL:-}"
    if [ -z "$url" ]; then
        [ -n "${RUNS_TOKEN:-}" ] || { err "no RUNS_TOKEN"; return 2; }
        url="https://x-access-token:${RUNS_TOKEN}@github.com/azsupport/azsupport.git"
    fi
    rm -f "$out"
    # a bare clone without blobs (the commits and trees of azsupport/azsupport: 3 MB on
    # 19.12.2026), the blobs as the merge and the archive need them
    GIT_DIR="$tmp/tests.git"; export GIT_DIR
    git init -q --bare "$GIT_DIR" && git remote add origin "$url" &&
        git config remote.origin.promisor true && git config remote.origin.partialclonefilter blob:none ||
        { err "git init of the clone of the tests failed"; return 2; }
    fetch --filter=blob:none origin "$ts" "$tm" || return 2
    if git merge-base --is-ancestor "$tm" "$ts"; then
        echo "tests: $tref $(s8 "$ts") has main $(s8 "$tm") of azsupport/azsupport in it: nothing to merge"
        echo "merged: azsupport/azsupport main=$tm head=$ts commit=$ts commits=0"
        return 0
    fi
    n="$(git rev-list --count "$ts..$tm")"
    merge_tree "$ts" "$tm"
    rc=$?
    [ "$rc" -le 1 ] || return 2
    read_re="^(tests/ports/|freebsd/$level/src\.conf\$|freebsd/world-obj\$|distfiles/)"
    grep -E "$read_re" "$tmp/conflicts" > "$tmp/conflicts-read"
    grep -v -E "$read_re" "$tmp/conflicts" > "$tmp/conflicts-other"
    if [ -s "$tmp/conflicts-read" ]; then
        echo "branch: FAIL (main $(s8 "$tm") of azsupport/azsupport does not merge into $tref $(s8 "$ts") (tests_ref): a conflict in $(pub "$tmp/conflicts-read" 20): merge main into it by hand)"
        return 1
    fi
    tree="$(cat "$tmp/tree")"
    set -- tests/ports "freebsd/$level/src.conf" freebsd/world-obj distfiles
    git diff --no-renames --name-only "$ts" "$tree" -- "$@" > "$tmp/changed" || { err "git diff failed"; return 2; }
    [ ! -s "$tmp/conflicts-other" ] ||
        echo "tests: $(grep -c . "$tmp/conflicts-other") files of the merge conflict outside what the build reads, which it takes none of"
    if [ ! -s "$tmp/changed" ]; then
        echo "tests: $tref $(s8 "$ts") (tests_ref): $n commits of main $(s8 "$tm") of azsupport/azsupport not in it, none of them in what the build reads (tests/ports/, freebsd/$level/src.conf, freebsd/world-obj, distfiles/): the tests of $(s8 "$ts")"
        echo "merged: azsupport/azsupport main=$tm head=$ts commit=$ts commits=$n"
        return 0
    fi
    c="$(mk_commit "$tree" "$ts" "$tm")" && is_sha "$c" || { err "git commit-tree failed"; return 2; }
    # the paths there are (git archive stops on one that matches nothing); their blobs in one
    # fetch, those of the two commits (a file both changed has a blob of the merge, made here)
    for p in "$@"; do
        shift
        [ -z "$(git ls-tree "$c" -- "$p")" ] || set -- "$@" "$p"
    done
    [ $# -gt 0 ] || { err "none of tests/ports/, freebsd/$level/src.conf, freebsd/world-obj, distfiles/ in the merge"; return 2; }
    git ls-tree -r "$c" -- "$@" | awk '$2 == "blob" { print $3 }' | LC_ALL=C sort -u > "$tmp/blobs-merge"
    { git ls-tree -r "$ts" -- "$@"; git ls-tree -r "$tm" -- "$@"; } | awk '$2 == "blob" { print $3 }' |
        LC_ALL=C sort -u > "$tmp/blobs-both"
    LC_ALL=C comm -12 "$tmp/blobs-merge" "$tmp/blobs-both" > "$tmp/blobs"
    if [ -s "$tmp/blobs" ]; then
        FETCH_IN="$tmp/blobs"; FETCH_NEGOTIATION=noop
        fetch --no-write-fetch-head --recurse-submodules=no --filter=blob:none --stdin origin || return 2
        unset FETCH_IN FETCH_NEGOTIATION
    fi
    git archive --format=tar --prefix="azsupport-azsupport-$(printf '%.12s' "$c")/" "$c" -- "$@" 2> "$tmp/archive.err" |
        gzip -n > "$out.new" && [ -s "$out.new" ] && gzip -t "$out.new" && mv "$out.new" "$out" ||
        { err "git archive of the merge failed: $(hide < "$tmp/archive.err" | tail -n 2 | tr '\n' ' ')"; rm -f "$out.new"; return 2; }
    echo "tests: main $(s8 "$tm") of azsupport/azsupport merged into $tref $(s8 "$ts") (tests_ref) for this check (the commit $(s8 "$c") here, nothing pushed): $n commits of main not in it; what the build reads changed by them: $(pub "$tmp/changed" 10)"
    echo "merged: azsupport/azsupport main=$tm head=$ts commit=$c commits=$n"
}

case "$cmd" in
    ports) cmd_ports "$@" ;;
    tests) cmd_tests "$@" ;;
    *) echo "usage: sh tools/branch-merge.sh ports [<commit>] | tests <commit of tests_ref> <commit of main> <level> <archive>" >&2; exit 2 ;;
esac
