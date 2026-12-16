#!/bin/sh
# release-snapshot.sh - the repository of pkg of a release of build.yml (azbsd15.1-amd64v3,
# azbsd15.1-amd64v2; azsupport-fbsd15-amd64-v3 and -v2 before 07.12.2026) kept also as a
# release of its own for each publish, one that never
# changes: <tag>-<YYMMDDHHMM> (UTC; those made before 07.12.2026, when the dates in names
# took a year of two digits: <tag>-<YYYYMMDD>-<HHMM>) with the catalog and every package of that
# repository, so that a server goes back to it by the url of its repository azbsd, as a
# publish takes from the release the packages its repository has no more (aZ, 18.11.2026:
# «может 31 последних версий будем хранить?», «чуть что я бы переключал индекс
# репозитория на старее версию»). The old packages cannot stay in the release itself:
# GitHub keeps at most 1000 files in a release (HTTP 422, run 43930987665, 16.11.2026),
# and a build of every port gives every package a new name; it limits neither the size
# of releases nor their bandwidth (docs.github.com, "About releases").
#
# A snapshot is kept only with every file of its repository, each by its name and its
# sha256 (the digest GitHub gives for it): a server switched to one that lacks some would
# lack those packages. What it lacks goes up at the end of the publish (after) and, what
# is missing still, before the next publish (before), which publishes nothing until the
# snapshot of the release as it is has every file (07.12.2026: the snapshots of runs
# 47887230414 and 47887224634, azsupport-fbsd15-amd64v2-2612072017 and
# azsupport-fbsd15-amd64v3-2612072043, stopped at 719 and 135 of their 783 files on the
# limits of GitHub, and before took the first, which had the catalog, for kept).
#
# Usage:
#   sh tools/release-snapshot.sh before <tag>
#     Before a publish: the release <tag> as it is, kept in full. Its snapshot is the newest
#     one of <tag> when that has its catalog (packagesite.pkg, the same digest), or when it
#     has no catalog yet, only files of the release and went up after its catalog (an after
#     that stopped halfway); else <tag>-<YYMMDDHHMM> by the time the catalog went up (the
#     repository published before the snapshots began, or by a publish whose snapshot was
#     not made). The files the snapshot lacks are downloaded from the release, each checked
#     against the digest GitHub gives for it, and go up.
#   sh tools/release-snapshot.sh after <directory> <tag> <keep>
#     After a publish: the files of <directory>, the repository just published, as the
#     snapshot <tag>-<now>; once it has them all, away with the snapshots of <tag> past the
#     newest <keep> (0: none away).
#   sh tools/release-snapshot.sh check <tag>
#     Nothing changes: the snapshot of the release <tag> as it is (the one before takes) and
#     the files it lacks.
#
# The limits of GitHub are waited out, HTTP 403 or 429: "API rate limit exceeded for
# installation" (the requests of an hour of the token of the runs, which both levels spend;
# run 47887224634) and "You have exceeded a secondary rate limit" (a burst of uploads; run
# 47887230414). The wait: Retry-After of the answer when it gives one, else up to
# X-RateLimit-Reset when no request of the hour is left (from GET /rate_limit when the answer
# has no such header), else 1, 2, 4, 8, then 15 minutes
# (docs.github.com, "Rate limits for the REST API"). The files go up one by one, a pause of
# 15 s after each 20, as the publish takes them (778 packages without a limit, run
# 47887230414). The waits end at a deadline: AZBSD_SNAPSHOT_WAIT seconds from the start
# (7200 by default: a reset of the limit of the hour and the 783 files of a repository one by
# one), never later than the end of the job (AZBSD_JOB_START, the start of the job of
# build.yml and build-jail.yml; their timeout-minutes, 350 on a runner of GitHub, 1380 on
# ours, or AZBSD_JOB_MINUTES) less an hour for before (the publish after it) and 20
# minutes for after (the steps after it).
#
# A snapshot incomplete at the deadline is an error of the run, not a warning: "::error"
# (an annotation of the run), the summary of the step and the report of the run (report.md
# of the workspace, which the step "Report to azsupport/azsupport" sends to the branch
# runs), with the status 1. The step of the publish goes on: by then the release is
# published in full and serves the same packages, the next before tops the snapshot up
# before the release changes, and a failed step would read as a publish that failed (its
# drafts kept, publish=failure in the report, a publish again).
#
# Environment: GH_TOKEN and GITHUB_REPOSITORY (gh); GITHUB_SERVER_URL, GITHUB_RUN_ID and
# GITHUB_SHA for the notes of a snapshot; AZBSD_SNAPSHOT_WAIT, AZBSD_JOB_START,
# AZBSD_JOB_MINUTES and RUNNER_ENVIRONMENT for the deadline; GITHUB_STEP_SUMMARY and
# GITHUB_WORKSPACE for the error.
# A snapshot is made at the head of main, as the release (build.yml: the token of a run
# may not make a ref whose files of .github/workflows differ from those of main), and it
# is never the latest release of the repository. A server goes back to one with its url
# in /usr/local/etc/pkg/repos/azbsd.conf (README.md, "A server and the repository azbsd").
# Exit status: 0 done, or nothing to do; 1 failed (before: then nothing is to be
# published, the release as it is would be lost; after: the snapshot lacks files; check:
# the release has no snapshot with every file); 2 a wrong call.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
usage() {
    echo "usage: sh tools/release-snapshot.sh before <tag> | after <directory> <tag> <keep> | check <tag>" >&2
    exit 2
}
repo="${GITHUB_REPOSITORY:?}"
server="${GITHUB_SERVER_URL:-https://github.com}"
run="$server/$repo/actions/runs/${GITHUB_RUN_ID:-?}"
w="$(mktemp -d "${TMPDIR:-/tmp}/release-snapshot.XXXXXX")" || exit 1
trap 'rm -rf "$w"' EXIT
say() { printf 'snapshot: %s\n' "$*"; }
sha256f() {
    if command -v sha256sum > /dev/null 2>&1; then sha256sum < "$1" | cut -c1-64; else sha256 -q "$1"; fi
}
num() { case "$1" in '' | *[!0-9]*) return 1 ;; esac; return 0; }
lines() { wc -l < "$1" | tr -d ' '; }
first5() { head -n 5 "$1" | tr '\n' ' ' | sed 's/ $//'; }

