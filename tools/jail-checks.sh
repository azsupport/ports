#!/bin/sh
# jail-checks.sh - the checks of the packages of a level in a jail of the build servers
# (the checks of PHP: tools/install-php.sh, tools/check-php.sh, tools/check-variants.sh;
# the tests of the programs: tools/test-programs.sh of the private azsupport/azsupport)
# when they do not go as the step "Build and check in the jail" of build-jail.yml has
# them, every test one after another in the job of the build (aZ, 03.12.2026 21:24: a run
# that built nothing spent 35 of its 57 minutes there):
# - in two parts at once (the input split_checks of build-jail.yml): the first here, in
#   the jail of the build, the second (the tests of the plan with part 2: those of
#   Elasticsearch, Kibana, OpenSearch and its Dashboards, half of the time) in a run of
#   checks-jail.yml this one starts on the second runner of the same server, a jail of
#   its own beside the jail of the build, with its own network stack: its own 127.0.0.1,
#   so that the tests keep their ports (aZ, 24.11.2026). The two meet in a directory of
#   the server both jails have, /var/azbuild/cache/checks/<run>-<attempt>-<level>: the
#   request of the build, the claim of the second runner (a directory: who makes it has
#   the part), its results and its "done". No claim by the time the first part is done
#   (and 90 seconds after the request): the build takes the second part itself, in a new
#   root, and cancels the run it started; so a second runner that is not there keeps no
#   run waiting. A claimed part that does not end in 45 minutes, or ends in an error of the
#   runner: the same. The publish of build-jail.yml comes after both, as after all the
#   checks before;
# - only the tests of the packages that are new against the published release and the
#   tests that changed (the input tests of build-jail.yml, "changed"): the plan of
#   tools/test-programs.sh --plan (its head says how a test is chosen) with the names of
#   the packages of the repository whose file the release has not with the same SHA-256
#   (what a publish would upload: every package of the release passed these tests when it
#   was published) and the state of the tests of the level (the branch runs of
#   azsupport/azsupport, ports-tests-state/<level>.txt: for each test the hash of its
#   files and the packages it last passed with, and the tests that failed last; written
#   by the runs of main here, never by a branch); the others get "test <name>: SKIP".
#   What only a run of every test finds, a package that did not change broken by a new
#   official package it needs, is for checks-jail.yml once a day;
# - or the tests named (tests "<name> <name>": a check of a branch; never published).
#
# Usage (as root in a jail of a build server, in the tree, the tests in tools/):
#   sh tools/jail-checks.sh build        the checks of a run of build-jail.yml, after
#                                        tools/build.sh (its results in results/)
#   sh tools/jail-checks.sh part         the second part of the checks of such a run
#                                        (checks-jail.yml with the input handoff)
#   sh tools/jail-checks.sh full         the checks of the repository of a level as it
#                                        is, no build (checks-jail.yml without handoff)
#   sh tools/jail-checks.sh plan         the plan of the tests alone, no test: which
#                                        would run for AZSUPPORT_TESTS on AZSUPPORT_REPO
#                                        (results/tests/select/plan.txt)
#   sh tools/jail-checks.sh release-list <tag>   the files of the release <tag> with
#                                        their SHA-256 into $AZSUPPORT_RUNS_STATE
#                                        (release-digests.txt, release-digests.ok)
#   sh tools/jail-checks.sh state-fetch  the state of the tests of the level into
#                                        $AZSUPPORT_RUNS_STATE/tests-ref.txt
#   sh tools/jail-checks.sh state-push   what this run found of the tests
#                                        ($AZSUPPORT_RUNS_STATE/tests-state-update.txt)
#                                        into the state of the level
# Environment:
#   AZSUPPORT_CPUTYPE      the level (x86-64-v3...)
#   AZSUPPORT_CR           the root of the checks, made here and torn down with what the
#                          tests left running in it
#   AZSUPPORT_WORLD        the world of the level (its directories read only in the root)
#   AZSUPPORT_W            the work directory of the build, in the root at its path (build)
#   AZSUPPORT_RUNS_STATE   the files of the job: tests-commit.txt and tests-files.txt (the
#                          commit and the files of the tests in tools/), tests-ref.txt
#                          (state-fetch), release-digests.txt with release-digests.ok
#                          ("<file> <digest>" of the release of the level, and that the
#                          list is whole)
#   AZSUPPORT_TESTS        all (default), changed, or names of tests
#   AZSUPPORT_SPLIT_CHECKS not empty: two parts at once (build)
#   AZSUPPORT_CHECK_RUNNER the label of the second runner (default: azcheck<N> for the
#                          runner azbuild<N> of this job: AZSUPPORT_RUNNER, its name)
#   AZSUPPORT_PHP_CHECKS, AZSUPPORT_TESTS_NONBLOCKING   the inputs of build-jail.yml
#   AZSUPPORT_HANDOFF      the directory of the two parts, <run>-<attempt>-<level> (part)
#   AZSUPPORT_REPO         the repository to check (full)
#   GH_TOKEN               the token of the run: the run of checks-jail.yml (build), the
#                          files of the release (release-list)
#   RUNS_TOKEN             the token of azsupport/azsupport (state-fetch, state-push)
#   RUNS_REMOTE            the repository state-push commits to instead (a path, for a test)
# The lines of the checks go to results/checks.txt as build-jail.yml writes them, the
# outputs of the tests to results/tests/ (private: only to azsupport/azsupport); this
# script prints nothing of a test but its name and outcome.
# Exit status: 0 every check passed (or its FAIL does not keep the publish), 1 not.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
top="$(cd "$(dirname "$0")/.." && pwd -P)"
cd "$top" || exit 2
ws="$top"
say() { printf '[jail-checks %s] %s\n' "$(date '+%H:%M:%S')" "$*"; }
cmd="${1:-}"
level="${AZSUPPORT_CPUTYPE:-}"
st="${AZSUPPORT_RUNS_STATE:-}"
CR="${AZSUPPORT_CR:-}"
hbase=/var/azbuild/cache/checks
state_dir=ports-tests-state
# the seconds the second runner has to claim its part after the request, and to end it
# after the claim (AZSUPPORT_CHECKS_GRACE, AZSUPPORT_CHECKS_LIMIT: others, for a test)
grace="${AZSUPPORT_CHECKS_GRACE:-90}"
part_limit="${AZSUPPORT_CHECKS_LIMIT:-2700}"

