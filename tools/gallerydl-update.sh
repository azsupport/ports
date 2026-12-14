#!/bin/sh
# gallerydl-update.sh - www/gallery-dl at the latest release of gallery-dl (aZ, 04.12.2026:
# the version of upstream, not that of the official port, as www/yt-dlp with
# tools/ytdlp-update.sh): the exception for gallery-dl to the rule of this tree, the
# versions of the official ports tree. The workflow gallery-dl-update.yml runs it on main
# every 6 hours:
#
# 1. The latest release of mikf/gallery-dl (releases/latest of the API of GitHub: not a
#    draft, not a pre-release; the tag v<version>) against DISTVERSION of www/gallery-dl.
#    The releases of GitHub mirror those of codeberg.org/mikf/gallery-dl, the home of
#    gallery-dl, without their files: a version on PyPI newer than that release for more
#    than a day is a warning (the mirror may have stopped).
# 2. A newer one: its sdist of PyPI, gallery_dl-<version>.tar.gz (the distfile of the
#    port), with the SHA-256 and the size the JSON of PyPI gives for that version (the
#    only digest upstream publishes), checked after the download; not a yanked one. In
#    it: its version (gallery_dl/version.py), the build backend of setuptools
#    (pyproject.toml: the BUILD_DEPENDS of the port), LICENSE, what the post-patch of
#    the port edits ("/etc/gallery-dl.conf" of gallery_dl/config.py, /etc in the manual
#    pages data/man/gallery-dl.*; another file of the program with /etc is a warning),
#    and the dependencies it declares (requires_dist of the JSON) against the
#    RUN_DEPENDS of the port. What the port cannot build or run with stops the update:
#    no commit, the report shows why. DISTVERSION and distinfo (TIMESTAMP, SHA256, SIZE).
# 3. The port checked with make -V (tools/check-tree-ci.sh), then one commit of aZ and a
#    push to main (a refused push: again on top of the new main, 5 times).
# 4. The build, when the releases azbsd-<major>-amd64v3 and -amd64v2 do not have the
#    gallery-dl of the tree: build-jail.yml of main for www/gallery-dl, both levels, on
#    the first free build runner of our jails (runner any), publish with publish_only
#    www/gallery-dl (the release takes the new package only when nothing else of the
#    repository of the run differs from it; else it goes out with the next publish of
#    aZ: the cache of the run keeps it). Not while a run of build-jail.yml of main is
#    queued or running (a new run in its concurrency group would cancel a pending one;
#    the next check starts it), not again after a run it started after the last change
#    of the port runs or succeeded, nor after 3 of them failed. Its runs are the runs of
#    github-actions[bot] created while a run of gallery-dl-update.yml went: the runs
#    yt-dlp-update.yml starts and the next runs build-jail.yml starts itself are of
#    that bot too.
#
# Usage: sh tools/gallerydl-update.sh [--dry-run] [--pretend <version>]
#   --dry-run          the update with its checks, the diff of its commit and the build
#                      it would start: nothing pushed or started
#   --pretend <v>      a test, with --dry-run: www/gallery-dl taken as at <v> (DISTVERSION
#                      and the paths of distinfo set to <v> first, in this checkout
#                      only), so that the latest release is an update
# Outside a run of main (GITHUB_REF) it is always a dry run. For our runner azlight (a
# FreeBSD jail) and a Linux one alike: sh, gh, curl, git, tar and the base utilities (no
# jq, no python).
# Environment: GH_TOKEN (gh, the API of GitHub), GITHUB_REPOSITORY, GITHUB_REF,
#   GITHUB_OUTPUT (changed: a commit pushed to main; notable: something to report),
#   GITHUB_STEP_SUMMARY, GITHUB_SERVER_URL, GITHUB_RUN_ID; REPORT, the report
#   (markdown; default gallerydl-update.md of the tree);
#   GALLERYDL_TAG, a release to take in the place of the latest (v<version>: a test
#   where the API cannot read mikf/gallery-dl);
#   CHECK_TREE, the command that checks the tree in the place of tools/check-tree-ci.sh
#   (a test).
# Exit status: 0 done (an update, or nothing to do), 1 a failure (in the report), 2 a
# wrong call.
#
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
top="$(cd "$(dirname "$0")/.." && pwd)"
cd "$top" || exit 2
usage() { sed -n '/^# Usage/,/^# Outside/s/^# \{0,1\}//p' "$0" >&2; exit 2; }
dry=0; pretend=""
while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run) dry=1; shift ;;
        --pretend) [ $# -ge 2 ] || usage; pretend="$2"; shift 2 ;;
        -h|--help) usage ;;
        *) echo "gallerydl-update: unknown argument $1" >&2; usage ;;
    esac