# the deadline of the waits (seconds since the epoch): deadline_set <seconds kept before
# the end of the job>; _late=1 once a wait would go past it
deadline=$(($(date +%s) + 7200))
_late=0
deadline_set() {
    _wait="${AZBSD_SNAPSHOT_WAIT:-7200}"
    num "$_wait" || _wait=7200
    deadline=$(($(date +%s) + _wait))
    num "${AZBSD_JOB_START:-}" || return 0
    _jm="${AZBSD_JOB_MINUTES:-}"
    if ! num "$_jm"; then
        if [ "${RUNNER_ENVIRONMENT:-}" = github-hosted ]; then _jm=350; else _jm=1380; fi
    fi
    _end=$((AZBSD_JOB_START + _jm * 60 - $1))
    [ "$_end" -ge "$deadline" ] || deadline="$_end"
}

# hdr <name>: the value of the header <name> (lower case) of the last answer
hdr() {
    awk -v k="$1" 'NR > 1 { i = index($0, ":"); if (i > 0 && tolower(substr($0, 1, i - 1)) == k) {
        v = substr($0, i + 1); sub(/^[ \t]+/, "", v); print v; exit } }' "$w/r.h"
}
# what <endpoint>: the endpoint without the host of the uploads and the repository
what() {
    _x="${1#https://uploads.github.com/}"
    printf 'gh api %s' "${_x#repos/"$repo"/}"
}

