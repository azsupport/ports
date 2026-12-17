#!/bin/sh
# check-drafts.sh - the packages the checks of the branches built in the jails (build-jail.yml
# with the input ports, no publish), kept also as draft releases of this repository,
# chk-<level>-<branch>-<run>-<attempt>, each file a package of the repository of the check
# labelled with its azbsd_hash, so that a build on either build server takes the package of
# a port of the same azbsd_hash instead of building it again (tools/build.sh, take_check:
# the checks on this machine first, then these drafts). aZ, 17.12.2026 14:25, on the
# publish of x86-64-v3 of that day on the second server: it began to build again almost
# every port, whose packages of the same azbsd_hash the checks had built on the first one,
# and the repositories of the checks are on the server of each check only.
#
# Usage:
#   sh tools/check-drafts.sh scan <releases> <level> <out>
#       the files of the drafts of the checks of the level: <releases> has a line
#       "<draft> <id> <tag> <name>" a release (build-jail.yml, the step of the saved
#       packages); into <out> a line a file uploaded, "<asset id> <file> <azbsd_hash or ->
#       <branch> <run> <attempt> <tag> <size> <digest or -> <release id>"
#   sh tools/check-drafts.sh pick <scan> <out> [<branch>...]
#       the lines of <scan> with an azbsd_hash of the branches named (none: of every branch
#       but main) into <out>, for tools/build.sh (AZBSD_TAKE_DRAFTS)
#   sh tools/check-drafts.sh tidy <releases> <heads>
#       the drafts of the checks (every level) of the branches no longer on GitHub (<heads>:
#       the branches, a line each, as build-jail.yml names them): the time first seen so into
#       the name of the draft ("<tag> gone <epoch>"), the draft away 7 days after, as the
#       packages of the checks of a branch gone are kept in the jail (aZ, 12.12.2026 20:20)
#   sh tools/check-drafts.sh save <repo> <level> <branch> <run> <attempt> <scan> <release>
#       the packages the checks of the branch built (.az-runs of the repository of the
#       branch, tools/build.sh with AZBSD_RUN) that no draft of a check of the level (<scan>)
#       and not the release <release> has by name, into the draft of this run (made then),
#       each labelled with its azbsd_hash; the older builds of the same packages away from
#       the older drafts of the branch, a draft left empty too; its last line
#       "check drafts: ..." (results/checks.txt). It keeps AZBSD_DRAFTS_RESERVE (1500) requests
#       of the API of the hour for the publishes (asked before and every 100 files) and saves
#       at most AZBSD_DRAFTS_CAP (1000: a whole repository) packages a run, 20 then 15 s apart,
#       as the publish uploads them (the secondary limit of GitHub on new content: run
#       44949024609 of build.yml, 21.11.2026); the rest goes with the next check of the branch
#   sh tools/check-drafts.sh fetch <asset id> <file> [<size> [<digest>]]
#       a file of a draft (tools/build.sh), its size and sha256 compared with those of the
#       draft; "<bytes> <seconds>" on the standard output
#   sh tools/check-drafts.sh published <level> <repo> <scan>
#       after a publish of <repo>: away the files of the drafts of the checks of the level
#       (<scan>) whose package <repo> has in the same build or a newer one (pkg upgrades
#       only to a newer one: no build takes them any more), and the drafts left empty
# Environment: GITHUB_REPOSITORY; GH_TOKEN for gh api; the token of the files sent and
# fetched (uploads.github.com, the files of a draft) only in a file, never in the
# arguments of a process: AZBSD_DRAFTS_AUTH (a line "Authorization: Bearer <token>",
# tools/build.sh), else one made here from GH_TOKEN; AZBSD_RUNS_STATE (its files, default
# TMPDIR or /tmp). Exit status: 0, but for fetch (1: not fetched, why on stderr) and a usage
# error (2).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
cmd="${1:-}"
[ $# -gt 0 ] && shift
repo="${GITHUB_REPOSITORY:-}"
st="${AZBSD_RUNS_STATE:-${TMPDIR:-/tmp}}"
tools="$(cd "$(dirname "$0")" && pwd)"
keep=$((7 * 86400))
reserve="${AZBSD_DRAFTS_RESERVE:-1500}"
cap="${AZBSD_DRAFTS_CAP:-1000}"
usage() { echo "usage: sh tools/check-drafts.sh scan|pick|tidy|save|fetch|published ... (its head)" >&2; exit 2; }
[ -n "$repo" ] || { echo "check-drafts.sh: no GITHUB_REPOSITORY" >&2; exit 2; }
mkdir -p "$st" 2> /dev/null || :
w="$(mktemp -d "$st/check-drafts.XXXXXX")" || exit 2
auth=""
trap 'rm -rf "$w"' EXIT

sum256() { if command -v sha256 > /dev/null 2>&1; then sha256 -q "$1"; else sha256sum "$1" | cut -d ' ' -f 1; fi; }
mb() { awk -v b="$1" 'BEGIN { printf "%.1f MB", b / 1048576 }'; }
# the header of the token in a file (the token never in the arguments of a process)
auth_file() {
    if [ -n "${AZBSD_DRAFTS_AUTH:-}" ] && [ -r "$AZBSD_DRAFTS_AUTH" ]; then auth="$AZBSD_DRAFTS_AUTH"; return 0; fi
    [ -n "${GH_TOKEN:-}" ] || return 1
    auth="$w/auth"
    (umask 077 && printf 'Authorization: Bearer %s\n' "$GH_TOKEN" > "$auth")
}
# the stamp of the build of a package by the name of its file (<name>-<version>.pkg, the
# version ..._<YYMMDDHH>, a dot for the comma of an epoch: tools/build.sh), the name base
AWKF='function stamp(f,   v) { v = f; sub(/\.pkg$/, "", v)
        if (match(v, /_[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9](\.[0-9]+)?$/)) return substr(v, RSTART + 1, 8); return "" }
    function base(f,   v) { v = f; sub(/-[^-]*$/, "", v); return v }'
