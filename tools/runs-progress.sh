#!/bin/sh
# runs-progress.sh - the progress of a build that is running: GitHub gives the log of
# a job only when the job ends, so while the VM of build.yml builds, this reads the
# lines tools/build.sh writes there (results/progress.log: its screen lines with the
# time, the result of every port among them) every few minutes and commits a short
# progress report into the branch "runs" of azsupport/azsupport with
# tools/runs-report.sh: <repository>-<workflow>/<date>/<run id>-<part>-progress.md,
# next to the report of the run, which takes its place when the run ends
# (aZ, 11.11.2026: "а почему у тебя нет механизма прогресс сборки смотреть?").
#
# Usage: sh tools/runs-progress.sh <part> [<minutes>]   (in the background: nohup ... &)
#   <part>     the part of the run (x86-64-v3, x86-64-v2...)
#   <minutes>  how often (10); the first look after 4 minutes (the VM is up and the
#              queue with its stages is there by then)
# Environment: RUNS_TOKEN (tools/runs-report.sh), GITHUB_WORKSPACE (the tree, at the
# same path in the VM of vmactions), GITHUB_* as GitHub Actions sets them;
# RUNS_PROGRESS_SLEEP the seconds between two looks instead of <minutes> (a test);
# RUNS_LOCAL=1: tools/build.sh runs on this machine itself, no VM (build-jail.yml: the
# jail of a build server), so its files are read here and not by ssh.
# The VM: the first host of ~/.ssh/config that answers ssh (vmactions writes it for
# its VM, "freebsd"). It ends when the VM has given results/rc back to the runner,
# after 8 hours (23 with RUNS_LOCAL), or when the job ends (GitHub stops what a job
# left running). A
# failure here never touches the build: what it could not do goes into the progress
# report itself, or into its log on the runner.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
part="${1:?usage: sh tools/runs-progress.sh <part> [<minutes>]}"
every="${2:-10}"
ws="${GITHUB_WORKSPACE:-$(pwd)}"
cd "$ws" || exit 0
w="$(mktemp -d)"
trap 'rm -rf "$w"' EXIT
end=$(( $(date +%s) + 8 * 3600 ))
started="$(date -u '+%H:%M')"
vm=""
last=""
o="-o BatchMode=yes -o ConnectTimeout=20 -o ServerAliveInterval=15 -o ServerAliveCountMax=2"
where="the VM"
if [ -n "${RUNS_LOCAL:-}" ]; then vm=local; where="this machine"; fi
# a job in a VM of vmactions runs up to 6 hours, one of build-jail.yml up to 23 (its
# timeout-minutes, 1380): a build of all the ports in a jail runs longer than 8 hours,
# and its report stopped at 8 then
if [ -n "${RUNS_LOCAL:-}" ]; then end=$(( $(date +%s) + 23 * 3600 )); fi
# on_vm <seconds> <command>: the command where tools/build.sh runs: in the VM by ssh, or
# here (RUNS_LOCAL)
on_vm() {
    _s="$1"; shift
    if [ -n "${RUNS_LOCAL:-}" ]; then
        timeout "$_s" sh -c "$1" < /dev/null
    else
        # shellcheck disable=SC2086
        timeout "$_s" ssh $o "$vm" "$1" < /dev/null
    fi
}