# gh_req <endpoint> [<options of gh api>]: gh api with the headers of its answer (-i); the
# body of the answer (or what --jq makes of it) to stdout, its HTTP status in _http (000: no
# answer), its message in $w/r.msg. Again while the answer is a limit of GitHub (403 or 429
# with Retry-After, with X-RateLimit-Remaining 0 or saying "rate limit") and the deadline
# allows the wait, or a failure of GitHub or of the network (5xx: 20 s, 40 s ... at most 5
# minutes, 8 times; no answer: 5 times). Status 0: an answer 2xx; 1: another answer, or
# none in time (_late=1: the deadline)
gh_req() {
    _lim=0
    _fail=0
    while :; do
        : > "$w/r.h"
        : > "$w/r.b"
        gh api -i "$@" < /dev/null > "$w/r" 2> "$w/r.err"
        _rc=$?
        awk -v h="$w/r.h" -v b="$w/r.b" '!e { sub(/\r$/, ""); if ($0 == "") { e = 1; next } print > h; next }
            { print > b }' "$w/r"
        _http="$(awk 'NR == 1 { c = "000"; if ($1 ~ /^HTTP\// && $2 ~ /^[0-9][0-9][0-9]$/) c = $2; print c; exit }' "$w/r.h")"
        [ -n "$_http" ] || _http=000
        if [ "$_rc" -eq 0 ]; then
            cat "$w/r.b"
            return 0
        fi
        { sed -n 's/^gh: //p' "$w/r.err" | sed 's/ (HTTP [0-9]*)$//'; sed -n 's/.*"message": *"\([^"]*\)".*/\1/p' "$w/r.b"; cat "$w/r.err"; } |
            grep . | head -n 1 | cut -c1-200 > "$w/r.msg"
        _z=""
        case "$_http" in
            403 | 429)
                _ra="$(hdr retry-after)"
                _rem="$(hdr x-ratelimit-remaining)"
                _rs="$(hdr x-ratelimit-reset)"
                if num "$_ra" || [ "$_rem" = 0 ] || grep -q -i 'rate limit' "$w/r.b" "$w/r.err"; then
                    _lim=$((_lim + 1))
                    if num "$_ra"; then
                        _z=$((_ra + 1))
                    elif [ "$_rem" = 0 ] && num "$_rs"; then
                        _z=$((_rs - $(date +%s) + 5))
                        [ "$_z" -ge 5 ] || _z=5
                    else
                        # no Retry-After and no reset in the answer: the reset of the limit of the hour
                        # from GET /rate_limit (no limit counts it), when it has no request left; the
                        # 403 "API rate limit exceeded for installation" of the list of the assets of a
                        # snapshot gave neither (runs 48002825301 and 48002828899: the pauses 60 … 900 s,
                        # 45 minutes, while the limit came back in their last 900 s)
                        _rs="$(gh api rate_limit --jq '.resources.core | select(.remaining == 0) | .reset' < /dev/null 2> /dev/null)"
                        if num "$_rs"; then
                            _z=$((_rs - $(date +%s) + 5))
                            [ "$_z" -ge 5 ] || _z=5
                        else
                            case "$_lim" in 1) _z=60 ;; 2) _z=120 ;; 3) _z=240 ;; 4) _z=480 ;; *) _z=900 ;; esac
                        fi
                    fi
                fi
                ;;
            5[0-9][0-9])
                _fail=$((_fail + 1))
                if [ "$_fail" -le 8 ]; then _z=$((_fail * 20)); [ "$_z" -le 300 ] || _z=300; fi
                ;;
            000)
                _fail=$((_fail + 1))
                [ "$_fail" -gt 5 ] || _z=$((_fail * 20))
                ;;
        esac
        [ -n "$_z" ] || return 1
        if [ $(($(date +%s) + _z)) -gt "$deadline" ]; then
            say "$(what "$1"): HTTP $_http, $(cat "$w/r.msg"); a wait of $_z s goes past the deadline ($((deadline - $(date +%s))) s left): given up" >&2
            _late=1
            return 1
        fi
        say "$(what "$1"): HTTP $_http, $(cat "$w/r.msg"): again in $_z s" >&2
        sleep "$_z"
    done
}