# drafts <releases> <level or ->: "<release id> <tag> <branch> <run> <attempt> <gone epoch or ->"
# of the drafts of the checks (of the level, or of any level). A draft edited without its
# tag_name has the tag untagged-<hex> from GitHub (tidy of run 50094130037, 17.12.2026): known
# then by its name, which begins with the tag
drafts() {
    awk -v lv="$2" '$1 == "true" {
        t = $3
        if (t ~ /^untagged-/ && $4 ~ /^chk-x86-64-v[0-9]+-/) t = $4
        p = (lv == "-") ? "" : "chk-" lv "-"
        if (p == "") { if (!match(t, /^chk-x86-64-v[0-9]+-/)) next; p = substr(t, 1, RLENGTH) }
        else if (index(t, p) != 1) next
        r = substr(t, length(p) + 1)
        if (!match(r, /-[0-9]+-[0-9]+$/)) next
        b = substr(r, 1, RSTART - 1); s = substr(r, RSTART + 1); split(s, x, "-")
        g = "-"; if ($(NF - 1) == "gone" && $NF ~ /^[0-9]+$/ && NF >= 6) g = $NF
        print $2, t, b, x[1], x[2], g }' "$1"
}
# assets_of <release id> <out>: "<id> <state> <size> <label or -> <digest or -> <name>" a file,
# every page; 2: no such release (away meanwhile)
assets_of() {
    : > "$2"
    _p=1
    while [ "$_p" -le 50 ]; do
        _t=1
        until gh api "repos/$repo/releases/$1/assets?per_page=100&page=$_p" \
            --jq '.[] | "\(.id) \(.state) \(.size) \((.label // "") | if . == "" then "-" else gsub(" "; "_") end) \(.digest // "-") \(.name)"' \
            < /dev/null > "$w/page" 2> "$w/err"; do
            grep -q '404' "$w/err" && return 2
            [ "$_t" -ge 5 ] && return 1
            _t=$((_t + 1)); sleep 20
        done
        [ -s "$w/page" ] || return 0
        cat "$w/page" >> "$2"
        _p=$((_p + 1))
    done
}
drop() { sh "$tools/release-drop.sh" "$1" "$2" < /dev/null > "$w/drop" 2>&1; }