# --- the root of the checks: as the step "Build and check in the jail" of build-jail.yml
# makes it (the world of the level read only, a copy of /etc, /var of BSD.var.dist, an
# empty /usr/local, devfs, the cache of pkg, this tree, the work directory of the build
# and the repository at their paths)
cr_mounts() {
    mount -p | awk -v d="$CR" '$2 == d || index($2, d "/") == 1 { print length($2), $2 }' | sort -rn | cut -d ' ' -f 2-
}
cr_kill() {
    for _i in 1 2 3; do
        _p="$(procstat -f -a 2> /dev/null | awk -v d="$CR" '$3 == "root" && ($NF == d || index($NF, d "/") == 1) { print $1 }' | sort -u | tr '\n' ' ')"
        [ -n "$_p" ] || return 0
        # shellcheck disable=SC2086
        kill -9 $_p 2> /dev/null
        sleep 2
    done
}
cr_down() {
    [ -n "$CR" ] && [ -e "$CR" ] || return 0
    cr_kill
    for _m in $(cr_mounts); do umount "$_m" 2> /dev/null || umount -f "$_m" 2> /dev/null || echo "cannot unmount $_m"; done
    [ -z "$(cr_mounts)" ] || { echo "the root of the checks stays: still mounted there"; return 1; }
    chflags -R 0 "$CR" 2> /dev/null
    rm -rfx "$CR"
}
cr_mnt() { mkdir -p "$CR$2" && mount -t nullfs -o "$1" "$3" "$CR$2"; }
# cr_up: $repo_real is the repository, mounted read only at its path
cr_up() {
    cr_down || return 1
    mkdir -p "$CR" || return 1
    for _d in /bin /sbin /lib /libexec /usr/bin /usr/sbin /usr/lib /usr/lib32 /usr/libexec /usr/include /usr/share /usr/libdata; do
        [ -d "$AZSUPPORT_WORLD$_d" ] || continue
        cr_mnt ro "$_d" "$AZSUPPORT_WORLD$_d" || return 1
    done
    mkdir -p "$CR/etc" "$CR/tmp" "$CR/var" "$CR/root" "$CR/home" "$CR/usr/local" "$CR/dev" && chmod 1777 "$CR/tmp" || return 1
    (cd /etc && tar -cf - --exclude ./ssh .) | (cd "$CR/etc" && tar -xpf -) || return 1
    mtree -deU -f "$CR/etc/mtree/BSD.var.dist" -p "$CR/var" > /dev/null || return 1
    mount -t devfs devfs "$CR/dev" || return 1
    cr_mnt rw /var/cache/pkg /var/cache/pkg || return 1
    cr_mnt rw "$ws" "$ws" || return 1
    if [ -n "${AZSUPPORT_W:-}" ] && [ -d "$AZSUPPORT_W" ]; then
        cr_mnt rw "$AZSUPPORT_W" "$AZSUPPORT_W" || return 1
    fi
    cr_mnt ro "$repo_real" "$repo_real" || return 1
    chroot "$CR" /usr/sbin/service ldconfig start > /dev/null 2>&1
    return 0
}
cr_run() {
    chroot "$CR" /usr/bin/env -i HOME=/root USER=root LOGNAME=root SHELL=/bin/sh TERM=dumb \
        PATH=/sbin:/bin:/usr/sbin:/usr/bin:/usr/local/sbin:/usr/local/bin ASSUME_ALWAYS_YES=yes \
        /bin/sh -c "cd '$ws' && $1" < /dev/null
}
# leftovers <words of the part>: what the checks and the tests left running in their root
# (the children of a server they started and did not stop): listed with the private
# results of the tests, killed by cr_down
leftovers() {
    _lp="$(procstat -f -a 2> /dev/null | awk -v d="$CR" '$3 == "root" && ($NF == d || index($NF, d "/") == 1) { print $1 }' | sort -u | tr '\n' ' ')"
    if [ -n "$_lp" ]; then
        mkdir -p results/tests
        # shellcheck disable=SC2086
        ps -o pid,ppid,etime,command -p "$(echo $_lp | tr ' ' ',')" >> results/tests/leftovers.txt 2>&1
        # shellcheck disable=SC2086
        echo "leftovers$1: WARN $(echo $_lp | wc -w | tr -d ' ') processes of the checks and the tests still there after them (killed; leftovers.txt of the private results of the tests)" >> results/checks.txt
    else
        echo "leftovers$1: OK (no process of the checks and the tests after them)" >> results/checks.txt
    fi
}

# --- the checks of PHP, as build-jail.yml has them: php_checks <versions>; $core_check
# not empty: only of a version whose core the run built or kept (results/summary.txt)
php_checks() {
    # shellcheck disable=SC2086
    for v in $(printf '%s\n' $1 | grep -E '^[0-9]\.[0-9]$' | sort -u); do
        core="lang/php$(echo "$v" | tr -d .)"
        if [ ! -f "$crepo/meta.conf" ]; then
            echo "PHP $v: SKIP (no catalog in $crepo: $(tail -n 1 results/pkg-repo.log 2> /dev/null || echo 'no pkg-repo.log'))" >> results/checks.txt
            continue
        fi
        if [ -n "$core_check" ]; then
            cl="$(awk -v o="$core" '$1 == o { print; exit }' results/summary.txt 2> /dev/null || true)"
            case "$cl" in
                *" OK "*|*"in the repository already"*) ;;
                *) echo "PHP $v: SKIP (the core $core is not there: ${cl:-not in the queue})" >> results/checks.txt; continue ;;
            esac
        fi
        r=0
        cr_run "sh tools/install-php.sh --repo '$crepo' '$v'" || r=$?
        if [ "$r" = 3 ]; then
            echo "PHP $v: SKIP (the repository has no core php of $v)" >> results/checks.txt
        elif [ "$r" != 0 ]; then
            echo "PHP $v: FAIL (the packages did not install, exit $r: install-php-$v.log)" >> results/checks.txt
            rc=1
        elif [ ! -f tools/check-php.sh ]; then
            echo "PHP $v: SKIP (no tools/check-php.sh)" >> results/checks.txt
        else
            r=0
            cr_run "sh tools/check-php.sh '$v'" || r=$?
            if [ "$r" = 0 ]; then
                echo "PHP $v: OK (check-php-$v.txt)" >> results/checks.txt
            else
                echo "PHP $v: FAIL (check-php-$v.txt, exit $r)" >> results/checks.txt
                rc=1
            fi
            if [ -n "$(ls "$crepo"/php"$(echo "$v" | tr -d .)"-*-openssl-[0-9]*.pkg 2> /dev/null)" ]; then
                r=0
                cr_run "sh tools/install-php.sh --repo '$crepo' --openssl '$v'" || r=$?
                if [ "$r" != 0 ]; then
                    echo "PHP $v, the variants with OpenSSL: FAIL (they did not install, exit $r: install-php-$v-openssl.log)" >> results/checks.txt
                    rc=1
                else
                    r=0
                    cr_run "CHECK_TAG=openssl sh tools/check-php.sh '$v'" || r=$?
                    if [ "$r" = 0 ]; then
                        echo "PHP $v, the variants with OpenSSL: OK (check-php-$v-openssl.txt)" >> results/checks.txt
                    else
                        echo "PHP $v, the variants with OpenSSL: FAIL (check-php-$v-openssl.txt, exit $r)" >> results/checks.txt
                        rc=1
                    fi
                fi
            fi
            vs="$(echo "$v" | tr -d .)"
            if [ -n "$(ls "$crepo"/php"$vs"-redis-*-[0-9]*.pkg "$crepo"/php"$vs"-gd-t1lib-[0-9]*.pkg "$crepo"/php"$vs"-openssl-legacy-[0-9]*.pkg 2> /dev/null)" ]; then
                r=0
                cr_run "sh tools/check-variants.sh '$v'" || r=$?
                if [ "$r" = 0 ]; then
                    echo "PHP $v, the packages of redis, gd and openssl with the same files: OK (check-variants-$v.txt)" >> results/checks.txt
                else
                    echo "PHP $v, the packages of redis, gd and openssl with the same files: FAIL (check-variants-$v.txt, exit $r)" >> results/checks.txt
                    rc=1
                fi
            fi
        fi
    done
}