done
if [ -n "$pretend" ] && [ "$dry" = 0 ]; then
    echo "gallerydl-update: --pretend only with --dry-run" >&2
    exit 2
fi
if [ -n "$pretend" ] && ! printf '%s\n' "$pretend" | grep -q -E '^[0-9]+(\.[0-9]+)+$'; then
    echo "gallerydl-update: --pretend takes a version (1.32.21), not $pretend" >&2
    exit 2
fi
port=www/gallery-dl
wf=gallery-dl-update.yml
repo="${GITHUB_REPOSITORY:-azsupport/ports}"
runurl="${GITHUB_SERVER_URL:-https://github.com}/$repo/actions/runs/${GITHUB_RUN_ID:-0}"
mainnote=""
if [ "${GITHUB_REF:-}" != refs/heads/main ] && [ "$dry" = 0 ]; then
    dry=1
    mainnote=" (not a run of main: ${GITHUB_REF:-no GITHUB_REF})"
fi
rep="${REPORT:-$top/gallerydl-update.md}"
w="$(mktemp -d "${TMPDIR:-/tmp}/gallerydl-update.XXXXXX")" || exit 2
trap 'rm -rf "$w"' EXIT
mkdir -p "$w/dl" "$w/src"
: > "$rep"
# the commits of the workflow are aZ's, as those of sync.sh of azsupport/php-src
GIT_AUTHOR_NAME=aZ; GIT_AUTHOR_EMAIL=github@azsupport.com
GIT_COMMITTER_NAME=aZ; GIT_COMMITTER_EMAIL=github@azsupport.com
export GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL
start="$(git rev-parse HEAD)" || exit 2
# it commits (and a dry run resets the checkout to where it was): no changes of others
git diff --quiet HEAD -- || { echo "gallerydl-update: the checkout has changes not committed (git status)" >&2; exit 2; }
# changed: a commit pushed to main (the output of the step); committed: one made here
changed=0; committed=0; notable=0

