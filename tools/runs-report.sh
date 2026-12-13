#!/bin/sh
# runs-report.sh - commit the report of a run of this repository's workflows into
# the branch "runs" of the private repository azsupport/azsupport, so that it is
# read with git (git fetch origin runs) and not from the logs of the jobs through
# the API (azsupport/azsupport, tools/brief.py shows the latest ones). The same
# script as tools/runs-report.sh of azsupport/php-src, with the name of this
# repository before the name of the workflow in the path (ports-build/...), so that
# the reports of the two repositories do not mix, and the report of a part in the
# place of its progress (<part>-progress, tools/runs-progress.sh).
#
# Usage: sh tools/runs-report.sh <report.md> <part>
#   <report.md>  the job summary of the run (what the report scripts wrote)
#   <part>       the part of the run in the file name (x86-64-v3, x86-64-v2...)
# Environment:
#   RUNS_TOKEN   a fine-grained token with Contents read and write on
#                azsupport/azsupport (secret of this repository); without it the
#                report is not committed (a warning) and the run does not fail
#   RUNS_REMOTE  the repository to commit to instead (a path, for a test)
#   RUNS_INPUTS  the inputs of the run ("release=15.1 cputype=x86-64-v3 ...")
#   RUNS_STEPS   the outcomes of its steps ("build=success report=failure ...")
#   GITHUB_*     as GitHub Actions sets them
# The file: <repository>-<workflow>/<YYMMDD>/<run id>-<part>.md (repository: the
# name of this one, ports; workflow: the name of its file without .yml), a header
# (run, commit, inputs, steps, time) and the report.
# A failure here never fails the run: it ends in a warning.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
rep="${1:?usage: sh tools/runs-report.sh <report.md> <part>}"
part="${2:?usage: sh tools/runs-report.sh <report.md> <part>}"
remote="${RUNS_REMOTE:-}"
if [ -z "$remote" ]; then
    if [ -z "${RUNS_TOKEN:-}" ]; then
        echo "::warning title=runs report::RUNS_TOKEN is not set: the report is not committed to azsupport/azsupport (branch runs)"
        exit 0
    fi
    remote="https://x-access-token:${RUNS_TOKEN}@github.com/azsupport/azsupport.git"
fi
wf="${GITHUB_WORKFLOW_REF:-}"; wf="${wf%%@*}"; wf="${wf##*/}"; wf="${wf%.yml}"
# github-act-runner (our runners in the jails of our servers) does not set
# GITHUB_WORKFLOW_REF: the path of the workflow from the run in the API (the
# repository is public: no token)
if [ -z "$wf" ] && [ -n "${GITHUB_RUN_ID:-}" ] && [ -n "${GITHUB_REPOSITORY:-}" ]; then
    wf="$(curl -fsS -m 20 "${GITHUB_API_URL:-https://api.github.com}/repos/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID" 2> /dev/null |
        sed -n 's/^ *"path": *"\([^"]*\)".*/\1/p' | head -n 1)"
    wf="${wf%%@*}"; wf="${wf##*/}"; wf="${wf%.yml}"
fi
[ -n "$wf" ] || wf="run"
wf="$(printf '%s' "${GITHUB_REPOSITORY:-azsupport/ports}" | sed 's#.*/##')-$wf"
# the folder of the day: YYMMDD (UTC), as every dated name of azbsd since 07.12.2026
day="$(date -u +%y%m%d)"
run="${GITHUB_RUN_ID:-0}"
file="$wf/$day/$run-$part.md"
subject="$(git log -1 --format=%s 2>/dev/null)"
w="$(mktemp -d)"
trap 'rm -rf "$w"' EXIT
r="$w/r"
warn() { echo "::warning title=runs report::$*"; exit 0; }
hide() { sed 's#x-access-token:[^@]*@#x-access-token:***@#g'; }

# the branch runs holds every report and test result (2.9 GB, 321 000 files on 17.11.2026):
# a clone without blobs, with only the directories this report writes checked out, and
# time limits, so that a report never hangs (tools/runs-progress.sh had no progress
# written for an hour on 17.11.2026, a whole clone of runs every 13 minutes)
if timeout 600 git clone -q --depth 1 --filter=blob:none --no-checkout --branch runs --single-branch "$remote" "$r" 2>"$w/err"; then
    git -C "$r" sparse-checkout set --no-cone "/README.md" "/$wf/$day/" "/$wf/*/$run-*" 2>>"$w/err" &&
        timeout 600 git -C "$r" checkout -q runs 2>>"$w/err" ||
        warn "checkout of azsupport/azsupport (runs) failed: $(hide < "$w/err" | tail -n 2 | tr '\n' ' ')"
elif grep -q -i -E 'not found in upstream|Remote branch runs not found' "$w/err"; then
    # no branch runs yet: the first report starts it
    git init -q "$r" && git -C "$r" checkout -q --orphan runs && git -C "$r" remote add origin "$remote" ||
        warn "git init failed"
    printf '%s\n' "# Reports of the runs" "" \
        "One file per run and part: <workflow>/<date>/<run id>-<part>.md, written by tools/runs-report.sh of ${GITHUB_REPOSITORY:-azsupport/ports}." \
        > "$r/README.md"
else
    warn "clone of azsupport/azsupport (runs) failed: $(hide < "$w/err" | tail -n 2 | tr '\n' ' ')"
fi

mkdir -p "$r/$wf/$day"
# the report of a part takes the place of its progress (tools/runs-progress.sh of
# azsupport/ports), of whatever day it was written
case "$part" in
    *-progress) ;;
    *) find "$r/$wf" -name "$run-$part-progress.md" -exec rm -f {} + 2> /dev/null ;;
esac
{
    echo "# $wf — $part — $(date -u +%Y-%m-%d)"
    echo
    echo "- run: ${GITHUB_SERVER_URL:-https://github.com}/${GITHUB_REPOSITORY:-azsupport/ports}/actions/runs/$run (attempt ${GITHUB_RUN_ATTEMPT:-1})"
    echo "- commit: ${GITHUB_SHA:-?} $subject"
    echo "- inputs: ${RUNS_INPUTS:-}"
    echo "- steps: ${RUNS_STEPS:-}"
    echo "- written: $(date -u '+%Y-%m-%d %H:%M UTC')"
    echo
    if [ -s "$rep" ]; then cat "$rep"; else echo "(no report: $rep is empty or missing)"; fi
} > "$r/$file"
git -C "$r" add -A
git -C "$r" -c user.name='github-actions[bot]' -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
    commit -q -m "$wf $part: run $run" || warn "commit failed"

# the parts of a run push at the same time: on a refused push, rebase and again
i=0
while [ $i -lt 10 ]; do
    i=$((i + 1))
    if timeout 300 git -C "$r" push -q origin HEAD:runs 2>"$w/err"; then
        echo "runs report: $file"
        exit 0
    fi
    # a jitter, so that reports refused together do not try again together
    sleep $((i * 3 + $(od -An -N1 -tu1 /dev/urandom | tr -d ' ') % 7))
    # the rebase rewrites the commit: it needs the identity the commit was made with
    timeout 600 git -C "$r" -c user.name='github-actions[bot]' -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
        pull -q --rebase origin runs 2>>"$w/err" || true
done
warn "push to azsupport/azsupport (runs) failed: $(hide < "$w/err" | tail -n 3 | tr '\n' ' ')"