case "$cmd" in
scan)
    [ $# -eq 3 ] || usage
    rel="$1"; lv="$2"; out="$3"
    : > "$out"
    drafts "$rel" "$lv" > "$w/drafts"
    nd=0
    while read -r id tag b r a g; do
        if ! assets_of "$id" "$w/assets"; then echo "$tag: no list of its files (away, or the API failed): not taken from"; continue; fi
        awk -v b="$b" -v r="$r" -v a="$a" -v t="$tag" -v id="$id" '$2 == "uploaded" { print $1, $6, (length($4) == 64 && $4 !~ /[^0-9a-f]/) ? $4 : "-", b, r, a, t, $3, $5, id }' \
            "$w/assets" >> "$out"
        nd=$((nd + 1))
    done < "$w/drafts"
    echo "the drafts of the checks of $lv on GitHub: $nd, $(grep -c . "$out" | tr -d ' ') packages$(awk '{ n[$4]++ } END { for (b in n) printf "%s %s (%d)", (k++ ? "," : ":"), b, n[b] }' "$out")"
    ;;
pick)
    [ $# -ge 2 ] || usage
    in="$1"; out="$2"; shift 2
    awk -v want=" $* " '$3 != "-" && ((want == "  ") ? $4 != "main" : index(want, " " $4 " ") > 0)' "$in" > "$out"
    ;;
tidy)
    [ $# -eq 2 ] || usage
    rel="$1"; heads="$2"
    if [ ! -s "$heads" ] || ! grep -qxF main "$heads"; then
        echo "the drafts of the checks: no list of the branches on GitHub, kept as they are"
        exit 0
    fi
    now="$(date +%s)"
    drafts "$rel" - > "$w/drafts"
    # the name of a draft changed with its tag_name too: GitHub gives a draft edited without it
    # the tag untagged-<hex> (drafts, above)
    while read -r id tag b r a g; do
        if grep -qxF -e "$b" "$heads"; then
            # the branch again (pushed anew after it was seen gone): its drafts stay
            if [ "$g" != - ]; then
                gh api -X PATCH "repos/$repo/releases/$id" -f tag_name="$tag" -f name="$tag" < /dev/null > /dev/null 2>&1 && echo "$tag: its branch $b is on GitHub again: kept"
            fi
            continue
        fi
        if [ "$g" = - ]; then
            if gh api -X PATCH "repos/$repo/releases/$id" -f tag_name="$tag" -f name="$tag gone $now" < /dev/null > /dev/null 2> "$w/err"; then
                echo "$tag: its branch $b is not on GitHub: kept 7 days from now"
            else
                echo "$tag: its branch $b is not on GitHub, the time not noted ($(tail -n 1 "$w/err")): the next job does it"
            fi
        elif [ $((now - g)) -gt "$keep" ]; then
            if drop "$id" "$tag"; then echo "$tag: away (its branch $b gone 7 days ago)"
            else echo "$tag: not away ($(tail -n 1 "$w/drop")): the next job tries again"; fi
        fi
    done < "$w/drafts"
    ;;
fetch)
    [ $# -ge 2 ] || usage
    aid="$1"; dst="$2"; size="${3:-}"; dig="${4:-}"
    auth_file || { echo "no token (AZBSD_DRAFTS_AUTH, GH_TOKEN)" >&2; exit 1; }
    mkdir -p "$(dirname "$dst")" || exit 1
    rm -f "$dst.part"
    if ! tm="$(curl -fsS -L --retry 3 --retry-all-errors --retry-delay 10 --max-time 3600 -H @"$auth" \
        -H 'Accept: application/octet-stream' -o "$dst.part" -w '%{time_total}' \
        "https://api.github.com/repos/$repo/releases/assets/$aid" 2> "$w/err")"; then
        echo "curl: $(tail -n 1 "$w/err")" >&2; rm -f "$dst.part"; exit 1
    fi
    by="$(wc -c < "$dst.part" | tr -d ' ')"
    if [ -n "$size" ] && [ "$size" != "$by" ]; then echo "$by bytes, the draft says $size" >&2; rm -f "$dst.part"; exit 1; fi
    case "$dig" in
        sha256:*) s="$(sum256 "$dst.part")"
            if [ "sha256:$s" != "$dig" ]; then echo "sha256 $s, the draft says ${dig#sha256:}" >&2; rm -f "$dst.part"; exit 1; fi ;;
    esac
    mv -f "$dst.part" "$dst" || exit 1
    echo "$by $tm"
    ;;