say() { printf '[gallerydl-update] %s\n' "$*"; }
line() { printf '%s\n' "$*" >> "$rep"; }
finish() {
    if [ -n "${GITHUB_OUTPUT:-}" ]; then
        { echo "changed=$changed"; echo "notable=$notable"; } >> "$GITHUB_OUTPUT"
    fi
    [ -n "${GITHUB_STEP_SUMMARY:-}" ] && cat "$rep" >> "$GITHUB_STEP_SUMMARY"
    echo; cat "$rep"
    [ "$dry" = 1 ] && git reset -q --hard "$start"
    exit "$1"
}
fail() {
    line ""; line "**FAIL**: $*"
    echo "::error title=gallery-dl update::$*"
    notable=1
    finish 1
}
warn() {
    line "- **warning**: $*"
    echo "::warning title=gallery-dl update::$*"
    notable=1
}
# newer <a> <b>: version a (numbers and dots) is newer than b
newer() {
    awk -v a="$1" -v b="$2" 'BEGIN {
        na = split(a, x, "."); nb = split(b, y, "."); n = (na > nb) ? na : nb
        for (i = 1; i <= n; i++) if (x[i] + 0 != y[i] + 0) exit !(x[i] + 0 > y[i] + 0)
        exit 1
    }'
}
# mkvar <Makefile> <variable>: its value as written
mkvar() { sed -n "s/^$2=[[:space:]]*//p" "$1" | head -n 1; }
# setvar <Makefile> <variable> <value>
setvar() { sed "s/^\($2=[[:space:]]*\).*/\1$3/" "$1" > "$w/setvar" && cat "$w/setvar" > "$1"; }
sha256f() {
    if command -v sha256sum > /dev/null 2>&1; then sha256sum < "$1" | cut -c1-64; else sha256 -q "$1"; fi
}
re() { printf '%s' "$1" | sed 's/[.]/\\./g'; }
# get <url> <file>: the HTTP status of a GET, its body into <file>, retried on what fails on
# the way; 000 when nothing came (why: the last line of $w/curl.err)
get() {
    _c="$(curl -sS -L --retry 5 --retry-all-errors --retry-delay 10 -o "$2" -w '%{http_code}' "$1" 2> "$w/curl.err")" || _c=000
    echo "$_c"
}
# got <code> <url>: what a status of get says, for a report
got() {
    if [ "$1" = 000 ]; then echo "$2 not fetched: $(tail -n 1 "$w/curl.err")"; else echo "$2: HTTP $1"; fi
}
# pypi_file <json> <file name>: "<sha256>|<size>|<yanked>|<url>" of that sdist of the JSON of
# PyPI for a version (one line, the files in "urls": the digest that of "digests")
pypi_file() {
    awk -v fn="$2" '{ t = t $0 } END {
        i = index(t, "\"urls\":[")
        if (!i) exit 1
        s = substr(t, i + 8)
        j = index(s, "}],\"vulnerabilities\"")
        if (j) s = substr(s, 1, j)
        n = split(s, a, /\},\{"comment_text"/)
        for (k = 1; k <= n; k++) {
            o = a[k]
            if (!index(o, "\"filename\":\"" fn "\"") || !index(o, "\"packagetype\":\"sdist\"")) continue
            h = ""; z = ""; y = ""; u = ""
            if (match(o, /"digests":\{[^}]*\}/)) {
                d = substr(o, RSTART, RLENGTH)
                if (match(d, /"sha256":"[0-9a-f]+"/)) h = substr(d, RSTART + 10, RLENGTH - 11)
            }
            if (match(o, /"size":[0-9]+/)) z = substr(o, RSTART + 7, RLENGTH - 7)
            if (match(o, /"yanked":(true|false)/)) y = substr(o, RSTART + 9, RLENGTH - 9)
            if (match(o, /"url":"[^"]+"/)) u = substr(o, RSTART + 7, RLENGTH - 8)
            print h "|" z "|" y "|" u
            exit 0
        }
        exit 1
    }' "$1"
}
# pypi_requires <json>: the dependencies of the release (requires_dist), a line each
pypi_requires() {
    awk '{ t = t $0 } END {
        i = index(t, "\"requires_dist\":[")
        if (!i) exit
        s = substr(t, i + 17)
        if (substr(s, 1, 1) != "\"") exit
        j = index(s, "\"],"); if (!j) j = index(s, "\"]}")
        if (!j) exit
        s = substr(s, 2, j - 2)
        n = split(s, a, /","/)
        for (k = 1; k <= n; k++) { x = a[k]; gsub(/\\"/, "\"", x); print x }
    }' "$1"
}
# pypi_vulns <json>: the ids and aliases of the vulnerabilities PyPI lists for the release
pypi_vulns() {
    awk '{ t = t $0 } END {
        i = index(t, "\"vulnerabilities\":[")
        if (!i) exit
        s = substr(t, i + 19)
        while (match(s, /"(id|aliases)":(\["[^]]*\]|"[^"]*")/)) {
            x = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
            sub(/^"(id|aliases)":/, "", x); gsub(/[][]/, "", x); gsub(/"/, "", x); gsub(/,/, " ", x)
            printf "%s ", x
        }
    }' "$1" | tr -s ' ' '\n' | grep . | LC_ALL=C sort -u | tr '\n' ' ' | sed 's/ $//'
}
# epoch <YYYY-MM-DDTHH:MM:SS...>: the seconds of a time of UTC (the dates of PyPI and of the
# API of GitHub), without date(1), whose options differ on FreeBSD and Linux
epoch() {
    printf '%s\n' "$1" | awk -F'[-T:.Z]' '{
        y = $1 + 0; m = $2 + 0; d = $3 + 0
        if (m <= 2) { y--; m += 12 }
        era = int(y / 400); yoe = y - era * 400
        doe = yoe * 365 + int(yoe / 4) - int(yoe / 100) + int((153 * (m - 3) + 2) / 5) + d - 1
        print (era * 146097 + doe - 719468) * 86400 + $4 * 3600 + $5 * 60 + int($6)
    }'
}
# pyname <name>: a name of a Python package as PyPI compares them (PEP 503)
pyname() { printf '%s\n' "$1" | tr '[:upper:]' '[:lower:]' | sed -E 's/[-_.]+/-/g'; }
[ -f "$port/Makefile" ] || fail "no $port in this tree"
# the FreeBSD release of the builds: the default of build-jail.yml
release="$(awk '/^      release:$/ { r = 1 } r && /^ *default:/ { gsub(/[^0-9.]/, "", $2); print $2; exit }' .github/workflows/build-jail.yml)"
case "$release" in [0-9]*.[0-9]*) ;; *) fail "no default release in .github/workflows/build-jail.yml" ;; esac
line "## gallery-dl at the latest release of GitHub"
line ""
[ "$dry" = 1 ] && line "Dry run$mainnote: nothing pushed or started."
[ "$dry" = 1 ] && line ""