# the snapshots of the release $1, newest first (their tags hold the time: <YYMMDDHHMM>,
# and <YYYYMMDD>-<HHMM> of those before 07.12.2026, both sorted by the time as YYMMDDHHMM).
# 10 releases a page: each release comes with all its files, and 100 a page took GitHub
# 10 s, its limit (run 45623903407, 25.11.2026: 5 times HTTP 504 with 56 releases; 10 a
# page: 1-4 s)
snapshots() {
    : > "$w/snaps"
    # those of the old name of the release too (azsupport-fbsd15-amd64-v3 of azsupport-fbsd15-amd64v3,
    # the names before 07.12.2026), in one list by their time; the snapshots of azsupport-fbsd15-amd64v<N>
    # (07.12-13.12.2026) and of azbsd-15-amd64v<N> (13.12-14.12.2026) are not those of
    # azbsd<major>.<minor>-amd64v<N>: they stay as they are
    case "$1" in *-amd64v[0-9]*) _o="${1%v*}-v${1##*v}" ;; *) _o="$1" ;; esac
    _p=1
    while [ "$_p" -le 200 ]; do
        gh_req "repos/$repo/releases?per_page=10&page=$_p" --jq '.[] | "\(.draft) \(.tag_name)"' > "$w/page" || return 1
        [ -s "$w/page" ] || break
        while read -r _d _t; do
            [ "$_d" = false ] || continue
            case "$_t" in
                "$1"-*) _k="${_t#"$1"-}" ;;
                "$_o"-*) _k="${_t#"$_o"-}" ;;
                *) continue ;;
            esac
            case "$_k" in
                [0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]) ;;
                [0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]) _k="${_k#??}"; _k="${_k%-*}${_k#*-}" ;;
                *) continue ;;
            esac
            echo "$_k $_t" >> "$w/snaps"
        done < "$w/page"
        _p=$((_p + 1))
    done
    LC_ALL=C sort -r "$w/snaps" | cut -d' ' -f2
}

# rel <tag> <name>: the release <tag> into $w/<name>.all, "<file> <digest> <size> <id>
# <state> <updated_at> <url>" a file of it, whatever its state (GitHub keeps a file whose
# upload failed, state "starter", under its name), and $w/<name>.have, those uploaded
# (digest "null" when GitHub gives none); _rid its id, _upu the url of its uploads, _pub
# when it was published. Status 1: no list (_http 404: no such release)
rel() {
    gh_req "repos/$repo/releases/tags/$1" --jq '"R \(.id) \(.upload_url) \(.published_at)",
        (.assets[] | "A \(.name) \(.digest) \(.size) \(.id) \(.state) \(.updated_at) \(.browser_download_url)")' > "$w/$2.rel" ||
        return 1
    _rid="$(awk '$1 == "R" { print $2; exit }' "$w/$2.rel")"
    _upu="$(awk '$1 == "R" { print $3; exit }' "$w/$2.rel" | sed 's/{.*//')"
    _pub="$(awk '$1 == "R" { print $4; exit }' "$w/$2.rel")"
    awk '$1 == "A" { print $2, $3, $4, $5, $6, $7, $8 }' "$w/$2.rel" > "$w/$2.all"
    awk '$5 == "uploaded"' "$w/$2.all" > "$w/$2.have"
    [ -n "$_rid" ]
}

# the files of the directory $1, "<name> sha256:<hex> <size>" a line
local_files() {
    for _f in "$1"/*; do
        [ -f "$_f" ] || continue
        echo "${_f##*/} sha256:$(sha256f "$_f") $(wc -c < "$_f" | tr -d ' ')"
    done
}

