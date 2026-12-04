#!/bin/sh
# tools/ubuntu/release-notes.sh <tag> <part> <file> - the notes of the release <tag> of this
# repository (azsupport-<system>-amd64-<level>, the workflow ubuntu.yml) with one part of them
# set to the text of <file>, the other parts kept: the builds of the workflow (FFmpeg and
# ImageMagick 7, Manticore Search) publish into the same releases, each its own part. The
# part ffmpeg is the text outside the marked parts (the notes of FFmpeg and ImageMagick 7,
# first, as they were before the others); each other part (manticore14...) the lines between
# "<!-- <part> -->" and "<!-- /<part> -->", after it, in the order they came; the copyright
# line of aZsupport.com once, at the end of the notes (each part may end with it). Read and
# written with the REST API of GitHub (gh api; GH_TOKEN, GH_REPO), then read again: a part
# that another build of the run wrote at the same moment is written again (5 tries).
#
# Exit status: 0 written, 1 not (the release or the API), 2 usage.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
[ $# -eq 3 ] && [ -f "$3" ] || { echo "usage: sh tools/ubuntu/release-notes.sh <tag> <part> <file>" >&2; exit 2; }
tag="$1" part="$2" file="$3"
case "$part" in *[!a-z0-9-]*|"") echo "release-notes: a part is [a-z0-9-]+, not $part" >&2; exit 2 ;; esac
[ -n "${GH_REPO:-}" ] || { echo "release-notes: no GH_REPO" >&2; exit 2; }
w="$(mktemp -d "${RUNNER_TEMP:-/tmp}/release-notes.XXXXXX")" || exit 1

copyright="© [aZsupport.com](https://azsupport.com)"
# compose <body> <part> <file>: the body with the part set to the file
compose() {
    awk -v part="$2" -v cr="$copyright" '
        $0 == cr { next }
        FILENAME == ARGV[1] {
            if (cur == "" && $0 ~ /^<!-- [a-z0-9-]+ -->$/) {
                cur = substr($0, 6, length($0) - 9)
                if (!(cur in seen)) { seen[cur] = 1; order[++np] = cur }
                text[cur] = ""
                next
            }
            if (cur != "" && $0 == "<!-- /" cur " -->") { cur = ""; next }
            if (cur != "") { text[cur] = text[cur] $0 "\n"; next }
            outside = outside $0 "\n"
            next
        }
        { mine = mine $0 "\n" }
        END {
            if (part == "ffmpeg") outside = mine
            else { if (!(part in seen)) order[++np] = part; text[part] = mine }
            sub(/\n+$/, "\n", outside)
            if (outside == "\n") outside = ""
            printf "%s", outside
            for (k = 1; k <= np; k++) {
                t = text[order[k]]; sub(/\n+$/, "\n", t); if (t == "\n") t = ""
                printf "%s<!-- %s -->\n%s<!-- /%s -->\n", (k > 1 || outside != "" ? "\n" : ""), order[k], t, order[k]
            }
            printf "\n%s\n", cr
        }' "$1" "$3"
}
# own <body> <part>: the part of the body (without the copyright line and the empty lines after it)
own() {
    grep -v -x -F "$copyright" "$1" > "$1.own"
    if [ "$2" = ffmpeg ]; then
        awk '$0 ~ /^<!-- [a-z0-9-]+ -->$/ { c = 1; next } c && $0 ~ /^<!-- \/[a-z0-9-]+ -->$/ { c = 0; next } !c' "$1.own"
    else
        awk -v p="$2" '$0 == "<!-- " p " -->" { c = 1; next } c && $0 == "<!-- /" p " -->" { c = 0; next } c' "$1.own"
    fi | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}'
}

tr -d '\r' < "$file" > "$w/mine"
i=0
while :; do
    i=$((i + 1))
    id="$(gh api "repos/$GH_REPO/releases/tags/$tag" --jq .id)" && [ -n "$id" ] ||
        { echo "release-notes: no release $tag in $GH_REPO"; exit 1; }
    gh api "repos/$GH_REPO/releases/$id" --jq '.body // ""' | tr -d '\r' > "$w/body" || exit 1
    compose "$w/body" "$part" "$w/mine" > "$w/new" || exit 1
    gh api -X PATCH "repos/$GH_REPO/releases/$id" -F "body=@$w/new" -f make_latest=false > /dev/null ||
        { echo "release-notes: PATCH of the release $tag failed"; exit 1; }
    sleep 3
    gh api "repos/$GH_REPO/releases/$id" --jq '.body // ""' | tr -d '\r' > "$w/check" || exit 1
    own "$w/check" "$part" > "$w/got"
    own "$w/mine" ffmpeg > "$w/want"
    if cmp -s "$w/got" "$w/want"; then
        echo "release-notes: $tag: the part $part written$([ "$i" -gt 1 ] && echo " (try $i)")"
        rm -rf "$w"
        exit 0
    fi
    [ "$i" -lt 5 ] || { echo "release-notes: $tag: the part $part is not in the notes after $i tries"; exit 1; }
    sleep $((i * 7))
done