nap="${RUNS_PROGRESS_SLEEP:-240}"
while [ "$(date +%s)" -lt "$end" ]; do
    sleep "$nap"
    nap="${RUNS_PROGRESS_SLEEP:-$(( every * 60 ))}"
    # the VM gave its results back: the report of the run comes next
    [ -f results/rc ] && break
    if [ -z "$vm" ]; then
        for h in freebsd $(awk 'tolower($1) == "host" { print $2 }' "$HOME/.ssh/config" 2>/dev/null); do
            # shellcheck disable=SC2086
            if timeout 60 ssh $o "$h" true < /dev/null > /dev/null 2>&1; then vm="$h"; break; fi
        done
    fi
    {
        echo "## Progress of the build (tools/runs-progress.sh, every $every minutes)"
        echo
        echo "- the reporter since: $started UTC; now: $(date -u '+%H:%M') UTC"
        # the disk of the VM grows on that of the runner
        if [ -n "${RUNS_LOCAL:-}" ]; then
            echo "- disk: / $(df -h / 2>/dev/null | awk 'NR == 2 { print $4 " free of " $2 }'); work/ $(df -h work/ 2>/dev/null | awk 'NR == 2 { print $4 " free of " $2 }')"
        else
            echo "- disk: runner $(df -h / 2>/dev/null | awk 'NR == 2 { print $4 " free of " $2 }')$( [ -z "$vm" ] || echo "; VM $(on_vm 60 "df -h / | tail -n 1" 2>/dev/null | awk '{ print $4 " free of " $2 }')")"
            # the memory of the runner (16 GB, 12 GB of them the VM) and the size of QEMU in
            # it: the VM stopped answering ssh in the tests of Dashboards 2.19 twice
            # (45085390886, 45130779702, 23.11.2026) with its own memory not short (Inact
            # 8 GB, Free 921M), so whether the runner is short of memory then
            echo "- memory of the runner: $(free -m 2>/dev/null | awk '/^Mem:/ { printf "%sM used, %sM available of %sM", $3, $7, $2 } /^Swap:/ { printf "; swap %sM used of %sM", $3, $2 }')$(ps -C qemu-system-x86_64 -o rss= 2>/dev/null | awk '{ s += $1 } END { if (s) printf "; QEMU %dM", s / 1024 }')"
        fi
        # the memory of the VM, or of this machine (RUNS_LOCAL; top: the lines Mem and
        # Swap), and the tests of azbsd (results/tests, tools/test-programs.sh): the
        # files written last, their names and times only, so that a test that stops the
        # VM is named (run 44926907394: the VM stopped answering ssh in the tests, which
        # say nothing until their end)
        if [ -n "$vm" ]; then
            on_vm 60 "top -b -d 1 0 2>/dev/null | grep -E '^(Mem|Swap):'; echo ====; cd '$ws/results/tests' 2>/dev/null && ls -t | head -n 3 | while IFS= read -r f; do printf '%s %s\\n' \"\$(stat -f %Sm -t %H:%M \"\$f\")\" \"\$f\"; done" \
                > "$w/mt" 2> /dev/null || :
            awk -v w="$where" '/^====$/ { exit } { print "- memory of " w ": " $0 }' "$w/mt"
            tl="$(awk 'f { printf "%s%s (%s)", (n++ ? ", " : ""), $2, $1 } /^====$/ { f = 1 }' "$w/mt")"
            [ -z "$tl" ] || echo "- the tests, the files of results/tests written last (UTC): $tl"
        fi
        # tools/runs-save.sh: the packages built, saved while the VM builds
        st="${AZBSD_RUNS_STATE:-/tmp/azbsd-runs}"
        if [ -d "$st/runs-save/saved" ]; then
            echo "- saved as they were built (tools/runs-save.sh, the draft release $(cat "$st/runs-save.tag" 2>/dev/null)): $(ls "$st/runs-save/saved" | wc -l | tr -d ' ') packages"
        fi
        if [ -z "$vm" ]; then
            echo "- the VM does not answer ssh yet (hosts: freebsd $(awk 'tolower($1) == "host" { printf "%s ", $2 }' "$HOME/.ssh/config" 2>/dev/null))"
        else
            # shellcheck disable=SC2086
            if on_vm 180 "cat '$ws/results/queue.txt' 2>/dev/null | wc -l; echo ====; cat '$ws/results/progress.log' 2>/dev/null || :" \
                > "$w/vm" 2> "$w/err"; then
                total="$(sed -n 1p "$w/vm" | tr -d ' ')"
                sed '1,/^====$/d' "$w/vm" > "$w/log"
                # the result lines of tools/build.sh: "[build HH:MM:SS] <origin>: OK|FAIL|SKIP|PLAN ..."
                grep -E '^\[build [0-9:]+\] [^ ]+: (OK|FAIL|SKIP|PLAN) ' "$w/log" > "$w/done" || :
                nd="$(wc -l < "$w/done" | tr -d ' ')"
                nok="$(grep -c ': OK ' "$w/done")"
                nfail="$(grep -c ': FAIL ' "$w/done")"
                nkept="$(grep -c 'in the repository already' "$w/done")"
                nplan="$(grep -c ': PLAN ' "$w/done")"
                nskip=$(( nd - nok - nfail - nkept - nplan ))
                echo "- ports: $nd of ${total:-?} done: built $nok, kept from the repository $nkept, failed $nfail, not built $nskip$( [ "$nplan" = 0 ] || echo ", to be built (the plan) $nplan")"
                st="$(grep -E '^\[build [0-9:]+\] stage [0-9]+ of [0-9]+:' "$w/log" | tail -n 1 | sed 's/^\[build [0-9:]*\] //')"
                [ -z "$st" ] || echo "- now: $st (results/stages.txt)"
                # building now: started ("<origin>: make package (logs/...)", whatever
                # AZBSD_JOBS: its chroot, its dependencies there, its build) and with no
                # result line yet
                grep -E '^\[build [0-9:]+\] [^ ]+: make package \(logs/' "$w/log" | awk '{ sub(":$", "", $3); print $3, substr($2, 1, 5) }' > "$w/run" || :
                now=""; nowo=""
                while read -r po pt; do
                    grep -qE "^\[build [0-9:]+\] $po: (OK|FAIL|SKIP|PLAN) " "$w/done" || { now="$now $po (since $pt)"; nowo="$nowo $po"; }
                done < "$w/run"
                echo "- building now:${now:- -}"
                if [ "$nfail" != 0 ]; then
                    echo "- failed:"
                    grep ': FAIL ' "$w/done" | cut -c 1-300 | sed 's/^/  - /'
                fi
                echo
                echo "The last lines of tools/build.sh in $where (results/progress.log):"
                echo
                tail -n 15 "$w/log" | cut -c 1-300 | sed 's/^/    /'
                # the log of each port building now, its length and last line (the
                # key of tools/build.sh: / and @ as _): a long build (azbsd, node24) adds
                # no line to progress.log for an hour, this shows how it goes, and
                # the report changes with it, so it is committed every time
                if [ -n "$nowo" ]; then
                    echo
                    echo "The logs of the ports building now (results/logs, lines and the last one):"
                    echo
                    for po in $nowo; do
                        key="$(printf '%s' "$po" | tr '/@' '__')"
                        lf="$ws/results/logs/$key.log"
                        # shellcheck disable=SC2086
                        on_vm 120 "wc -l < '$lf' 2>/dev/null; tail -n 1 '$lf' 2>/dev/null" > "$w/plog" 2> /dev/null || :
                        n="$(sed -n 1p "$w/plog" | tr -d ' ')"
                        # how the log grows (aZ, 12.11.2026: a build that is stuck must show
                        # at once, not after hours): the lines since the last report, and
                        # how long the log has not grown; 30 minutes without a line is named
                        grow=""; stall=""
                        case "$n" in
                            ''|*[!0-9]*) ;;
                            *)
                                prev=""; since=""
                                [ -f "$w/lines.$key" ] && read -r prev since < "$w/lines.$key"
                                t="$(date -u '+%s')"
                                case "$prev" in
                                    ''|*[!0-9]*) since="$t" ;;
                                    *) grow=", +$(( n - prev )) since the last report"
                                       [ "$n" = "$prev" ] || since="$t" ;;
                                esac
                                echo "$n ${since:-$t}" > "$w/lines.$key"
                                idle=$(( (t - ${since:-$t}) / 60 ))
                                [ "$idle" -lt 30 ] || stall="; NO NEW LINE FOR $idle MINUTES: stuck?"
                                ;;
                        esac
                        echo "    $po: $n lines$grow$stall; $(sed -n 2p "$w/plog" | cut -c 1-200)"
                    done
                fi
            else
                echo "- ssh $vm failed: $(tail -n 1 "$w/err" | cut -c 1-200)"
            fi
        fi
    } > "$w/progress.md"
    # committed when it says something new (not for the time alone)
    cur="$(grep -v '^- the reporter since' "$w/progress.md" | cksum)"
    if [ "$cur" != "$last" ]; then
        sh tools/runs-report.sh "$w/progress.md" "$part-progress" && last="$cur"
    fi
done