# the names of the files of the list $1 (local_files) that the list $2 (rel) lacks
# or has with another digest (the same size when it has no digest); by FILENAME, not
# NR == FNR, which an empty $2 (a release just made) would make true for $1 too
missing() {
    awk -v have="$2" 'FILENAME == have { d[$1] = $2; s[$1] = $3; next }
        !($1 in d) { print $1; next }
        d[$1] != "null" && d[$1] != "" && d[$1] != $2 { print $1; next }
        (d[$1] == "null" || d[$1] == "") && s[$1] != $3 { print $1 }' "$2" "$1"
}

# loud <title> <text>: an error of the run that is not missed: its annotation, the summary
# of the step and the report of the run (report.md of the workspace, when the workflow
# made one: the step "Report to azsupport/azsupport" sends it to the branch runs)
loud() {
    echo "::error title=snapshot::$1"
    _rep="${GITHUB_WORKSPACE:-.}/report.md"
    if [ -n "${GITHUB_STEP_SUMMARY:-}" ] && [ "$GITHUB_STEP_SUMMARY" != "$_rep" ]; then
        printf '\n### %s: the snapshot of the release, ERROR\n\n**%s**\n\n%s\n' "$repo" "$1" "$2" >> "$GITHUB_STEP_SUMMARY"
    fi
    if [ -f "$_rep" ]; then
        printf '\n### %s: the snapshot of the release, ERROR\n\n**%s**\n\n%s\n' "$repo" "$1" "$2" >> "$_rep"
    fi
}

# up <file> <name> <tag of the snapshot>: the file into the snapshot (release $_rid, its
# uploads at $_upu); a file of that name there (another digest, or an upload that failed,
# which holds the name: HTTP 422) away first. Status 0: it went up
up() {
    _uid="$(awk -v n="$2" '$1 == n { print $4; exit }' "$w/snap.all")"
    if [ -n "$_uid" ]; then
        gh_req "repos/$repo/releases/assets/$_uid" --method DELETE > /dev/null || [ "$_http" = 404 ] || return 1
    fi
    gh_req "$_upu" --method POST -f "name=$2" --input "$1" -H 'Content-Type: application/octet-stream' > /dev/null && return 0
    [ "$_http" = 422 ] || return 1
    rel "$3" snap || return 1
    _uid="$(awk -v n="$2" '$1 == n { print $4; exit }' "$w/snap.all")"
    [ -n "$_uid" ] || return 1
    gh_req "repos/$repo/releases/assets/$_uid" --method DELETE > /dev/null || [ "$_http" = 404 ] || return 1
    gh_req "$_upu" --method POST -f "name=$2" --input "$1" -H 'Content-Type: application/octet-stream' > /dev/null
}