# --- the packages new against the release: new_packages <repository>: the names of its
# packages whose file the release has not with the same SHA-256, a line each; 1: the
# list of the release is not there or not whole (the caller takes every test then)
new_packages() {
    [ -n "$st" ] && [ -f "$st/release-digests.ok" ] && [ -f "$st/release-digests.txt" ] || return 1
    (cd "$1" && find . -maxdepth 1 -type f -name '*-[0-9]*.pkg' -exec sha256 -r {} +) 2> /dev/null |
        awk 'FILENAME == ARGV[1] { h[$1] = $2; next }
            { f = $2; sub(/^\.\//, "", f); if (h[f] != "sha256:" $1) { n = f; sub(/\.pkg$/, "", n); sub(/-[^-]*$/, "", n); print n } }' \
            "$st/release-digests.txt" - | LC_ALL=C sort -u
}

# --- the plan of the tests: results/tests/select/plan.txt of tools/test-programs.sh
# --plan (and state.txt, its lines of the state of every test); tests_mode: all, changed
# or names ($tests_names). 1: no plan (tests that do not know --plan, or it failed): the
# caller runs every test as before
tests_mode=all
tests_names=""
# a run of some of the ports only (the input ports of build-jail.yml, AZSUPPORT_PORTS, not
# empty) says so to the tests, which then leave out what its repository has not instead
# of failing on it (AZSUPPORT_TESTS_PARTIAL of tools/test-programs.sh; the root of the
# checks gets no variable of the job but those named: cr_run). The second part has it
# from the request of the build; the checks of the repository of main are of every port
tpart="AZSUPPORT_TESTS_PARTIAL=${AZSUPPORT_PORTS:+1} "
case "${AZSUPPORT_TESTS:-all}" in
    ''|all) ;;
    changed) tests_mode=changed ;;
    *)
        tests_mode=names
        for _n in ${AZSUPPORT_TESTS}; do
            case "$_n" in
                *[!a-z0-9-]*|-*) echo "::error title=tests::not a name of a test: $_n (the input tests: all, changed, or names of tests)"; exit 2 ;;
            esac
            tests_names="$tests_names $_n"
        done
        tests_names="${tests_names# }"
        ;;