# --- 1. the port and the latest release ---------------------------------------------------
cur="$(mkvar "$port/Makefile" DISTVERSION)"
[ -n "$cur" ] || fail "no DISTVERSION in $port/Makefile"
if [ -n "$pretend" ]; then
    setvar "$port/Makefile" DISTVERSION "$pretend"
    sed "s#(gallery_dl-$(re "$cur")\.tar\.gz)#(gallery_dl-$pretend.tar.gz)#" "$port/distinfo" > "$w/di" && cat "$w/di" > "$port/distinfo"
    git commit -q -m "pretend: $port at $pretend (a test, never pushed)" -- "$port" || fail "the commit of --pretend failed"
    line "- pretend: $port taken as at $pretend (it is at $cur)"
    cur="$pretend"
fi
if [ -n "${GALLERYDL_TAG:-}" ]; then
    tag="$GALLERYDL_TAG"; draft=false; pre=false; published="?"
    line "- the release: $tag (GALLERYDL_TAG, not the API)"
else
    gh api repos/mikf/gallery-dl/releases/latest --jq '[.tag_name, (.draft | tostring), (.prerelease | tostring), (.published_at // "")] | join("|")' \
        > "$w/rel" 2> "$w/err" || fail "the latest release of mikf/gallery-dl: the API of GitHub failed ($(tail -n 1 "$w/err"))"
    IFS='|' read -r tag draft pre published < "$w/rel"
fi
printf '%s\n' "$tag" | grep -q -E '^v[0-9]+(\.[0-9]+)+$' ||
    fail "the latest release of mikf/gallery-dl has the tag \"$tag\", not a version (v<number>.<number>...)"
if [ "$draft" != false ] || [ "$pre" != false ]; then
    fail "the latest release $tag is a draft or a pre-release (draft $draft, prerelease $pre)"