save)
    [ $# -eq 7 ] || usage
    rp="$1"; lv="$2"; b="$3"; run="$4"; att="$5"; scan="$6"; rtag="$7"
    tag="chk-$lv-$b-$run-$att"
    [ -f "$scan" ] || : > "$scan"
    if [ ! -s "$rp/.az-runs" ]; then echo "check drafts: nothing to save (no .az-runs in the repository of $b)"; exit 0; fi
    # the packages its checks built (not those it took from others), there now
    awk -v b="$b" '$2 == b && $1 ~ /\.pkg$/ { print $1 }' "$rp/.az-runs" | LC_ALL=C sort -u | while read -r f; do
        case "$f" in packagesite.pkg|data.pkg|digests.pkg|filesite.pkg) continue ;; esac
        [ -f "$rp/$f" ] && echo "$f"
    done > "$w/own"
    awk '{ print $2 }' "$scan" | LC_ALL=C sort -u > "$w/indrafts"
    : > "$w/inrel"
    if [ -s "$w/own" ] && rid="$(gh api "repos/$repo/releases/tags/$rtag" --jq .id 2> /dev/null)" && [ -n "$rid" ]; then
        assets_of "$rid" "$w/relassets" && awk '{ print $6 }' "$w/relassets" | LC_ALL=C sort -u > "$w/inrel"
    fi
    LC_ALL=C sort -u "$w/indrafts" "$w/inrel" > "$w/have"
    LC_ALL=C comm -23 "$w/own" "$w/have" > "$w/new"
    nown="$(grep -c . "$w/own" | tr -d ' ')"; nnew="$(grep -c . "$w/new" | tr -d ' ')"
    saved=0; bytes=0; secs=0; left=0; note=""
    # each with its azbsd_hash, the label of its file (none: not saved)
    : > "$w/tosave"
    while read -r f; do
        h="$(pkg query -F "$rp/$f" '%At %Av' < /dev/null 2> /dev/null | awk '$1 == "azbsd_hash" { print $2; exit }')"
        if [ -z "$h" ]; then echo "$f: no azbsd_hash: not saved"; continue; fi
        echo "$f $h" >> "$w/tosave"
    done < "$w/new"
    nsave="$(grep -c . "$w/tosave" | tr -d ' ')"
    if [ "$nsave" -gt 0 ]; then
        rem="$(gh api rate_limit --jq '.resources.core.remaining' 2> /dev/null)" || rem=""
        if [ -n "$rem" ] && [ "$rem" -lt "$reserve" ]; then
            echo "check drafts: not saved: $nsave packages of the checks of $b, $rem requests of the API of GitHub left this hour, $reserve kept for the publishes (the next check of the branch saves them)"
            exit 0
        fi
        auth_file || { echo "check drafts: not saved: no token"; exit 0; }
        body="$(printf '%s\n\n%s' "The packages the check of run $run (attempt $att, $lv, branch $b) built in a jail (build-jail.yml), each labelled with its azbsd_hash: a build of this level on either build server takes one instead of building its port (tools/build.sh, take_check; tools/check-drafts.sh). A file goes once a publish has its package or a newer build, the draft 7 days after the branch is gone from GitHub." '© [aZBSD.com](https://azbsd.com), [aZsupport.com](https://azsupport.com)')"
        if ! id="$(gh api -X POST "repos/$repo/releases" -f tag_name="$tag" -f name="$tag" -F draft=true -f body="$body" --jq .id 2> "$w/err")" || [ -z "$id" ]; then
            echo "check drafts: not saved: the draft $tag was not made ($(tail -n 1 "$w/err"))"
            exit 0
        fi
        i=0
        while read -r f h; do
            if [ "$saved" -ge "$cap" ]; then left=$((nsave - i)); break; fi
            if [ "$i" -gt 0 ] && [ $((i % 100)) -eq 0 ]; then
                rem="$(gh api rate_limit --jq '.resources.core.remaining' < /dev/null 2> /dev/null)" || rem=""
                if [ -n "$rem" ] && [ "$rem" -lt "$reserve" ]; then
                    left=$((nsave - i)); note="; the API of GitHub: $rem requests left this hour, $reserve kept for the publishes"
                    break
                fi
            fi
            i=$((i + 1))
            n="$(printf '%s' "$f" | sed 's/%/%25/g; s/+/%2B/g; s/,/%2C/g')"
            sz="$(wc -c < "$rp/$f" | tr -d ' ')"
            ok=""
            for t in 1 2 3; do
                if tm="$(curl -sS -f --max-time 3600 -X POST -T "$rp/$f" -H @"$auth" -H 'Accept: application/vnd.github+json' \
                    -H 'Content-Type: application/octet-stream' -H 'Expect:' -o "$w/up" -w '%{time_total}' \
                    "https://uploads.github.com/repos/$repo/releases/$id/assets?name=$n&label=$h" < /dev/null 2> "$w/err")"; then
                    ok=1; break
                fi
                echo "$f: the upload failed (try $t of 3): $(tail -n 1 "$w/err") $(head -c 200 "$w/up" 2> /dev/null)"
                # an upload cut short leaves a file of that name ("starter"): away, then again
                if assets_of "$id" "$w/mine"; then
                    awk -v f="$f" '$6 == f { print $1 }' "$w/mine" | while read -r x; do gh api -X DELETE "repos/$repo/releases/assets/$x" < /dev/null > /dev/null 2>&1; done
                fi
                sleep $((t * 30))
            done
            if [ -n "$ok" ]; then
                saved=$((saved + 1)); bytes=$((bytes + sz))
                secs="$(awk -v a="$secs" -v b="$tm" 'BEGIN { printf "%.2f", a + b }')"
                echo "saved: $f ($(mb "$sz"), ${tm} s, azbsd_hash $(printf '%s' "$h" | cut -c1-12))"
                [ $((saved % 20)) -ne 0 ] || sleep 15
            fi
        done < "$w/tosave"
        if [ "$saved" -eq 0 ]; then
            drop "$id" "$tag" || :
            note="; the draft $tag away (nothing in it)"
        fi
    fi
    # the older builds of the same packages in the older drafts of the branch: away, a draft
    # left empty too (by its list now: a file may have come since the scan)
    awk -v b="$b" -v t="$tag" '$4 == b && $7 != t' "$scan" > "$w/older"
    nold=0; ndr=0
    if [ -s "$w/older" ]; then
        awk "$AWKF"' FILENAME == ARGV[1] { s = stamp($1); n = base($1); if (s > m[n]) m[n] = s; next }
            { s = stamp($2); n = base($2); if (s != "" && (n in m) && m[n] > s) print $1, $10, $7 }' "$w/own" "$w/older" > "$w/away"
        while read -r x rid rt; do
            if gh api -X DELETE "repos/$repo/releases/assets/$x" < /dev/null > /dev/null 2>&1; then nold=$((nold + 1)); echo "$rid $rt" >> "$w/touched"; fi
        done < "$w/away"
        if [ -s "$w/touched" ]; then
            LC_ALL=C sort -u "$w/touched" | while read -r rid rt; do
                if [ "$(gh api "repos/$repo/releases/$rid/assets?per_page=1" --jq length < /dev/null 2> /dev/null)" = 0 ] && drop "$rid" "$rt"; then
                    echo "$rt: away (its packages have newer builds in the drafts of the branch)"
                fi
            done
        fi
    fi
    nup=$((nnew - saved - left))
    rate=""
    [ "$saved" -gt 0 ] && rate="$(awk -v b="$bytes" -v s="$secs" 'BEGIN { if (s > 0) printf ", %.1f MB/s", b / 1048576 / s }')"
    rest="$((nown - nnew)) in the drafts or the release already$( [ "$nup" -le 0 ] || echo ", $nup not saved")$( [ "$left" -le 0 ] || echo ", $left left for the next check (at most $cap a run)")$( [ "$nold" -le 0 ] || echo "; $nold older builds of the branch away from its drafts")$note"
    if [ "$nown" -eq 0 ]; then
        echo "check drafts: nothing to save: no package the checks of $b built is in its repository here (.az-runs)$( [ "$nold" -le 0 ] || echo "; $nold older builds of the branch away from its drafts")"
    elif [ "$saved" -gt 0 ]; then
        echo "check drafts: $saved of the $nown packages the checks of $b built here saved to the draft $tag ($(mb "$bytes") in $secs s$rate), $rest"
    else
        echo "check drafts: none of the $nown packages the checks of $b built here saved: $rest"
    fi
    ;;