esac
sdir=results/tests/select
plan="$sdir/plan.txt"
make_plan() {
    mkdir -p "$sdir" || return 1
    rm -f "$plan" "$sdir/state.txt"
    _a="--plan $plan --state $sdir/state.txt"
    if [ -n "$st" ] && [ -s "$st/tests-files.txt" ]; then
        cp "$st/tests-files.txt" "$sdir/files.txt" && _a="$_a --files $sdir/files.txt"
    fi
    nnew=""
    case "$tests_mode" in
        changed)
            if new_packages "$crepo" > "$sdir/new.txt"; then
                nnew="$(grep -c . "$sdir/new.txt" || :)"
                : > "$sdir/ref.txt"
                [ -n "$st" ] && [ -s "$st/tests-ref.txt" ] && cp "$st/tests-ref.txt" "$sdir/ref.txt"
                _a="$_a --new $sdir/new.txt --ref $sdir/ref.txt"
            else
                echo "tests: every test (tests=changed, but the list of the files of the release is not there: nothing to tell the new packages by)" >> results/checks.txt
                tests_mode=all
            fi
            ;;
        names) _a="$_a --tests '$tests_names'" ;;
    esac
    cr_run "${tpart}sh tools/test-programs.sh --repo '$crepo' $_a" > "$sdir/plan.out" 2>&1 || return 1
    [ -s "$plan" ] || return 1
    return 0
}
# plan_names <part: 1, 2 or any> <status>: the tests of the plan, on one line
plan_names() {
    awk -v p="$1" -v s="$2" '$1 != "uncovered" && $3 == s && (p == "any" || $2 == p) { printf "%s%s", (n++ ? " " : ""), $1 }' "$plan"
}
# run_tests <output> [<names>]: tools/test-programs.sh in the root, every test or those named
run_tests() {
    _o="$1"; _t=""
    [ $# -lt 2 ] || _t=" --tests '$2'"
    cr_run "${tpart}sh tools/test-programs.sh --repo '$crepo'$_t" > "$_o" 2>&1
}
# cut_lines <file> <lines before> <to>: the lines of <file> after the first <lines
# before> go to <to>, the file keeps the others
cut_lines() {
    [ -f "$1" ] || { : > "$3"; return 0; }
    sed -n "$(($2 + 1)),\$p" "$1" > "$3"
    head -n "$2" "$1" > "$1.head" && mv "$1.head" "$1"
}
nlines() { if [ -f "$1" ]; then wc -l < "$1" | tr -d ' '; else echo 0; fi; }
# merge_lines <public lines of the parts> <private lines of the parts>: the lines of the
# tests in the order of the plan into results/checks.txt and results/tests/checks.txt: of
# a test that ran its line of a part (none: FAIL), of the others their SKIP; then the
# lines of the parts that are of no test of the plan
merge_lines() {
    case "$tests_mode" in
        changed) _g="its packages are those of the release, its test did not change" ;;
        names) _g="not among the tests asked for" ;;
        *) _g="not in the plan of this run" ;;
    esac
    awk -v g="$_g" -v pub="$1" -v chk=results/checks.txt '
        FILENAME == ARGV[1] { if ($1 == "uncovered") next; n++; name[n] = $1; stt[n] = $3; inplan[$1] = 1; next }
        { k = $2; sub(/:$/, "", k); if ($1 == "test" && (k in inplan)) { if (!(k in got)) got[k] = $0 } else other[++o] = $0 }
        END {
            for (i = 1; i <= n; i++) {
                t = name[i]
                if (stt[i] == "skip") print "test " t ": SKIP (" g ")" >> chk
                else if (stt[i] == "stand") print "test " t ": SKIP" >> chk
                else if (t in got) print got[t] >> chk
                else { print "test " t ": FAIL (no result: its part of the tests did not end)" >> chk; bad = 1 }
            }
            for (i = 1; i <= o; i++) print other[i] >> chk
            exit bad
        }' "$plan" "$1" || mrc=1
    mkdir -p results/tests
    awk -v chk=results/tests/checks.txt -v m="$tests_mode" '
        FILENAME == ARGV[1] {
            if ($1 == "uncovered") { sub(/^uncovered /, ""); unc = $0; next }
            n++; name[n] = $1; stt[n] = $3; inplan[$1] = 1
            w = $0; sub(/^[^ ]+ [^ ]+ [^ ]+ ?/, "", w); why[n] = w; next
        }
        { k = $2; sub(/:$/, "", k); if ($1 == "test" && (k in inplan)) { if (!(k in got)) got[k] = $0 } else other[++o] = $0 }
        END {
            for (i = 1; i <= n; i++) {
                t = name[i]
                if (stt[i] == "skip" || stt[i] == "stand") print "test " t ": SKIP (" why[i] ")" >> chk
                else if (t in got) print got[t] (m == "changed" ? " [the plan: " why[i] "]" : "") >> chk
                else print "test " t ": FAIL (no result: its part of the tests did not end)" >> chk
            }
            for (i = 1; i <= o; i++) print other[i] >> chk
            if (unc != "") print "tests: new packages that no test names: " unc >> chk
        }' "$plan" "$2"
}
# nonblocking <exit status of the tests>: as build-jail.yml: the FAIL of tests of
# tests_nonblocking alone does not keep the publish (it stays FAIL in the checks)
nonblocking() {
    [ "$1" = 1 ] || return 0
    _tf="$(awk '/^test [^ ]+: FAIL/ { sub(/^test /, ""); sub(/: FAIL.*/, ""); print }' results/checks.txt | sort -u | tr '\n' ' ')"
    _tb=""
    for _tn in $_tf; do
        case " ${AZSUPPORT_TESTS_NONBLOCKING:-} " in *" $_tn "*) ;; *) _tb="$_tb $_tn" ;; esac
    done
    if [ -n "$_tf" ] && [ -z "$_tb" ] && [ -n "${AZSUPPORT_TESTS_NONBLOCKING:-}" ]; then
        echo "tests: the FAIL of ${_tf% } does not keep the publish (tests_nonblocking: $AZSUPPORT_TESTS_NONBLOCKING)" >> results/checks.txt
    else
        rc=1
    fi
}
# state_update <mode> <exit status of the tests>: what this run found of the tests, for
# the state of the level ($st/tests-state-update.txt, which state-push applies): "t ..."
# of each test that passed (its line of state.txt of the plan), "fail <test>" of each
# that failed, "last" and, when every test ran, none failed and the tests ended well,
# "full": <commit of the tests> <run> <UTC time> <mode>. Only of the repository of main
# and of the tests of main (AZSUPPORT_TESTS_REF: the tests of a branch are not the state)
state_update() {
    [ -n "$st" ] && [ -s "$sdir/state.txt" ] || return 0
    [ "${AZSUPPORT_TESTS_REF:-main}" = main ] || return 0
    _c="$(cat "$st/tests-commit.txt" 2> /dev/null || :)"
    _when="$(date -u +%Y-%m-%dT%H:%MZ)"
    awk -v c="${_c:-unknown}" -v run="${GITHUB_RUN_ID:-0}" -v w="$_when" -v m="$1" -v r="$2" '
        FILENAME == ARGV[1] { if ($1 == "uncovered") next; n++; if ($3 == "run") want[$1] = 1; else if ($3 == "skip") skipped++; next }
        FILENAME == ARGV[2] { if ($1 == "t") tl[$2] = $0; next }
        $1 == "test" { k = $2; sub(/:$/, "", k); if (!(k in want)) next
            if ($3 == "OK") { if (k in tl) print tl[k] } else if ($3 == "FAIL") { print "fail " k; bad++ } }
        END {
            print "last", c, run, w, m
            if (!skipped && !bad && r == 0) print "full", c, run, w, m
        }' "$plan" "$sdir/state.txt" results/checks.txt > "$st/tests-state-update.txt"
}

# --- the two parts
# part2_fetch <handoff>: the results of the second runner into results/: its lines to
# $tmp/t2.pub and $tmp/t2.priv, the outputs of its tests beside those of the first part,
# the logs of its tools/test-programs.sh under results/tests/part2/
part2_fetch() {
    : > "$tmp/t2.pub"; : > "$tmp/t2.priv"
    [ -f "$1/results/checks.txt" ] && cp "$1/results/checks.txt" "$tmp/t2.pub"
    if [ -d "$1/results/tests" ]; then
        mkdir -p results/tests/part2
        cp -R "$1/results/tests/." results/tests/part2/ 2> /dev/null
        [ -f results/tests/part2/checks.txt ] && mv results/tests/part2/checks.txt "$tmp/t2.priv"
        for _f in results/tests/part2/*-results results/tests/part2/*-test.log; do
            [ -e "$_f" ] || continue
            [ -e "results/tests/${_f##*/}" ] || mv "$_f" results/tests/
        done
    fi
}
# cancel_part <handoff name>: the run of checks-jail.yml this job started, when no runner
# took it (it would wait for one for a day)
cancel_part() {
    [ -n "${GH_TOKEN:-}" ] || return 0
    for _id in $(gh api "repos/$GITHUB_REPOSITORY/actions/workflows/checks-jail.yml/runs?event=workflow_dispatch&per_page=30" \
        --jq ".workflow_runs[] | select(.display_title == \"checks $1\" and .status != \"completed\") | .id" 2> /dev/null); do
        if gh api -X POST "repos/$GITHUB_REPOSITORY/actions/runs/$_id/cancel" > /dev/null 2>&1; then
            echo "the run of checks-jail.yml that no runner took: cancelled ($_id)"
        else
            echo "::warning title=checks::the run $_id of checks-jail.yml, which no runner took, is not cancelled: it ends when a runner $partner takes it (nothing to do there by then)"
        fi
    done
}