# put <directory> <tag of the snapshot> <notes> <list>: the snapshot with every file of the
# list (local_files form), made when it is not there, each it lacks from the directory; a
# release of that tag with another catalog is not touched. The notes: a paragraph on one
# line (GitHub draws the notes of a release as a comment, a line break of the text is a
# break on the page), the copyright of aZsupport.com the last line. Status 0: the snapshot
# has them all; 1: not, $w/miss the files it lacks; 2: not touched
put() {
    _pcat="$(awk '$1 == "packagesite.pkg" { print $2 }' "$4")"
    awk '{ print $1 }' "$4" > "$w/miss"
    if rel "$2" snap; then
        _c="$(awk '$1 == "packagesite.pkg" { print $2 }' "$w/snap.have")"
        if [ -n "$_c" ] && [ "$_c" != null ] && [ "$_c" != "$_pcat" ]; then
            say "$2 is there already with another catalog: not touched"
            return 2
        fi
    elif [ "$_http" = 404 ]; then
        if ! gh_req "repos/$repo/releases" --method POST -f "tag_name=$2" -f "name=$2" -f target_commitish=main \
            -f make_latest=false -f "body=$(printf '%s\n\n%s' "$3" '© [aZBSD.com](https://azbsd.com), [aZsupport.com](https://azsupport.com)')" > /dev/null; then
            say "$2 was not made: HTTP $_http, $(cat "$w/r.msg")"
            rel "$2" snap || return 1
        fi
        rel "$2" snap || { say "no list of the files of $2: HTTP $_http, $(cat "$w/r.msg")"; return 1; }
    else
        say "no list of the files of $2: HTTP $_http, $(cat "$w/r.msg")"
        return 1
    fi
    _round=0
    while :; do
        missing "$4" "$w/snap.have" > "$w/miss"
        [ -s "$w/miss" ] || break
        _round=$((_round + 1))
        if [ "$_round" -gt 3 ] || [ "$_late" -eq 1 ]; then
            say "$2: $(lines "$w/miss") of its $(lines "$4") files not there: $(first5 "$w/miss")"
            return 1
        fi
        say "$2: $(lines "$w/miss") of its $(lines "$4") files to go up (round $_round of 3)"
        _k=0
        : > "$w/upped"
        while read -r _pn; do
            if [ ! -f "$1/$_pn" ]; then
                say "$_pn: not in $1"
                continue
            fi
            if up "$1/$_pn" "$_pn" "$2"; then
                echo "$_pn" >> "$w/upped"
            else
                say "$_pn did not go up: HTTP $_http, $(cat "$w/r.msg")"
                [ "$_late" -eq 0 ] || break
            fi
            _k=$((_k + 1))
            [ $((_k % 20)) -ne 0 ] || sleep 15
        done < "$w/miss"
        if ! rel "$2" snap; then
            say "no list of the files of $2: HTTP $_http, $(cat "$w/r.msg")"
            # what it lacks still: the files of the round but those that went up
            if [ -s "$w/upped" ]; then
                grep -v -x -F -f "$w/upped" "$w/miss" > "$w/miss.left" || :
                mv "$w/miss.left" "$w/miss"
            fi
            return 1
        fi
    done
    say "$2: $(lines "$4") files, $(awk '{ s += $3 } END { printf "%.0f", s / 1048576 }' "$4") MB, every one there: $server/$repo/releases/tag/$2"
}

# the rest of the notes of a snapshot: how a server takes it
howto() {
    echo "A server goes back to it with url \"$server/$repo/releases/download/$1\" in /usr/local/etc/pkg/repos/azbsd.conf, then pkg update -f -r azbsd and pkg upgrade -f -r azbsd (the packages of azbsd as they were in it); back to the release with its url again, pkg update -f -r azbsd, pkg upgrade -r azbsd (README.md, A server and the repository azbsd)."
}