fi
v="${tag#v}"
say "$port: $cur; the latest release: $tag ($published)"
# the mirror of GitHub against PyPI: its latest version (info.version of the JSON of the
# project) and when its files came (upload_time_iso_8601 of its "urls"); the release of
# GitHub comes after that of codeberg.org and PyPI (1.32.22: 10 minutes), so a warning only
# a day after
code="$(get https://pypi.org/pypi/gallery-dl/json "$w/project.json")"
if [ "$code" = 200 ]; then
    pv="$(grep -o '"version":"[^"]*"' "$w/project.json" | head -n 1 | sed 's/^"version":"//; s/"$//')"
    if [ -n "$pv" ] && printf '%s\n' "$pv" | grep -q -E '^[0-9]+(\.[0-9]+)+$' && newer "$pv" "$v"; then
        pt="$(sed 's/.*"urls":\[//' "$w/project.json" | grep -o '"upload_time_iso_8601":"[^"]*"' | head -n 1 | sed 's/^[^:]*:"//; s/"$//')"
        age=""
        case "$pt" in [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T*) age=$(( $(date +%s) - $(epoch "$pt") )) ;; esac
        if [ -n "$age" ] && [ "$age" -lt 86400 ]; then
            line "- PyPI has gallery-dl $pv since $pt, newer than the latest release of github.com/mikf/gallery-dl ($tag): its release on GitHub comes after (a warning a day after)"
        else
            warn "PyPI has gallery-dl $pv${pt:+ since $pt}, newer than the latest release of github.com/mikf/gallery-dl ($tag): the releases of GitHub may no longer follow those of codeberg.org/mikf/gallery-dl"
        fi
    fi
else
    warn "the JSON of PyPI for gallery-dl, $(got "$code" https://pypi.org/pypi/gallery-dl/json): its latest version against the release of GitHub not seen"
fi

# --- 4. the build (also when nothing is new: one that could not start before) --------------
# build_check: whether build-jail.yml of main has to build the gallery-dl of the tree, and start it
build_check() {
    bv="$(mkvar "$port/Makefile" DISTVERSION)"
    major="${release%%.*}"
    if [ "$committed" = 0 ]; then
        miss=""
        for lv in v3 v2; do
            t="azbsd$release-amd64$lv"
            if ! gh api "repos/$repo/releases/tags/$t" --jq '.assets[].name' > "$w/assets" 2> "$w/err"; then
                if grep -q 'HTTP 404' "$w/err"; then
                    line "- the build: no release $t yet (its first publish is aZ's): no build"
                    return 0
                fi
                warn "the files of the release $t: the API failed ($(tail -n 1 "$w/err")): no build now"
                return 0
            fi
            grep -q -E "^gallery-dl-$(re "$bv")(_[0-9]+)?\.pkg\$" "$w/assets" || miss="$miss gallery-dl-$bv ($t)"
        done
        if [ -z "$miss" ]; then
            line "- the build: none needed, the releases azbsd$release-amd64v3 and -amd64v2 have gallery-dl $bv"
            return 0
        fi
        notable=1
        since="$(git log -1 --format=%ct -- "$port")"
        line "- not published:$miss"
    else
        since="$(date +%s)"
    fi
    # the runs of build-jail.yml of main: id|status|conclusion|created (s)|actor
    gh api "repos/$repo/actions/workflows/build-jail.yml/runs?branch=main&per_page=50" --jq '.workflow_runs[] |
        [(.id | tostring), .status, (.conclusion // ""), (.created_at | fromdateiso8601 | tostring),
         (.triggering_actor.login // .actor.login // "")] | join("|")' > "$w/runs" 2> "$w/err" ||
        { warn "the runs of build-jail.yml: the API failed ($(tail -n 1 "$w/err")): no build now, the next check"; return 0; }
    # the runs of this workflow on main: created (s)|ended (s; empty while it goes)
    if ! gh api "repos/$repo/actions/workflows/$wf/runs?branch=main&per_page=100" --jq '.workflow_runs[] |
        [(.created_at | fromdateiso8601 | tostring), (if .status == "completed" then (.updated_at | fromdateiso8601 | tostring) else "" end)] | join("|")' \
        > "$w/own" 2> "$w/err"; then
        grep -q 'HTTP 404' "$w/err" ||
            { warn "the runs of $wf: the API failed ($(tail -n 1 "$w/err")): no build now, the next check"; return 0; }
        # not on main yet (a test of a branch): none
        : > "$w/own"
    fi
    busy="$(awk -F'|' '$2 != "completed" { print $1 " (" $2 ")"; exit }' "$w/runs")"
    # its runs: those of the bot after the last change of the port, created while a run of
    # this workflow went (to its end and 2 minutes more)
    mine="$(awk -F'|' -v s="$since" -v now="$(date +%s)" '
        FILENAME == ARGV[1] { n++; b[n] = $1; e[n] = ($2 == "" ? now : $2) + 120; next }
        $5 == "github-actions[bot]" && $4 >= s { for (i = 1; i <= n; i++) if ($4 >= b[i] && $4 <= e[i]) { print; next } }' "$w/own" "$w/runs")"
    ok="$(printf '%s\n' "$mine" | awk -F'|' '$2 == "completed" && $3 == "success" { print $1; exit }')"
    nmine="$(printf '%s\n' "$mine" | grep -c '|')"
    burl="${GITHUB_SERVER_URL:-https://github.com}/$repo/actions/runs"
    wurl="${GITHUB_SERVER_URL:-https://github.com}/$repo/actions/workflows/build-jail.yml?query=branch%3Amain"
    if [ -n "$ok" ]; then
        line "- the build: run $burl/$ok, started by this workflow after the last change of the port, succeeded: what it did not publish (publish_only) goes out with the next publish of aZ"
        return 0
    fi
    if [ -n "$busy" ]; then
        line "- the build: waits, build-jail.yml of main has the run $burl/${busy%% *} ${busy#* } (a new run would cancel a pending one): the next check starts it"
        notable=1
        return 0
    fi
    if [ "$nmine" -ge 3 ]; then
        warn "the build: $nmine runs of build-jail.yml started by this workflow after the last change of the port failed or were cancelled: not again (a hand is needed)"
        return 0
    fi
    notable=1
    set -- -f ref=main -f 'inputs[cputype]=both' -f 'inputs[runner]=any' -f "inputs[ports]=$port" -f 'inputs[publish]=true' -f "inputs[publish_only]=$port"
    if [ "$dry" = 1 ]; then
        line "- the build it would start: build-jail.yml of main, cputype both, ports $port, publish with publish_only \"$port\""
        return 0
    fi
    if gh api -X POST "repos/$repo/actions/workflows/build-jail.yml/dispatches" "$@" > "$w/err" 2>&1; then
        line "- the build: build-jail.yml of main started ($wurl), cputype both, ports $port, publish with publish_only \"$port\": published when nothing else differs from the releases"
    else
        warn "the build: build-jail.yml could not be started ($(tail -n 1 "$w/err")): the next check"
    fi
}

if [ "$v" = "$cur" ]; then
    line "- $port: $cur, the latest release of mikf/gallery-dl ($published): up to date"
    build_check
    finish 0
fi
if ! newer "$v" "$cur"; then
    warn "the latest release of mikf/gallery-dl, $tag, is older than $port ($cur): nothing done"
    finish 0
fi
notable=1
line "- $port: $cur; the latest release of mikf/gallery-dl: **$tag** ($published)"

# --- 2. the sdist of PyPI and what the port takes of it -----------------------------------
grep -q "^SHA256 (gallery_dl-$(re "$cur")\.tar\.gz) = " "$port/distinfo" ||
    fail "$port/distinfo has no line SHA256 (gallery_dl-$cur.tar.gz): not the layout this script writes"
fn="gallery_dl-$v.tar.gz"
code="$(get "https://pypi.org/pypi/gallery-dl/$v/json" "$w/release.json")"
case "$code" in
    200) ;;
    404) line "- PyPI has no release $v yet: the next check"; finish 0 ;;
    *) fail "the JSON of PyPI for gallery-dl $v, $(got "$code" "https://pypi.org/pypi/gallery-dl/$v/json")" ;;
esac
pf="$(pypi_file "$w/release.json" "$fn")" || fail "the JSON of PyPI for $v has no sdist $fn: the port takes that (MASTER_SITES PYPI)"
IFS='|' read -r psha psize pyanked purl <<EOF
$pf
EOF
printf '%s\n' "$psha" | grep -q -E '^[0-9a-f]{64}$' || fail "$fn: the JSON of PyPI gives no SHA-256 of it (\"$psha\")"
if [ -z "$psize" ] || [ -z "$purl" ]; then fail "$fn: the JSON of PyPI gives no size or URL of it"; fi
[ "$pyanked" = false ] || fail "$fn of PyPI is yanked (yanked: $pyanked): not taken"
code="$(get "$purl" "$w/dl/$fn")"
[ "$code" = 200 ] || fail "$fn of PyPI, $(got "$code" "$purl")"
sha="$(sha256f "$w/dl/$fn")"
size="$(wc -c < "$w/dl/$fn" | tr -d ' ')"
[ "$sha" = "$psha" ] || fail "$fn of PyPI: SHA-256 $sha, the JSON of PyPI gives $psha"
[ "$size" = "$psize" ] || fail "$fn of PyPI: $size bytes, the JSON of PyPI gives $psize"
line "- $fn of PyPI: $size bytes, SHA-256 $sha (as the JSON of PyPI for $v gives it)"
tar -xzf "$w/dl/$fn" -C "$w/src" 2> "$w/err" || fail "$fn does not unpack: $(tail -n 1 "$w/err")"
src="$w/src/gallery_dl-$v"
[ -d "$src" ] || fail "$fn has no gallery_dl-$v/ (the WRKSRC of the port)"
sv="$(sed -n 's/^__version__ = "\([^"]*\)".*/\1/p' "$src/gallery_dl/version.py" 2> /dev/null)"
[ "$sv" = "$v" ] || fail "$fn: gallery_dl/version.py has the version ${sv:-none}, not $v"
[ -f "$src/LICENSE" ] || fail "$fn has no LICENSE (LICENSE_FILE of the port)"
bb="$(sed -n 's/^build-backend *= *"\([^"]*\)".*/\1/p' "$src/pyproject.toml" 2> /dev/null)"
[ "$bb" = setuptools.build_meta ] ||
    fail "$fn: the build backend of pyproject.toml is ${bb:-none}, not setuptools.build_meta (the BUILD_DEPENDS of the port): the port needs a hand"
# the post-patch of the port: s,/etc,${PREFIX}&, in gallery_dl/config.py and data/man/gallery-dl.*
grep -q '"/etc/gallery-dl.conf"' "$src/gallery_dl/config.py" ||
    fail "$v: gallery_dl/config.py has no \"/etc/gallery-dl.conf\", which the post-patch of the port moves to the prefix: the port needs a hand"
man=""
for f in "$src"/data/man/gallery-dl.*; do
    [ -f "$f" ] || continue
    grep -q '/etc' "$f" || fail "$v: ${f#"$src"/} has no /etc for the post-patch of the port to edit: the port needs a hand"
    man="$man ${f#"$src"/}"
done
[ -n "$man" ] || fail "$v has no data/man/gallery-dl.*, which the post-patch of the port edits (the build fails without them): the port needs a hand"
other="$(grep -r -l '/etc' "$src/gallery_dl" 2> /dev/null | sed "s#^$src/##" | grep -v -x 'gallery_dl/config.py' | LC_ALL=C sort | tr '\n' ' ' | sed 's/ $//')"
line "- the post-patch: \"/etc/gallery-dl.conf\" in gallery_dl/config.py, /etc in$man"
[ -z "$other" ] || warn "$v: other files of the program name /etc, which the post-patch of the port does not edit: $other"
# the dependencies it declares, against the RUN_DEPENDS of the port (PYTHON_PKGNAMEPREFIX<name><version>)
pypi_requires "$w/release.json" > "$w/requires"
sed -n '/^RUN_DEPENDS=/,/[^\\]$/p' "$port/Makefile" | grep -o 'PYTHON_PKGNAMEPREFIX}[A-Za-z0-9_.-]*[<>=]*[0-9.]*' |
    sed 's/^PYTHON_PKGNAMEPREFIX}//' > "$w/rundeps"
# (one with a marker, on a platform or a version of Python, is not weighed here: a warning
# when the port has not got it)
need=""
while read -r r; do
    case "$r" in *extra*==*) continue ;; esac
    rn="$(printf '%s\n' "$r" | sed -E 's/^([A-Za-z0-9_.-]+).*/\1/')"
    rv="$(printf '%s\n' "$r" | sed -E 's/^[A-Za-z0-9_.-]+(\[[^]]*\])?[[:space:]]*//; s/[[:space:]]*;.*//; s/[[:space:]]//g')"
    need="$need \`$r\`"
    have=""
    while read -r d; do
        dn="$(printf '%s\n' "$d" | sed -E 's/[<>=].*//')"
        [ "$(pyname "$dn")" = "$(pyname "$rn")" ] && have="$d"
    done < "$w/rundeps"
    if [ -z "$have" ]; then
        case "$r" in
            *\;*) warn "$v needs $r on some systems (requires_dist of PyPI), which RUN_DEPENDS of the port has not" ;;
            *) fail "$v needs $r (requires_dist of PyPI), which RUN_DEPENDS of the port has not: the port needs a hand" ;;
        esac
        continue
    fi
    hv="$(printf '%s\n' "$have" | sed -E 's/^[A-Za-z0-9_.-]+//')"
    if [ -n "$rv" ] && [ "$rv" != "$hv" ]; then
        warn "$v needs $rn$rv, RUN_DEPENDS of the port says $have"
    fi
done < "$w/requires"
# shellcheck disable=SC2016
rdeps="$(sed 's/.*/`&`/' "$w/rundeps" | tr '\n' ' ' | sed 's/ $//')"
line "- the dependencies $v declares (requires_dist of PyPI, without the extras):${need:- none}; RUN_DEPENDS of the port: $rdeps"
vul="$(pypi_vulns "$w/release.json")"
[ -z "$vul" ] || warn "PyPI lists vulnerabilities of gallery-dl $v: $vul"
setvar "$port/Makefile" DISTVERSION "$v"
{
    echo "TIMESTAMP = $(date +%s)"
    echo "SHA256 ($fn) = $sha"
    echo "SIZE ($fn) = $size"
} > "$port/distinfo"

# --- 3. the check of the tree, the commit, the push ----------------------------------------
say "the check of the tree with make -V"
if [ -n "${CHECK_TREE:-}" ]; then
    sh -c "$CHECK_TREE" > "$w/check-tree.log" 2>&1
else
    sh tools/check-tree-ci.sh "$release" x86-64-v3 > "$w/check-tree.log" 2>&1
fi
rc=$?
# tools/check-tree-ci.sh writes its lines into check-tree.txt of the tree too: back as it is
# committed, so that a pull --rebase below finds no change
git checkout -q -- check-tree.txt 2> /dev/null
l="$(grep -E "^[A-Z]+ +$port:" "$w/check-tree.log")"
[ -n "$l" ] && line "- tools/check-tree.sh: $l"
if [ "$rc" != 0 ]; then
    line '```'
    grep -E 'FAIL|error' "$w/check-tree.log" | head -n 30 >> "$rep"
    tail -n 3 "$w/check-tree.log" >> "$rep"
    line '```'
    fail "the check of the tree failed (exit $rc): no commit"
fi
git add -A -- "$port" || fail "git add failed"
subj="$port: $v, the latest release of GitHub"
{
    # one paragraph, folded as a whole
    printf '%s' "The latest release of github.com/mikf/gallery-dl, $tag (published $published),"
    printf ' %s' "taken by $wf (tools/gallerydl-update.sh, run $runurl):" \
        "DISTVERSION and distinfo, $fn of PyPI of $size bytes with the SHA-256 the JSON of PyPI gives for $v." \
        "The post-patch edits \"/etc/gallery-dl.conf\" of gallery_dl/config.py and the manual pages as before." \
        "The dependencies it declares (requires_dist of PyPI, without the extras):${need:- none}."
    echo
} | fold -s -w 72 | sed 's/ *$//' > "$w/body"
{ echo "$subj"; echo; cat "$w/body"; } > "$w/msg"
git commit -q -F "$w/msg" || fail "git commit failed"
committed=1
line ""
line "The commit$( [ "$dry" = 1 ] && echo " it would push to main" ):"
line ""
line '```diff'
# shellcheck disable=SC2016
git show --format='commit %h, %an <%ae>%n%n%B' --stat -p HEAD | sed 's/^```/` ``/' >> "$rep"
line '```'
if [ "$dry" = 0 ]; then
    i=0
    while ! git push -q origin HEAD:main 2> "$w/push.err"; do
        i=$((i + 1))
        [ "$i" -lt 5 ] || fail "the push to main failed 5 times: $(tail -n 2 "$w/push.err" | tr '\n' ' ')"
        sleep $((i * 5))
        if ! git pull -q --rebase origin main 2>> "$w/push.err"; then
            git rebase --abort 2> /dev/null
            fail "main moved and the commit does not go on top of it: $(tail -n 2 "$w/push.err" | tr '\n' ' ')"
        fi
    done
    line ""
    line "Pushed to main: $(git rev-parse --short HEAD)."
    changed=1
fi
build_check
finish 0