cmd_build() {
    rc=0; mrc=0
    core_check=1
    mkdir -p results
    tmp="$(mktemp -d "${TMPDIR:-/tmp}/jail-checks.XXXXXX")" || return 1
    crepo=repo
    if [ ! -f repo/meta.conf ] && [ -f work/repo-unsigned/meta.conf ]; then
        crepo=work/repo-unsigned
        echo "unsigned catalog: checks only, not published (work/repo-unsigned; $(tail -n 1 results/pkg-repo.log 2> /dev/null || echo 'no pkg-repo.log'))" >> results/checks.txt
    fi
    repo_real="$(realpath repo)" || return 1
    if ! cr_up; then
        echo "checks: FAIL (no root of the checks)" >> results/checks.txt
        return 1
    fi
    # the versions of PHP to check: as build-jail.yml (those a package of this run or of a
    # draft is of, and the input php_checks), and with tests=changed those of the packages
    # new against the release
    pv="$({ awk '$1 ~ /\// && $2 == "OK" { print $3 }' results/summary.txt 2> /dev/null; cat drafts-packages.txt 2> /dev/null; } | sed -n -E 's/^(mod_)?php([0-9])([0-9])-.*/\2.\3/p')"
    case " ${AZSUPPORT_PHP_CHECKS:-} " in
        *" all "*) pv="$pv $(ls "$crepo" 2> /dev/null | sed -n -E 's/^php([0-9])([0-9])-[0-9][^/]*\.pkg$/\1.\2/p')" ;;
        *) pv="$pv ${AZSUPPORT_PHP_CHECKS:-}" ;;
    esac
    if [ ! -f tools/test-programs.sh ]; then
        php_checks "$pv"
        echo "programs: SKIP (no tools/test-programs.sh: the tests of azsupport/azsupport were not fetched)" >> results/checks.txt
        leftovers ""
        cr_down || echo "the root of the checks: not torn down (the next job does it)"
        return "$rc"
    fi
    mkdir -p results/tests
    if ! make_plan; then
        # no plan: every test here, as before
        echo "tests: every test, in this job (no plan of tools/test-programs.sh: $(tail -n 1 "$sdir/plan.out" 2> /dev/null | cut -c1-120))" >> results/checks.txt
        php_checks "$pv"
        r=0
        run_tests results/tests/test-programs.out || r=$?
        nonblocking "$r"
        leftovers ""
        cr_down || echo "the root of the checks: not torn down (the next job does it)"
        return "$rc"
    fi
    if [ "$tests_mode" = changed ]; then
        pv="$pv $(sed -n -E 's/^(apache24-)?php([0-9])([0-9])(-.*)?$/\2.\3/p' "$sdir/new.txt")"
    fi
    run1="$(plan_names 1 run)"; run2="$(plan_names 2 run)"
    nrun="$(plan_names any run | wc -w | tr -d ' ')"; nskip="$(plan_names any skip | wc -w | tr -d ' ')"
    case "$tests_mode" in
        changed) echo "tests: $nrun of $((nrun + nskip)) by the plan (tests=changed: those of the ${nnew:-0} packages new against the release, those that changed and those that failed last; the others SKIP)" >> results/checks.txt ;;
        names) echo "tests: $nrun of $((nrun + nskip)) by the plan (tests=$tests_names; the others SKIP: never published)" >> results/checks.txt ;;
    esac
    # two parts at once: when both have tests, the catalog is the signed one of the
    # repository (the second jail has the repository, not the work directory) and the
    # commit of the tests is known (the second runner fetches the same)
    H=""; partner=""; split=""
    if [ -n "${AZSUPPORT_SPLIT_CHECKS:-}" ]; then
        partner="${AZSUPPORT_CHECK_RUNNER:-}"
        me="${AZSUPPORT_RUNNER:-${RUNNER_NAME:-}}"
        if [ -z "$partner" ]; then
            case "$me" in azbuild[0-9]*) partner="azcheck${me#azbuild}" ;; esac
        fi
        tc="$(cat "$st/tests-commit.txt" 2> /dev/null || :)"
        if [ -z "$run1" ] || [ -z "$run2" ]; then
            echo "checks: in this job alone (split_checks: the plan has tests of one part only)" >> results/checks.txt
        elif [ "$crepo" != repo ]; then
            echo "checks: in this job alone (split_checks: the catalog is not signed, the second runner has the repository only)" >> results/checks.txt
        elif [ -z "$partner" ] || [ -z "$tc" ] || [ -z "${GH_TOKEN:-}" ] || [ ! -d /var/azbuild/cache ]; then
            echo "checks: in this job alone (split_checks: no second runner for ${me:-this runner}, no commit of the tests or no token)" >> results/checks.txt
        else
            split=1
        fi
    fi
    t0="$(date +%s)"
    if [ -n "$split" ]; then
        hn="${GITHUB_RUN_ID:-0}-${GITHUB_RUN_ATTEMPT:-1}-$level"
        H="$hbase/$hn"
        # the directories of runs of two days ago and before away
        find "$hbase" -mindepth 1 -maxdepth 1 -type d -mtime +2 -exec rm -rf {} + 2> /dev/null
        rm -rf "$H"
        if (umask 077 && mkdir -p "$H") && {
            echo "run=${GITHUB_RUN_ID:-0}"; echo "attempt=${GITHUB_RUN_ATTEMPT:-1}"; echo "level=$level"
            echo "ref=${GITHUB_REF_NAME:-}"; echo "sha=${GITHUB_SHA:-}"
            echo "repo=$repo_real"; echo "world=$AZSUPPORT_WORLD"
            echo "world_stamp=$(sed -n '1s/ [^ ]*$//p' "$AZSUPPORT_WORLD/.az-world" 2> /dev/null)"
            echo "tests_commit=$tc"; echo "tests=$run2"; echo "partial=${AZSUPPORT_PORTS:+1}"
        } > "$H/request.new" && mv "$H/request.new" "$H/request" &&
            gh workflow run checks-jail.yml --repo "$GITHUB_REPOSITORY" --ref "$GITHUB_REF_NAME" \
                -f handoff="$hn" -f cputype="$level" -f sha="${GITHUB_SHA:-}" -f runner="$partner" > "$tmp/dispatch.out" 2>&1; then
            say "the second part of the tests ($(echo "$run2" | wc -w | tr -d ' ') tests) asked of the runner $partner: checks-jail.yml, checks $hn"
        else
            echo "checks: in this job alone (split_checks: the run of checks-jail.yml on $partner did not start: $(tail -n 1 "$tmp/dispatch.out" 2> /dev/null | cut -c1-160))" >> results/checks.txt
            rm -rf "$H"; H=""; split=""
        fi
    fi
    # the first part here: the checks of PHP, then its tests (all of the plan without a
    # second part)
    php_checks "$pv"
    n0="$(nlines results/checks.txt)"; p0="$(nlines results/tests/checks.txt)"
    r1=0
    if [ -n "$split" ]; then names="$run1"; else names="$(plan_names any run)"; fi
    if [ -n "$names" ]; then
        run_tests results/tests/test-programs.out "$names" || r1=$?
    else
        say "no test of the plan to run here"
    fi
    leftovers ""
    t1="$(date +%s)"
    cut_lines results/checks.txt "$n0" "$tmp/t1.pub"
    cut_lines results/tests/checks.txt "$p0" "$tmp/t1.priv"
    # the line of the leftovers of the first part is no line of a test: back after them
    grep '^leftovers' "$tmp/t1.pub" > "$tmp/left1" 2> /dev/null
    grep -v '^leftovers' "$tmp/t1.pub" > "$tmp/t1.pub.new" 2> /dev/null; mv "$tmp/t1.pub.new" "$tmp/t1.pub"
    : > "$tmp/t2.pub"; : > "$tmp/t2.priv"
    r2=0; how=""
    if [ -n "$split" ]; then
        # the claim: the second runner has until the first part is done, and at least
        # $grace seconds from the request
        while [ ! -d "$H/claim" ] && [ $(($(date +%s) - t0)) -lt "$grace" ]; do sleep 5; done
        if mkdir "$H/claim" 2> /dev/null; then
            how="here too, after the first: the runner $partner did not take it in $(($(date +%s) - t0)) s"
            cancel_part "$hn"
        else
            say "the second part is with $(cut -d ' ' -f 1 "$H/claim/by" 2> /dev/null || echo "$partner"): waiting for it"
            c0="$(date +%s)"
            while [ ! -f "$H/done" ] && [ $(($(date +%s) - c0)) -lt "$part_limit" ]; do sleep 3; done
            if [ -f "$H/done" ] && grep -q -x 'status=ok' "$H/done"; then
                r2="$(sed -n 's/^rc=//p' "$H/done" | head -n 1)"
                case "$r2" in ''|*[!0-9]*) r2=1 ;; esac
                part2_fetch "$H"
                how="on the runner $(cut -d ' ' -f 1 "$H/claim/by" 2> /dev/null || echo "$partner") at the same time: $(sed -n 's/^seconds=//p' "$H/done" | head -n 1) s there, $((t1 - t0)) s here"
            else
                : > "$H/abandon"
                how="here too, after the first: the runner $partner took it and $( [ -f "$H/done" ] && echo "ended in an error of its own" || echo "did not end it in $((part_limit / 60)) minutes")"
            fi
        fi
        case "$how" in
            "here too"*)
                # in a new root, as the second runner would have had; the logs of
                # tools/test-programs.sh of the first part aside (it writes them anew)
                r2=0
                mkdir -p results/tests/part1
                for _f in results/tests/test-programs*.log results/tests/official-in-place.txt results/tests/installed-deps.txt; do
                    [ -f "$_f" ] && mv "$_f" results/tests/part1/
                done
                if cr_down && cr_up; then
                    n0="$(nlines results/checks.txt)"; p0="$(nlines results/tests/checks.txt)"
                    run_tests results/tests/test-programs-part2.out "$run2" || r2=$?
                    leftovers " (the second part)"
                    cut_lines results/checks.txt "$n0" "$tmp/t2.pub"
                    cut_lines results/tests/checks.txt "$p0" "$tmp/t2.priv"
                else
                    echo "checks: FAIL (no new root for the second part of the tests)" >> "$tmp/t2.pub"
                    r2=1; rc=1
                fi
                ;;
        esac
        echo "checks: the tests in two parts, the second ($(echo "$run2" | wc -w | tr -d ' ') tests) $how" >> results/checks.txt
    fi
    cat "$tmp/t1.pub" "$tmp/t2.pub" > "$tmp/t.pub"
    cat "$tmp/t1.priv" "$tmp/t2.priv" > "$tmp/t.priv"
    merge_lines "$tmp/t.pub" "$tmp/t.priv"
    cat "$tmp/left1" >> results/checks.txt 2> /dev/null
    [ "$mrc" = 0 ] || rc=1
    r="$r1"; [ "$r2" = 0 ] || r="$r2"
    [ "$r1" = 1 ] || [ "$r2" = 1 ] && r=1
    nonblocking "$r"
    # the state of the tests of the level: of the repository of main alone
    if [ "${GITHUB_REF_NAME:-}" = main ]; then state_update "$tests_mode" "$((r + mrc))"; fi
    cr_down || echo "the root of the checks: not torn down (the next job does it)"
    [ -z "$H" ] || rm -rf "$H"
    rm -rf "$tmp"
    return "$rc"
}