# target <tag>: the release <tag> as it is ($w/cur.have; _cat and _ct its catalog and the
# time it went up) and its snapshot (_tgt; _tex 1 when it is there, $w/tgt.have its files),
# $w/need the files of the release it lacks. Status 0; 3: no release, or no catalog in it
# (nothing to keep); 1: no list, or a snapshot of that name with another catalog
target() {
    if ! rel "$1" cur; then
        if [ "$_http" = 404 ]; then say "no release $1 yet: nothing to keep"; return 3; fi
        say "no list of the files of $1: HTTP $_http, $(cat "$w/r.msg")"
        return 1
    fi
    _cat="$(awk '$1 == "packagesite.pkg" { print $2 }' "$w/cur.have")"
    _ct="$(awk '$1 == "packagesite.pkg" { print $6 }' "$w/cur.have")"
    [ -n "$_cat" ] || { say "$1 has no catalog (packagesite.pkg): nothing to keep"; return 3; }
    snapshots "$1" > "$w/list" || { say "no list of the releases: HTTP $_http, $(cat "$w/r.msg")"; return 1; }
    _last="$(head -n 1 "$w/list")"
    _tgt=""
    _tex=0
    : > "$w/tgt.have"
    if [ -n "$_last" ]; then
        rel "$_last" tgt || { say "no list of the files of $_last: HTTP $_http, $(cat "$w/r.msg")"; return 1; }
        _lc="$(awk '$1 == "packagesite.pkg" { print $2 }' "$w/tgt.have")"
        if [ -n "$_lc" ]; then
            if [ "$_lc" = "$_cat" ] && [ "$_cat" != null ]; then _tgt="$_last"; fi
        elif [ -z "$(missing "$w/tgt.have" "$w/cur.have")" ] &&
            awk -v a="$_pub" -v b="$_ct" 'BEGIN { exit !(a != "" && a != "null" && a >= b) }'; then
            # no catalog yet, only files of the release, made after its catalog went up
            _tgt="$_last"
        fi
        if [ -n "$_tgt" ]; then _tex=1; else : > "$w/tgt.have"; fi
    fi
    if [ -z "$_tgt" ]; then
        _s="$(printf '%s\n' "$_ct" | sed -n 's/^[0-9][0-9]\([0-9][0-9]\)-\([0-9][0-9]\)-\([0-9][0-9]\)T\([0-9][0-9]\):\([0-9][0-9]\).*/\1\2\3\4\5/p')"
        [ -n "$_s" ] || { say "no time of the catalog of $1 ($_ct)"; return 1; }
        _tgt="$1-$_s"
        if rel "$_tgt" tgt; then
            _tex=1
            _lc="$(awk '$1 == "packagesite.pkg" { print $2 }' "$w/tgt.have")"
            if [ -n "$_lc" ] && [ "$_lc" != null ] && [ "$_lc" != "$_cat" ]; then
                say "$_tgt is there already with another catalog: not touched"
                return 1
            fi
        elif [ "$_http" = 404 ]; then
            : > "$w/tgt.have"
        else
            say "no list of the files of $_tgt: HTTP $_http, $(cat "$w/r.msg")"
            return 1
        fi
    fi
    missing "$w/cur.have" "$w/tgt.have" > "$w/need"
    return 0
}

before() {
    deadline_set 3600
    target "$1"
    _r=$?
    [ "$_r" -ne 3 ] || return 0
    [ "$_r" -eq 0 ] || return 1
    if [ ! -s "$w/need" ]; then
        say "the repository of $1 is kept already: $_tgt, every one of its $(lines "$w/cur.have") files"
        return 0
    fi
    if [ "$_tex" -eq 1 ]; then
        say "$1 as it is ($(lines "$w/cur.have") files, its catalog of $_ct): $_tgt lacks $(lines "$w/need") of them, they go up from $1"
    else
        say "$1 as it is ($(lines "$w/cur.have") files, its catalog of $_ct) into $_tgt"
    fi
    mkdir -p "$w/old"
    awk 'FILENAME == ARGV[1] { n[$1] = 1; next } ($1 in n) { print $1, $7 }' "$w/need" "$w/cur.have" > "$w/urls"
    while read -r _n _u; do
        curl -fsSL --retry 5 --retry-all-errors --retry-delay 10 -o "$w/old/$_n" "$_u" < /dev/null ||
            { say "$_n did not download ($_u)"; return 1; }
    done < "$w/urls"
    local_files "$w/old" > "$w/got"
    missing "$w/got" "$w/cur.have" > "$w/bad"
    if [ -s "$w/bad" ]; then
        say "not as $1 gives them: $(first5 "$w/bad")"
        return 1
    fi
    put "$w/old" "$_tgt" "The repository of pkg of the release $1 as it was published at $_ct (the time its catalog went up), kept by run $run before it published the next one. $(howto "$_tgt")" "$w/cur.have"
    _r=$?
    [ "$_r" -ne 2 ] || return 1
    if [ "$_r" -ne 0 ]; then
        loud "$_tgt lacks $(lines "$w/miss") of the $(lines "$w/cur.have") files of $1 as it is: $1 not published" \
            "The snapshot $_tgt of the release $1 as it is lacks $(lines "$w/miss") of its $(lines "$w/cur.have") files after the waits for the limits of GitHub (the first: $(first5 "$w/miss")), so the publish would lose them: nothing is published. The next publish tops the snapshot up first; \`sh tools/release-snapshot.sh check $1\` says what it lacks."
        return 1
    fi
}