published)
    [ $# -eq 3 ] || usage
    lv="$1"; rp="$2"; scan="$3"
    [ -s "$scan" ] || { echo "the drafts of the checks of $lv: none"; exit 0; }
    ls "$rp" | grep '\.pkg$' > "$w/repo"
    awk "$AWKF"' FILENAME == ARGV[1] { s = stamp($1); n = base($1); if (s != "" && s > m[n]) m[n] = s; next }
        { s = stamp($2); n = base($2); if (s != "" && (n in m) && m[n] >= s) print $1, $10, $7 }' "$w/repo" "$scan" > "$w/away"
    nf=0; nd=0; i=0
    while read -r x rid rt; do
        [ "$i" -lt 500 ] || break
        i=$((i + 1))
        if gh api -X DELETE "repos/$repo/releases/assets/$x" < /dev/null > /dev/null 2>&1; then nf=$((nf + 1)); echo "$rid $rt" >> "$w/touched"; fi
        [ $((i % 20)) -ne 0 ] || sleep 5
    done < "$w/away"
    if [ -s "$w/touched" ]; then
        LC_ALL=C sort -u "$w/touched" > "$w/t2"
        while read -r rid rt; do
            if [ "$(gh api "repos/$repo/releases/$rid/assets?per_page=1" --jq length < /dev/null 2> /dev/null)" = 0 ] && drop "$rid" "$rt"; then
                nd=$((nd + 1)); echo "$rt: away (the release has its packages, or newer builds)"
            fi
        done < "$w/t2"
    fi
    echo "the drafts of the checks of $lv: $nf of their $(grep -c . "$scan" | tr -d ' ') packages away (the release has them, or newer builds), $nd drafts away$( [ "$(grep -c . "$w/away" | tr -d ' ')" -le "$i" ] || echo "; the rest with the next publish (at most 500 a run)")"
    ;;
*) usage ;;
esac
exit 0