cmd_part() {
    rc=0
    hn="${AZSUPPORT_HANDOFF:-}"
    case "$hn" in
        *[!0-9a-z-]*|'') echo "::error title=checks::not a directory of the two parts: $hn"; return 2 ;;
    esac
    H="$hbase/$hn"
    if [ ! -f "$H/request" ]; then
        echo "::notice title=checks::no $hn here: the build took the second part itself, or this is not the second runner of its server"
        return 0
    fi
    val() { sed -n "s/^$1=//p" "$H/request" | head -n 1; }
    [ "$(val level)" = "$level" ] && [ "$(val sha)" = "${AZSUPPORT_SHA:-}" ] || { echo "::error title=checks::the request of $hn is of another level or commit"; return 1; }
    crepo="$(val repo)"; repo_real="$crepo"
    AZSUPPORT_WORLD="$(val world)"
    names="$(val tests)"
    tpart="AZSUPPORT_TESTS_PARTIAL=$(val partial | tr -cd 1) "
    if [ ! -f "$crepo/meta.conf" ] || [ ! -x "$AZSUPPORT_WORLD/bin/sh" ] ||
        [ "$(sed -n '1s/ [^ ]*$//p' "$AZSUPPORT_WORLD/.az-world" 2> /dev/null)" != "$(val world_stamp)" ]; then
        echo "::error title=checks::the repository or the world of the level of $hn is not in this jail as the build has it: the build takes the part itself"
        return 1
    fi
    [ -f tools/test-programs.sh ] || { echo "::error title=checks::no tools/test-programs.sh (the tests of azsupport/azsupport were not fetched)"; return 1; }
    [ "$(cat "$st/tests-commit.txt" 2> /dev/null)" = "$(val tests_commit)" ] || { echo "::error title=checks::the tests here are not of the commit of the build"; return 1; }
    # the claim: who makes the directory has the part
    if ! mkdir "$H/claim" 2> /dev/null; then
        echo "::notice title=checks::the second part of $hn is taken already (the build took it itself)"
        return 0
    fi
    echo "${AZSUPPORT_RUNNER:-${RUNNER_NAME:-the-second-runner}} $(date -u +%s)" > "$H/claim/by"
    t0="$(date +%s)"
    mkdir -p results/tests
    : > results/checks.txt
    r=0
    if cr_up; then
        run_tests results/tests/test-programs.out "$names" || r=$?
        leftovers " (the second part)"
        cr_down || echo "the root of the checks: not torn down (the next job does it)"
    else
        echo "::error title=checks::no root of the checks here: the build takes the part itself"
        printf 'status=error\n' > "$H/done.new" && mv "$H/done.new" "$H/done"
        return 1
    fi
    cat results/checks.txt
    if [ -e "$H/abandon" ] || [ ! -d "$H" ]; then
        echo "::warning title=checks::the build did not wait for this part any longer: its results stay here"
        return 1
    fi
    mkdir -p "$H/results" && cp results/checks.txt "$H/results/" && cp -R results/tests "$H/results/" &&
        printf 'status=ok\nrc=%s\nseconds=%s\n' "$r" "$(($(date +%s) - t0))" > "$H/done.new" && mv "$H/done.new" "$H/done" ||
        { printf 'status=error\n' > "$H/done"; echo "::error title=checks::the results did not get to $hn"; return 1; }
    [ "$r" = 0 ] || rc=1
    return "$rc"
}