after() {
    [ -d "$1" ] || { say "no directory $1"; return 1; }
    deadline_set 1200
    _s="$2-$(date -u +%y%m%d%H%M)"
    local_files "$1" > "$w/local"
    [ -s "$w/local" ] || { say "no files in $1"; return 1; }
    put "$1" "$_s" "The repository of pkg of the release $2 as published at $(date -u '+%Y-%m-%d %H:%M') UTC by run $run (commit ${GITHUB_SHA:-?}). $(howto "$_s")" "$w/local"
    _r=$?
    if [ "$_r" -eq 2 ]; then
        loud "$_s is there already with another catalog: the repository just published is not kept" \
            "A release $_s with another catalog is there already, so the repository just published is not kept as a snapshot; the next publish of $2 keeps it first (tools/release-snapshot.sh before)."
        return 1
    fi
    if [ "$_r" -ne 0 ]; then
        loud "$_s lacks $(lines "$w/miss") of the $(lines "$w/local") files of the repository just published" \
            "The snapshot $_s of the release $2 lacks $(lines "$w/miss") of the $(lines "$w/local") files of the repository just published after the waits for the limits of GitHub (the first: $(first5 "$w/miss")). No server is to be switched to it until it has them all: the release $2 has every one, and the next publish of $2 tops the snapshot up before it publishes (tools/release-snapshot.sh before); \`sh tools/release-snapshot.sh check $2\` says what it lacks. The snapshots past the newest $3 stay until then."
        return 1
    fi
    prune "$2" "$3"
}

check() {
    deadline_set 0
    target "$1"
    _r=$?
    [ "$_r" -ne 3 ] || return 0
    [ "$_r" -eq 0 ] || return 1
    if [ "$_tex" -eq 0 ]; then
        say "$1 ($(lines "$w/cur.have") files, its catalog of $_ct): no snapshot of it; before makes $_tgt"
        return 1
    fi
    if [ -s "$w/need" ]; then
        say "$1 ($(lines "$w/cur.have") files, its catalog of $_ct): its snapshot $_tgt has $(lines "$w/tgt.have") files and lacks $(lines "$w/need"): $(first5 "$w/need")"
        return 1
    fi
    say "$1 ($(lines "$w/cur.have") files, its catalog of $_ct): its snapshot $_tgt has every one"
}

# away with the snapshots of $1 past the newest $2 (0: none); a failure here only says so
prune() {
    case "$2" in '' | *[!0-9]*) say "keep is not a number ($2): none away"; return 0 ;; esac
    [ "$2" -gt 0 ] || { say "every snapshot of $1 kept"; return 0; }
    snapshots "$1" > "$w/list" || { say "no list of the releases: none away"; return 0; }
    tail -n +"$(($2 + 1))" "$w/list" > "$w/away"
    if [ ! -s "$w/away" ]; then
        say "$(lines "$w/list") snapshots of $1, the newest $2 are kept: none away"
        return 0
    fi
    while read -r _ps; do
        _id="$(gh_req "repos/$repo/releases/tags/$_ps" --jq .id 2> /dev/null)" || _id=""
        if [ -n "$_id" ] && gh_req "repos/$repo/releases/$_id" --method DELETE > /dev/null; then
            if gh_req "repos/$repo/git/refs/tags/$_ps" --method DELETE > /dev/null 2>&1; then
                say "$_ps deleted (past the newest $2), its tag too"
            else
                say "$_ps deleted (past the newest $2); its tag stays"
            fi
        else
            say "$_ps not deleted"
        fi
    done < "$w/away"
    return 0
}

case "${1:-}" in
    before) [ $# -eq 2 ] || usage; before "$2" ;;
    after) [ $# -eq 4 ] || usage; after "$2" "$3" "$4" ;;
    check) [ $# -eq 2 ] || usage; check "$2" ;;
    *) usage ;;
esac