cmd_full() {
    rc=0; mrc=0
    tpart="AZSUPPORT_TESTS_PARTIAL= "
    core_check=""
    crepo="${AZSUPPORT_REPO:-}"
    [ -n "$crepo" ] && [ -f "$crepo/meta.conf" ] || { echo "::error title=checks::no catalog in the repository ${crepo:-given}"; return 1; }
    repo_real="$(realpath "$crepo")" || return 1
    crepo="$repo_real"
    tmp="$(mktemp -d "${TMPDIR:-/tmp}/jail-checks.XXXXXX")" || return 1
    mkdir -p results/tests
    : > results/checks.txt
    npk="$(find "$crepo" -maxdepth 1 -type f -name '*-[0-9]*.pkg' | wc -l | tr -d ' ')"
    if new_packages "$crepo" > "$tmp/new.txt"; then
        nn="$(grep -c . "$tmp/new.txt" || :)"
        echo "repository: $npk packages, $nn of them not in the release (new: $(head -n 20 "$tmp/new.txt" | tr '\n' ' ' | sed 's/ $//')$([ "$nn" -gt 20 ] && echo ' ...'))" >> results/checks.txt
    else
        echo "repository: $npk packages (the list of the files of the release is not there: not compared)" >> results/checks.txt
    fi
    {
        echo "the tests of the repository of $level as it is, no build: $npk packages ($crepo)"
        echo "result: OK"
    } > results/summary.txt
    if ! cr_up; then
        echo "checks: FAIL (no root of the checks)" >> results/checks.txt
        return 1
    fi
    case " ${AZSUPPORT_PHP_CHECKS:-all} " in
        *" none "*) pv="" ;;
        *" all "*) pv="$(ls "$crepo" 2> /dev/null | sed -n -E 's/^php([0-9])([0-9])-[0-9][^/]*\.pkg$/\1.\2/p')" ;;
        *) pv="${AZSUPPORT_PHP_CHECKS:-}" ;;
    esac
    php_checks "$pv"
    if [ ! -f tools/test-programs.sh ]; then
        echo "programs: SKIP (no tools/test-programs.sh: the tests of azsupport/azsupport were not fetched)" >> results/checks.txt
        rc=1
    elif ! make_plan; then
        echo "tests: every test (no plan of tools/test-programs.sh: $(tail -n 1 "$sdir/plan.out" 2> /dev/null | cut -c1-120))" >> results/checks.txt
        r=0
        run_tests results/tests/test-programs.out || r=$?
        nonblocking "$r"
    else
        nrun="$(plan_names any run | wc -w | tr -d ' ')"; nskip="$(plan_names any skip | wc -w | tr -d ' ')"
        [ "$nskip" = 0 ] || echo "tests: $nrun of $((nrun + nskip)) by the plan (tests=${AZSUPPORT_TESTS:-all}; the others SKIP)" >> results/checks.txt
        n0="$(nlines results/checks.txt)"; p0="$(nlines results/tests/checks.txt)"
        r=0
        names="$(plan_names any run)"
        [ -z "$names" ] || run_tests results/tests/test-programs.out "$names" || r=$?
        cut_lines results/checks.txt "$n0" "$tmp/t.pub"
        cut_lines results/tests/checks.txt "$p0" "$tmp/t.priv"
        merge_lines "$tmp/t.pub" "$tmp/t.priv"
        [ "$mrc" = 0 ] || rc=1
        nonblocking "$r"
        # the state of the tests of the level: of the repository of main alone
        case "$crepo" in */repo/main/*) state_update "$tests_mode" "$((r + mrc))" ;; esac
    fi
    leftovers ""
    cr_down || echo "the root of the checks: not torn down (the next job does it)"
    rm -rf "$tmp"
    return "$rc"
}

# the plan alone: the root of the checks, tools/test-programs.sh --plan in it, the root
# away; the names of the tests to run on the standard output
cmd_plan() {
    rc=0
    crepo="${AZSUPPORT_REPO:-repo}"
    [ -f "$crepo/meta.conf" ] || { echo "jail-checks.sh plan: no catalog in the repository $crepo" >&2; return 1; }
    repo_real="$(realpath "$crepo")" || return 1
    crepo="$repo_real"
    [ -f tools/test-programs.sh ] || { echo "jail-checks.sh plan: no tools/test-programs.sh" >&2; return 1; }
    mkdir -p results/tests
    cr_up || { echo "jail-checks.sh plan: no root of the checks" >&2; return 1; }
    if make_plan; then
        echo "the plan (tests=$tests_mode${nnew:+, $nnew packages new against the release}): to run: $(plan_names any run); to skip: $(plan_names any skip | wc -w | tr -d ' ') tests; skipped wherever: $(plan_names any stand)"
    else
        echo "no plan of tools/test-programs.sh: $(tail -n 1 "$sdir/plan.out" 2> /dev/null | cut -c1-160)"
        rc=1
    fi
    cr_down || echo "the root of the checks: not torn down"
    return "$rc"
}

# --- the files of the release <tag> of this repository with their SHA-256, as the API has
# them ("<file> sha256:<hash>" a line), for new_packages; release-digests.ok says the list
# is whole (no release yet: an empty one, every package is new)
cmd_release_list() {
    [ -n "$st" ] && [ -n "${1:-}" ] || return 1
    rm -f "$st/release-digests.txt" "$st/release-digests.ok"
    if _rid="$(gh api "repos/$GITHUB_REPOSITORY/releases/tags/$1" --jq .id 2> "$st/release-list.err")" && [ -n "$_rid" ]; then
        gh api --paginate "repos/$GITHUB_REPOSITORY/releases/$_rid/assets?per_page=100" --jq '.[] | "\(.name) \(.digest)"' > "$st/release-digests.new" || return 1
        mv "$st/release-digests.new" "$st/release-digests.txt"
        : > "$st/release-digests.ok"
        echo "the release $1: $(wc -l < "$st/release-digests.txt" | tr -d ' ') files"
    elif grep -q -i 'not found' "$st/release-list.err"; then
        : > "$st/release-digests.txt"
        : > "$st/release-digests.ok"
        echo "no release $1 yet: every package is new"
    else
        echo "::warning title=release::no list of the files of the release $1 ($(tail -n 1 "$st/release-list.err" | cut -c1-120)): the packages new against it are not told, every test runs"
        return 1
    fi
}

# --- the state of the tests of the level, in the branch runs of azsupport/azsupport
cmd_state_fetch() {
    [ -n "$st" ] && [ -n "$level" ] || return 0
    rm -f "$st/tests-ref.txt"
    [ -n "${RUNS_TOKEN:-}" ] || { echo "no RUNS_TOKEN: no state of the tests (every test runs)"; return 0; }
    if curl -fsSL --retry 3 --retry-all-errors -H "Authorization: Bearer $RUNS_TOKEN" -H "Accept: application/vnd.github.raw+json" \
        -o "$st/tests-ref.txt.new" "https://api.github.com/repos/azsupport/azsupport/contents/$state_dir/$level.txt?ref=runs" 2> /dev/null &&
        grep -q '^t ' "$st/tests-ref.txt.new"; then
        mv "$st/tests-ref.txt.new" "$st/tests-ref.txt"
        echo "the state of the tests of $level: $(grep -c '^t ' "$st/tests-ref.txt") tests passed, $(grep -c '^failed ' "$st/tests-ref.txt" || :) failed last"
    else
        rm -f "$st/tests-ref.txt.new"
        echo "the state of the tests of $level: none yet (every test runs)"
    fi
}
# state_apply <state file> <update>: the state with the update in it, to the standard output
state_apply() {
    {
        echo "# The state of the tests of the packages of $level (tools/jail-checks.sh of azsupport/ports):"
        echo "# t <test> <hash of its files> <its packages>: what the test last passed with;"
        echo "# failed <test>: it failed at its last run; full, last: the commit of the tests of"
        echo "# azsupport/azsupport, the run and its time (UTC) of the last run of every test with"
        echo "# no FAIL, and of the last run. Read by the runs with tests=changed."
        # a test that passed now: its new line, and it is no more among the failed; one
        # that failed now: among the failed, its line as it was; the others as they were
        awk 'FILENAME == ARGV[1] {
                if ($1 == "t") { ut[$2] = 1; tl[$2] = $0 }
                else if ($1 == "fail") nf[$2] = 1
                else if ($1 == "last") last = $0
                else if ($1 == "full") full = $0
                next
            }
            $1 == "t" { if (!($2 in ut)) tl[$2] = $0; next }
            $1 == "failed" { if (!($2 in ut)) nf[$2] = 1; next }
            $1 == "last" { if (last == "") last = $0; next }
            $1 == "full" { if (full == "") full = $0; next }
            END {
                if (full != "") print "1", full
                if (last != "") print "2", last
                for (k in tl) print "3", tl[k]
                for (k in nf) print "4", "failed", k
            }' "$2" "$1" | LC_ALL=C sort | cut -d ' ' -f 2-
    }
}
cmd_state_push() {
    u="$st/tests-state-update.txt"
    [ -n "$st" ] && [ -s "$u" ] || { echo "no state of the tests to write (not a run of the tests of main)"; return 0; }
    remote="${RUNS_REMOTE:-}"
    if [ -z "$remote" ]; then
        [ -n "${RUNS_TOKEN:-}" ] || { echo "::warning title=tests state::no RUNS_TOKEN: the state of the tests is not kept"; return 0; }
        remote="https://x-access-token:${RUNS_TOKEN}@github.com/azsupport/azsupport.git"
    fi
    w="$st/runs-state"
    rm -rf "$w"
    timeout 600 git clone -q --depth 1 --filter=blob:none --no-checkout --branch runs --single-branch "$remote" "$w" 2> /dev/null ||
        { echo "::warning title=tests state::no clone of azsupport/azsupport (runs): the state of the tests is not kept"; return 0; }
    git -C "$w" sparse-checkout set --no-cone "/$state_dir/" && timeout 600 git -C "$w" checkout -q runs ||
        { echo "::warning title=tests state::no checkout of azsupport/azsupport (runs)"; return 0; }
    f="$state_dir/$level.txt"
    i=0
    while [ "$i" -lt 10 ]; do
        mkdir -p "$w/$state_dir"
        [ -f "$w/$f" ] || : > "$w/$f"
        state_apply "$w/$f" "$u" > "$w/$f.new" && mv "$w/$f.new" "$w/$f"
        git -C "$w" add "$f"
        if git -C "$w" diff --cached --quiet; then echo "the state of the tests of $level: as it was"; return 0; fi
        git -C "$w" -c user.name='github-actions[bot]' -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
            commit -q -m "$state_dir $level: the tests of run ${GITHUB_RUN_ID:-0}" || break
        if timeout 300 git -C "$w" push -q origin HEAD:runs 2> /dev/null; then
            echo "the state of the tests of $level: azsupport/azsupport, branch runs, $f ($(grep -c '^t ' "$u" || :) tests passed, $(grep -c '^fail ' "$u" || :) failed)"
            return 0
        fi
        i=$((i + 1))
        sleep $((i * 3))
        # another run wrote to the branch: its head, and the update once more
        timeout 600 git -C "$w" fetch -q --depth 1 origin runs 2> /dev/null && git -C "$w" reset -q --hard FETCH_HEAD || :
    done
    echo "::warning title=tests state::the state of the tests of $level did not get to azsupport/azsupport"
    return 0
}

case "$cmd" in
    build|part|full|plan)
        [ "$(uname -s)" = FreeBSD ] && [ "$(id -u)" = 0 ] || { echo "jail-checks.sh $cmd: FreeBSD, as root" >&2; exit 2; }
        [ -n "$level" ] && [ -n "$CR" ] || { echo "jail-checks.sh $cmd: AZSUPPORT_CPUTYPE and AZSUPPORT_CR are to be set" >&2; exit 2; }
        if [ "$cmd" != part ]; then
            [ -n "${AZSUPPORT_WORLD:-}" ] && [ -x "$AZSUPPORT_WORLD/bin/sh" ] || { echo "jail-checks.sh $cmd: no world of the level (AZSUPPORT_WORLD)" >&2; exit 2; }
        fi
        trap 'cr_down > /dev/null 2>&1' EXIT
        "cmd_$cmd"
        exit $?
        ;;
    release-list) cmd_release_list "${2:-}"; exit $? ;;
    state-fetch) cmd_state_fetch; exit 0 ;;
    state-push) cmd_state_push; exit 0 ;;
    *) sed -n '/^# Usage/,/^# Environment/p' "$0" | sed '$d; s/^# \{0,1\}//' >&2; exit 2 ;;
esac
