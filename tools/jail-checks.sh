#!/bin/sh
# jail-checks.sh - the checks of the packages of a level in a jail of the build servers
# (the checks of PHP: tools/install-php.sh, tools/check-php.sh, tools/check-variants.sh;
# the tests of the programs: tools/test-programs.sh of the private azsupport/azsupport),
# which the step "Build and check in the jail" of build-jail.yml runs here after
# tools/build.sh, every check one after another in the root of the checks, or not so (aZ,
# 03.12.2026 21:24: a run that built nothing spent 35 of its 57 minutes there):
# - at once (AZBSD_CHECK_ROOTS more than 1: the input check_roots of build-jail.yml; aZ,
#   14.12.2026 18:19: the tests take long, can they go at once): each version of PHP in a
#   root of its own and the tests of the programs in lanes, a root each, all at the same
#   time in this jail ("the checks at once" below says how);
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
#                                        would run for AZBSD_TESTS on AZBSD_REPO
#                                        (results/tests/select/plan.txt)
#   sh tools/jail-checks.sh release-list <tag>   the files of the release <tag> with
#                                        their SHA-256 into $AZBSD_RUNS_STATE
#                                        (release-digests.txt, release-digests.ok)
#   sh tools/jail-checks.sh state-fetch  the state of the tests of the level into
#                                        $AZBSD_RUNS_STATE/tests-ref.txt
#   sh tools/jail-checks.sh state-push   what this run found of the tests
#                                        ($AZBSD_RUNS_STATE/tests-state-update.txt)
#                                        into the state of the level
# Environment:
#   AZBSD_CPUTYPE      the level (x86-64-v3...)
#   AZBSD_CR           the root of the checks, made here and torn down with what the
#                          tests left running in it
#   AZBSD_WORLD        the world of the level (its directories read only in the root)
#   AZBSD_W            the work directory of the build, in the root at its path (build)
#   AZBSD_RUNS_STATE   the files of the job: tests-commit.txt and tests-files.txt (the
#                          commit and the files of the tests in tools/), tests-ref.txt
#                          (state-fetch), release-digests.txt with release-digests.ok
#                          ("<file> <digest>" of the release of the level, and that the
#                          list is whole)
#   AZBSD_TESTS        all (default), changed, or names of tests
#   AZBSD_SPLIT_CHECKS not empty: two parts at once (build)
#   AZBSD_CHECK_RUNNER the label of the second runner (default: azcheck<N> for the
#                          runner azbuild<N> of this job: AZBSD_RUNNER, its name)
#   AZBSD_PHP_CHECKS, AZBSD_TESTS_NONBLOCKING   the inputs of build-jail.yml
#   AZBSD_CHECK_ROOTS  the roots of the checks at once (build, full; part: that of the
#                          request of the build): 1 (default) one root, every check one
#                          after another; more: the checks at once, as the room allows
#   AZBSD_TEST_LANES   the most lanes of the tests at once (default 2)
#   AZBSD_HANDOFF      the directory of the two parts, <run>-<attempt>-<level> (part)
#   AZBSD_REPO         the repository to check (full)
#   GH_TOKEN               the token of the run: the run of checks-jail.yml (build), the
#                          files of the release (release-list)
#   RUNS_TOKEN             the token of azsupport/azsupport (state-fetch, state-push)
#   RUNS_REMOTE            the repository state-push commits to instead (a path, for a test)
# The lines of the checks go to results/checks.txt as build-jail.yml writes them, the
# outputs of the tests to results/tests/ (private: only to azsupport/azsupport); this
# script prints nothing of a test but its name and outcome.
# Exit status: 0 every check passed (or its FAIL does not keep the publish), 1 not.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
top="$(cd "$(dirname "$0")/.." && pwd -P)"
cd "$top" || exit 2
ws="$top"
say() { printf '[jail-checks %s] %s\n' "$(date '+%H:%M:%S')" "$*"; }
cmd="${1:-}"
level="${AZBSD_CPUTYPE:-}"
st="${AZBSD_RUNS_STATE:-}"
CR="${AZBSD_CR:-}"
hbase=/var/azbuild/cache/checks
state_dir=ports-tests-state
# the seconds the second runner has to claim its part after the request, and to end it
# after the claim (AZBSD_CHECKS_GRACE, AZBSD_CHECKS_LIMIT: others, for a test)
grace="${AZBSD_CHECKS_GRACE:-90}"
part_limit="${AZBSD_CHECKS_LIMIT:-2700}"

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
# cr_up: $repo_real is the repository, mounted read only at its path; the cache of pkg of
# the jail (/var/cache/pkg) at its path, or with cr_cache "own" an empty one of the root
# (the roots of the checks at once but the root of the checks: pkg appends what it fetches
# to the file of the package in the cache and checks its size after, so two roots that
# fetch one package at once break it, and one of them fails "missing or size mismatch,
# cannot continue": pkg_fetch_file() of libpkg/fetch.c and pkg_repo_binary_try_fetch() of
# libpkg/repo/binary/fetch.c, freebsd/pkg master 48bf817; the roots install the same
# packages at the same time, so a package of FreeBSD-ports new since the cache got it
# would be fetched by all of them at once)
cr_cache=shared
cr_up() {
    cr_down || return 1
    mkdir -p "$CR" || return 1
    for _d in /bin /sbin /lib /libexec /usr/bin /usr/sbin /usr/lib /usr/lib32 /usr/libexec /usr/include /usr/share /usr/libdata; do
        [ -d "$AZBSD_WORLD$_d" ] || continue
        cr_mnt ro "$_d" "$AZBSD_WORLD$_d" || return 1
    done
    mkdir -p "$CR/etc" "$CR/tmp" "$CR/var" "$CR/root" "$CR/home" "$CR/usr/local" "$CR/dev" && chmod 1777 "$CR/tmp" || return 1
    (cd /etc && tar -cf - --exclude ./ssh .) | (cd "$CR/etc" && tar -xpf -) || return 1
    mtree -deU -f "$CR/etc/mtree/BSD.var.dist" -p "$CR/var" > /dev/null || return 1
    # the pkg.conf of the root: no list of the files of every package of a repository at
    # each pkg update (PKG_RWHICH_DATABASE of pkg 2.9, for pkg rwhich, which no check
    # needs: a minute or two of zstd -19 for FreeBSD-ports in each root; aZ, 14.12.2026
    # 18:34), as in the jail of the runners
    mkdir -p "$CR/usr/local/etc" && printf 'PKG_RWHICH_DATABASE = NO;\n' > "$CR/usr/local/etc/pkg.conf" || return 1
    mount -t devfs devfs "$CR/dev" || return 1
    if [ "$cr_cache" = own ]; then
        mkdir -p "$CR/var/cache/pkg" || return 1
    else
        cr_mnt rw /var/cache/pkg /var/cache/pkg || return 1
    fi
    cr_mnt rw "$ws" "$ws" || return 1
    if [ -n "${AZBSD_W:-}" ] && [ -d "$AZBSD_W" ]; then
        cr_mnt rw "$AZBSD_W" "$AZBSD_W" || return 1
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
# results of the tests, killed by cr_down; with those the roots of their own of the checks
# at once left (root_end: $tmp/left.extra), counted since the last line of the leftovers
leftovers() {
    _lp="$(procstat -f -a 2> /dev/null | awk -v d="$CR" '$3 == "root" && ($NF == d || index($NF, d "/") == 1) { print $1 }' | sort -u | tr '\n' ' ')"
    # shellcheck disable=SC2086
    _ln="$(echo $_lp | wc -w | tr -d ' ')"
    if [ -n "${tmp:-}" ] && [ -f "$tmp/left.extra" ]; then
        _ln=$((_ln + $(awk '{ s += $1 } END { print s + 0 }' "$tmp/left.extra")))
        rm -f "$tmp/left.extra"
    fi
    if [ -n "$_lp" ]; then
        mkdir -p results/tests
        # shellcheck disable=SC2086
        ps -o pid,ppid,etime,command -p "$(echo $_lp | tr ' ' ',')" >> results/tests/leftovers.txt 2>&1
    fi
    if [ "$_ln" -gt 0 ]; then
        echo "leftovers$1: WARN $_ln processes of the checks and the tests still there after them (killed; leftovers.txt of the private results of the tests)" >> results/checks.txt
    else
        echo "leftovers$1: OK (no process of the checks and the tests after them)" >> results/checks.txt
    fi
}

# --- the checks of PHP, as build-jail.yml had them: php_one <version> <file>, the checks
# of a version in the root $CR, their lines into <file>; $core_check not empty: only of a
# version whose core the run built or kept (results/summary.txt)
php_one() {
    v="$1"; po="$2"
    core="lang/php$(echo "$v" | tr -d .)"
    if [ ! -f "$crepo/meta.conf" ]; then
        echo "PHP $v: SKIP (no catalog in $crepo: $(tail -n 1 results/pkg-repo.log 2> /dev/null || echo 'no pkg-repo.log'))" >> "$po"
        return 0
    fi
    if [ -n "$core_check" ]; then
        cl="$(awk -v o="$core" '$1 == o { print; exit }' results/summary.txt 2> /dev/null || true)"
        case "$cl" in
            *" OK "*|*"in the repository already"*) ;;
            *) echo "PHP $v: SKIP (the core $core is not there: ${cl:-not in the queue})" >> "$po"; return 0 ;;
        esac
    fi
    r=0
    cr_run "sh tools/install-php.sh --repo '$crepo' '$v'" || r=$?
    if [ "$r" = 3 ]; then
        echo "PHP $v: SKIP (the repository has no core php of $v)" >> "$po"
    elif [ "$r" != 0 ]; then
        echo "PHP $v: FAIL (the packages did not install, exit $r: install-php-$v.log)" >> "$po"
        rc=1
    elif [ ! -f tools/check-php.sh ]; then
        echo "PHP $v: SKIP (no tools/check-php.sh)" >> "$po"
    else
        r=0
        cr_run "sh tools/check-php.sh '$v'" || r=$?
        if [ "$r" = 0 ]; then
            echo "PHP $v: OK (check-php-$v.txt)" >> "$po"
        else
            echo "PHP $v: FAIL (check-php-$v.txt, exit $r)" >> "$po"
            rc=1
        fi
        if [ -n "$(ls "$crepo"/php"$(echo "$v" | tr -d .)"-*-openssl-[0-9]*.pkg 2> /dev/null)" ]; then
            r=0
            cr_run "sh tools/install-php.sh --repo '$crepo' --openssl '$v'" || r=$?
            if [ "$r" != 0 ]; then
                echo "PHP $v, the variants with OpenSSL: FAIL (they did not install, exit $r: install-php-$v-openssl.log)" >> "$po"
                rc=1
            else
                r=0
                cr_run "CHECK_TAG=openssl sh tools/check-php.sh '$v'" || r=$?
                if [ "$r" = 0 ]; then
                    echo "PHP $v, the variants with OpenSSL: OK (check-php-$v-openssl.txt)" >> "$po"
                else
                    echo "PHP $v, the variants with OpenSSL: FAIL (check-php-$v-openssl.txt, exit $r)" >> "$po"
                    rc=1
                fi
            fi
        fi
        vs="$(echo "$v" | tr -d .)"
        if [ -n "$(ls "$crepo"/php"$vs"-redis-*-[0-9]*.pkg "$crepo"/php"$vs"-gd-t1lib-[0-9]*.pkg "$crepo"/php"$vs"-openssl-legacy-[0-9]*.pkg 2> /dev/null)" ]; then
            r=0
            cr_run "sh tools/check-variants.sh '$v'" || r=$?
            if [ "$r" = 0 ]; then
                echo "PHP $v, the packages of redis, gd and openssl with the same files: OK (check-variants-$v.txt)" >> "$po"
            else
                echo "PHP $v, the packages of redis, gd and openssl with the same files: FAIL (check-variants-$v.txt, exit $r)" >> "$po"
                rc=1
            fi
        fi
    fi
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
# a run of some of the ports only (the input ports of build-jail.yml, AZBSD_PORTS, not
# empty) says so to the tests, which then leave out what its repository has not instead
# of failing on it (AZBSD_TESTS_PARTIAL of tools/test-programs.sh; the root of the
# checks gets no variable of the job but those named: cr_run). The second part has it
# from the request of the build; the checks of the repository of main are of every port
tpart="AZBSD_TESTS_PARTIAL=${AZBSD_PORTS:+1} "
case "${AZBSD_TESTS:-all}" in
    ''|all) ;;
    changed) tests_mode=changed ;;
    *)
        tests_mode=names
        for _n in ${AZBSD_TESTS}; do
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
# before> go to <to>, the file keeps the others (by awk: head of FreeBSD takes no -n 0,
# "illegal line count", and the private results/tests/checks.txt, with no line before the
# tests, kept every line of the tests and got them once more: run 49011424802, 13.12.2026)
cut_lines() {
    [ -f "$1" ] || { : > "$3"; return 0; }
    awk -v n="$2" 'NR > n' "$1" > "$3"
    awk -v n="$2" 'NR <= n' "$1" > "$1.head" && mv "$1.head" "$1"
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
# tests_nonblocking alone does not keep the publish (it stays FAIL in the checks). Another
# status than 0 and 1 is tools/test-programs.sh stopped before its tests ended (2: a shell
# error, such as a parameter not set under set -u), with no line of a test to say so: a FAIL
# of its own (run 49412664320 of libs-official-261214 ran no test of the programs and said
# nothing of it)
nonblocking() {
    [ "$1" != 0 ] || return 0
    if [ "$1" != 1 ]; then
        _to="${tp_stop:-$(ls results/tests/test-programs.out results/tests/*/test-programs.out 2> /dev/null | head -n 1)}"
        echo "tests: FAIL (tools/test-programs.sh stopped, exit $1${_to:+: $(tail -n 1 "$_to" 2> /dev/null | cut -c1-120)})" >> results/checks.txt
        rc=1
        return 0
    fi
    _tf="$(awk '/^test [^ ]+: FAIL/ { sub(/^test /, ""); sub(/: FAIL.*/, ""); print }' results/checks.txt | sort -u | tr '\n' ' ')"
    _tb=""
    for _tn in $_tf; do
        case " ${AZBSD_TESTS_NONBLOCKING:-} " in *" $_tn "*) ;; *) _tb="$_tb $_tn" ;; esac
    done
    if [ -n "$_tf" ] && [ -z "$_tb" ] && [ -n "${AZBSD_TESTS_NONBLOCKING:-}" ]; then
        echo "tests: the FAIL of ${_tf% } does not keep the publish (tests_nonblocking: $AZBSD_TESTS_NONBLOCKING)" >> results/checks.txt
    else
        rc=1
    fi
}

# --- the checks at once (AZBSD_CHECK_ROOTS more than 1; aZ, 14.12.2026 18:19: «а почему
# тесты долго идут? параллельные тесты сделать можешь?»; run 49318325890 of 16 ports spent
# 55 minutes after its build on them, one after another: 8 on the checks of PHP, 47 on the
# tests). Each version of PHP in a root of its own ($AZBSD_CR.php<XY>: php_begin, php_end),
# up to $pslots at once; the tests of the programs in up to $tslots lanes (tests_run), which
# take their work from one queue (aZ, 15.12.2026 14:46: «и проверки ты же можешь делать в
# несколько потоков, там же по сути скачивать с разных мест уже подготовленных»): the units
# of tools/test-programs.sh --units (the tests that would get in each other's way at the
# same time in this jail, which has one 127.0.0.1 and one table of processes for every
# root: the head of tools/test-programs.sh, 5.), the longest first by their seconds; a lane
# that is free takes the next one (q_claim: one lane gets it), runs tools/test-programs.sh
# --tests <its tests> --results results/tests/<tag><k>/<n>-<unit> in its root, and takes
# the next, until none is left. So a lane that ends early takes what is left instead of
# standing idle: until 15.12.2026 the lanes had their units fixed beforehand by the seconds
# of run 49318325890, and in check 49496615604 lane 2 (curl-impersonate, servers) ended at
# 14:38:20 and stood idle while lane 1 ran hardening (9 s in that run) for more than 14
# minutes and compiler after it. The first lane, in the root of the checks ($CR) with the
# cache of pkg of the jail, takes the units that install packages of FreeBSD-ports first
# (--units: "official": the samples of ffmpeg and ImageMagick, perl, python), so that what
# they fetch stays there for the next runs; the others, each in a root of its own
# ($AZBSD_CR.<tag><k>) with a cache of pkg of its own, as the roots of PHP (cr_up: two roots
# must not fetch into one cache), take those only when no other unit is left. All of them
# at the same time; a root made as cr_up makes the root of the checks, torn down when its
# checks end. The lines go to results/checks.txt as one after another wrote them: those of
# PHP in the order of the versions before those of the tests, those of the tests in the
# order of the plan (merge_lines). The room: a root takes room in the tmpfs of the work
# directory, about
# $lane_kb KB a lane of the tests (every package of the tests and their data: the root of
# the checks of run 49336576718 took 7.8 GB, 14.12.2026) and $php_kb KB a version of PHP;
# budget gives no more lanes and versions at once than the room there allows (the tmpfs
# of 16 GB of the jail azcheck: one lane), and the lanes first (the tests take longest).
#
# A run of tools/test-programs.sh (tests/ports/test-programs.sh of azsupport/azsupport, as
# at its commit 9dcabe5b2 of 15.12.2026; its head, 2. and 3.), the same whatever --tests
# says: at its start the repository as "azbuild" of pkg (pkg update -f), the samples of the
# tests asked for that read them (only the unit "samples" has such), pkg autoremove and
# pkgconf, then pkg install -f of the packages of every test ("the packages go in as for
# all of them"), pkg install -f -r azbuild of each installed package of the repository that
# came from another one, a pkg query of each package, and the list of the official packages
# in the places of ours; then its tests, in their order; at its end nothing is taken away:
# what its tests installed stays, and what they started and did not stop runs on (the
# leftovers). Its results go to its --results directory: its lines appended to checks.txt
# and tests/checks.txt, test-programs.log and the logs of the installs written anew,
# <test>-results/ and <test>-test.log of its tests. Several runs one after another in one
# root are safe: each puts every package of every test back first (pkg install -f takes
# away what a test put in the place of one of them: node18 that of node24, opensearch219
# and opensearch211 that of opensearch217, the Dashboards 2.19 those of 2.17, ImageMagick6
# and ImageMagick7 that of ImageMagick67; and installs again what the test of node18
# deleted), and a server a test left running holds only ports of its own unit, which no
# other unit uses; each run has a directory of results of its own, so none writes over the
# logs of another, and their lines and statuses add up here (tests_run). What it costs: its
# start, whatever its tests: from its first line to its first test 109 and 108 s in the two
# lanes of check 49553123535 (15.12.2026, fresh roots, no samples asked for), 120 s in lane
# 2 of run 49376296877, 92 s of them the pkg install -f. A queue of U units in L lanes pays
# that U times instead of L, about (U - L) x 110 s more in all than lanes fixed beforehand,
# which what a lane takes over from another has to make up for; the line of each lane says
# what the start cost each of its units ("first test after N s", from the start of the run;
# a run in a root that a run before used installs every package again: not measured yet).
roots="${AZBSD_CHECK_ROOTS:-1}"
case "$roots" in ''|*[!0-9]*) roots=1 ;; esac
[ "$roots" -ge 1 ] || roots=1
lmax="${AZBSD_TEST_LANES:-2}"
case "$lmax" in ''|*[!0-9]*) lmax=2 ;; esac
[ "$lmax" -ge 1 ] || lmax=1
lane_kb=$((9 * 1048576)); php_kb=1048576
tslots=1; pslots=1
pvs=""; php_pid=""; php_t0=0; n_php=0; nl=1; lane_pids=""; room_pid=""; qd=""; tlog=""; tp_stop=""
gb() { awk -v k="$1" 'BEGIN { printf "%.1fG", k / 1048576 }'; }
# budget: the lanes of the tests (tslots) and the versions of PHP (pslots) at once, by
# $roots and the room in the tmpfs of the roots now; with one root (or no room for more)
# 1 and 1: every check in the root of the checks, one after another, as before
budget() {
    tslots=1; pslots=1
    [ "$roots" -gt 1 ] || return 0
    _free="$(df -kP "${AZBSD_CR%/*}" 2> /dev/null | awk 'NR == 2 { print $4 }')"
    case "$_free" in ''|*[!0-9]*) _free=0 ;; esac
    tslots=$((_free / lane_kb))
    [ "$tslots" -le "$lmax" ] || tslots="$lmax"
    [ "$tslots" -le $((roots - 1)) ] || tslots=$((roots - 1))
    [ "$tslots" -ge 1 ] || tslots=1
    pslots=$(( (_free - tslots * lane_kb) / php_kb ))
    [ "$pslots" -le $((roots - tslots)) ] || pslots=$((roots - tslots))
    [ "$pslots" -ge 1 ] || pslots=1
    say "the roots of the checks: up to $roots at once (AZBSD_CHECK_ROOTS); $(gb "$_free") free in the tmpfs of the roots: up to $tslots lanes of the tests and $pslots versions of PHP at once"
}
# insert_lines <file> <line> <lines>: the lines of the file <lines> into <file> after its
# line <line>, before those after it
insert_lines() {
    [ -s "$3" ] || return 0
    { awk -v n="$2" 'NR <= n' "$1" 2> /dev/null; cat "$3"; awk -v n="$2" 'NR > n' "$1" 2> /dev/null; } > "$1.ins" && mv "$1.ins" "$1"
}
# root_end <what> <start>: before a root of its own of the checks at once ($CR) goes: what
# its checks left running there (listed with the private results of the tests, killed by
# cr_down, counted in the line of the leftovers: $tmp/left.extra), and the room it took and
# its seconds ($tmp/roots.txt, into results/tests/check-roots.txt)
root_end() {
    _lp="$(procstat -f -a 2> /dev/null | awk -v d="$CR" '$3 == "root" && ($NF == d || index($NF, d "/") == 1) { print $1 }' | sort -u | tr '\n' ' ')"
    if [ -n "$_lp" ]; then
        mkdir -p results/tests
        # shellcheck disable=SC2086
        { echo "== $1 ($CR)"; ps -o pid,ppid,etime,command -p "$(echo $_lp | tr ' ' ',')" 2>&1; } > "$tmp/left.${CR##*/}"
        # in one write, not mixed with the lines of the other roots
        cat "$tmp/left.${CR##*/}" >> results/tests/leftovers.txt
        # shellcheck disable=SC2086
        echo $_lp | wc -w | tr -d ' ' >> "$tmp/left.extra"
    fi
    echo "$1: $(du -sxk "$CR" 2> /dev/null | cut -f 1) KB at its end, $(($(date +%s) - $2)) s ($CR)" >> "$tmp/roots.txt"
}
# php_root <version>: the checks of PHP of a version in a root of its own, their lines into
# $tmp/php/<version>.txt, their output (into the log of the job, as one after another) into
# $tmp/php/<version>.out, their status into $tmp/php/<version>.rc
php_root() {
    _f="$tmp/php/$1"
    CR="$AZBSD_CR.php$(echo "$1" | tr -d .)"
    cr_cache=own
    rc=0
    _t="$(date +%s)"
    : > "$_f.txt"
    {
        if cr_up; then
            php_one "$1" "$_f.txt"
            root_end "PHP $1" "$_t"
        else
            echo "PHP $1: FAIL (no root of the checks for it)" >> "$_f.txt"
            rc=1
        fi
        cr_down || echo "the root of the checks of PHP $1: not torn down (the next job does it)"
    } > "$_f.out" 2>&1
    echo "$rc" > "$_f.rc"
}
# php_running: how many of the roots of PHP started have not ended
php_running() {
    _n=0
    for _s in "$tmp"/php/*.started; do
        [ -e "$_s" ] || continue
        [ -e "${_s%.started}.ended" ] || _n=$((_n + 1))
    done
    echo "$_n"
}
# php_begin <versions>: the checks of PHP of these versions: at once (more than one root:
# pslots or tslots more than 1), each in a root of its own, up to $pslots at once, in the
# background; else in the root of the checks, one after another, now. Their lines wait in
# $tmp/php.lines for php_end
php_begin() {
    # shellcheck disable=SC2086
    pvs="$(printf '%s\n' $1 | grep -E '^[0-9]\.[0-9]$' | sort -u | tr '\n' ' ')"
    php_pid=""; n_php=0
    mkdir -p "${tmp:?}/php"
    rm -f "${tmp:?}"/php/*
    : > "$tmp/php.lines"
    [ -n "$pvs" ] || return 0
    php_t0="$(date +%s)"
    if [ "$pslots" -le 1 ] && [ "$tslots" -le 1 ]; then
        for _pv in $pvs; do php_one "$_pv" "$tmp/php.lines"; done
        return 0
    fi
    say "the checks of PHP ${pvs% }: each version in a root of its own, up to $pslots at once"
    (
        for _pv in $pvs; do
            while [ "$(php_running)" -ge "$pslots" ]; do sleep 2; done
            : > "$tmp/php/$_pv.started"
            ( php_root "$_pv"; : > "$tmp/php/$_pv.ended" ) &
        done
        wait
        date +%s > "$tmp/php/end"
    ) &
    php_pid=$!
}
# php_end <line>: the checks of php_begin ended; their lines, in the order of the versions,
# into results/checks.txt after its line <line> (before the lines of the tests written after
# them), n_php their number; their output into the log; rc 1 when one failed
php_end() {
    if [ -n "$php_pid" ]; then
        wait "$php_pid"
        php_pid=""
        for _pv in $pvs; do
            cat "$tmp/php/$_pv.out" 2> /dev/null
            if [ -s "$tmp/php/$_pv.txt" ]; then
                cat "$tmp/php/$_pv.txt" >> "$tmp/php.lines"
            else
                echo "PHP $_pv: FAIL (its checks did not end)" >> "$tmp/php.lines"
            fi
            [ "$(cat "$tmp/php/$_pv.rc" 2> /dev/null)" = 0 ] || rc=1
        done
        # their own seconds, to the end of the last of them ($tmp/php/end of php_begin), not
        # to now: php_end comes after the tests (run 49376296877 said 1343 s of the checks of
        # PHP that took 84-86 s each at once, results/tests/check-roots.txt)
        _pe="$(cat "$tmp/php/end" 2> /dev/null)"
        case "$_pe" in ''|*[!0-9]*) _pe="$(date +%s)" ;; esac
        say "the checks of PHP ${pvs% }: $((_pe - php_t0)) s, at once"
    fi
    n_php="$(nlines "$tmp/php.lines")"
    insert_lines results/checks.txt "$1" "$tmp/php.lines"
    : > "$tmp/php.lines"
}
# tests_queue <names>: the queue of the tests named, $qd/queue, for the lanes of tests_run:
# their units (tools/test-programs.sh --units: "<test> <unit> <seconds> official|-" a line;
# a test it does not name is a unit by itself, of 30 s), the longest first by the seconds of
# their tests (of two as long, the one first in the plan), a line each: "<n> <unit>
# <seconds> official|- <its tests in the order given>" (official: one of its tests installs
# packages of FreeBSD-ports through pkg); nl the lanes, tslots but no more than the units.
# 1 (and nl 1) when the tests go in one lane: tslots 1, one unit, or no units (a
# tools/test-programs.sh of before)
tests_queue() {
    nl=1
    [ "$tslots" -gt 1 ] || return 1
    if ! sh tools/test-programs.sh --units "$tmp/units.txt" > "$tmp/units.out" 2>&1 || [ ! -s "$tmp/units.txt" ]; then
        say "the tests in one lane: no units of tools/test-programs.sh ($(tail -n 1 "$tmp/units.out" 2> /dev/null | cut -c1-120))"
        return 1
    fi
    rm -rf "${qd:?}" && mkdir -p "$qd" || return 1
    _nu="$(awk -v names="$1" -v q="$qd/queue" '
        { u[$1] = $2; w[$1] = $3; if ($4 == "official") o[$1] = 1 }
        END {
            n = split(names, t, " ")
            for (i = 1; i <= n; i++) {
                k = (t[i] in u) ? u[t[i]] : t[i]
                if (!(k in uw)) { un[++nu] = k; uw[k] = 0; uo[k] = 0; ut[k] = "" }
                uw[k] += (t[i] in w) ? w[t[i]] : 30
                if (t[i] in o) uo[k] = 1
                ut[k] = ut[k] " " t[i]
            }
            for (j = 1; j <= nu; j++) {
                b = 0
                for (i = 1; i <= nu; i++) if (!(i in put) && (b == 0 || uw[un[i]] > uw[un[b]])) b = i
                put[b] = 1
                print j, un[b], uw[un[b]], (uo[un[b]] ? "official" : "-") ut[un[b]] > q
            }
            print nu + 0
        }' "$tmp/units.txt")"
    case "$_nu" in ''|*[!0-9]*) _nu=0 ;; esac
    nl="$tslots"
    [ "$nl" -le "$_nu" ] || nl="$_nu"
    [ "$nl" -gt 1 ] || { nl=1; return 1; }
    return 0
}
# q_claim <lane>: the next unit of the queue $qd for the lane <lane>, claimed: the first one
# not claimed yet, those whose tests install packages of FreeBSD-ports first for the lane 1
# and last for the others; the claim is the directory <n>.claim, which one lane alone can
# make; the line of the unit on the standard output, 1 when none is left
q_claim() {
    for _qi in $(awk -v k="$1" '{ if (($4 == "official") == (k == 1)) a = a " " $1; else b = b " " $1 } END { print a b }' "$qd/queue"); do
        mkdir "$qd/$_qi.claim" 2> /dev/null || continue
        awk -v i="$_qi" '$1 == i { print; exit }' "$qd/queue"
        return 0
    done
    return 1
}
# lsay <words>: say, and the same line into $tlog (results/tests/<tag>s.txt, private: the
# queue of the tests, what each lane took and when, how each lane ended)
lsay() { _m="$(say "$*")"; echo "$_m"; echo "$_m" >> "$tlog"; }
# lane_one <tag><k> <n>-<unit> <names>: tools/test-programs.sh of a unit in the root $CR, its
# results and its output in results/tests/<tag><k>/<n>-<unit>/; lo_rc its status, lo_s its
# seconds, lo_h the time it began, lo_first its seconds before its first test ("-": none
# began)
lane_one() {
    _d="results/tests/$1/$2"
    mkdir -p "$_d"
    lo_h="$(date +%H:%M:%S)"; _t="$(date +%s)"
    lo_rc=0
    cr_run "${tpart}sh tools/test-programs.sh --repo '$crepo' --tests '$3' --results '$ws/$_d'" > "$_d/test-programs.out" 2>&1 || lo_rc=$?
    lo_s=$(($(date +%s) - _t))
    # the first line of a test in its output ("<script>-test.sh (<test>)", or "test <test>:"
    # of one that did not run), by the time tools/test-programs.sh puts on each of its lines
    lo_first="$(awk -v h="$lo_h" '
        function sod(s, a) { split(s, a, ":"); return a[1] * 3600 + a[2] * 60 + a[3] }
        /^\[test-programs [0-9][0-9]:[0-9][0-9]:[0-9][0-9]\] ([^ ]+-test\.sh \(|test [^ ]+: )/ {
            d = sod(substr($2, 1, 8)) - sod(h); if (d < 0) d += 86400; print d; f = 1; exit
        }
        END { if (!f) print "-" }' "$_d/test-programs.out" 2> /dev/null)"
    [ -n "$lo_first" ] || lo_first=-
}
# lane_run <tag> <k>: the lane k in the root $CR: a unit of the queue at a time (q_claim) by
# lane_one, until none is left; a line a unit in results/tests/<tag><k>/units.txt: "<n>
# <unit> <status> <seconds> <seconds before its first test> <time it began> <its tests>";
# the status of the lane (1 when a unit says 1, else the first other than 0 one says) and
# its seconds in $tmp/<tag><k>.rc
lane_run() {
    _ll="$1$2"; _lk="$2"
    _lt0="$(date +%s)"; _lx=0; _lc=0
    while _lq="$(q_claim "$_lk")"; do
        _lu="${_lq#* }"; _lu="${_lu%% *}"
        _ln="${_lq#* * * * }"
        _lc=$((_lc + 1))
        if [ "$_ln" = "$_lu" ]; then lsay "lane $_lk: $_lu"; else lsay "lane $_lk: $_lu ($_ln)"; fi
        lane_one "$_ll" "$_lc-$_lu" "$_ln"
        echo "$_lc $_lu $lo_rc $lo_s $lo_first $lo_h $_ln" >> "results/tests/$_ll/units.txt"
        case "$lo_rc" in
            0) ;;
            1) _lx=1 ;;
            *) [ "$_lx" != 0 ] || _lx="$lo_rc" ;;
        esac
    done
    echo "$_lx $(($(date +%s) - _lt0))" > "$tmp/$_ll.rc"
}
# tests_run <output> <tag> [<names>]: the tests of tools/test-programs.sh, every test or
# those named: in the root of the checks (run_tests), or in lanes at once that take the
# units of the queue of tests_queue one at a time (lane_run); then, lane after lane and in
# each the units in the order it took them, their lines into results/checks.txt and
# results/tests/checks.txt (a line of no test asked for, such as "test programs: FAIL" of
# a catalog that did not update, which each run writes: once), the outputs of each test
# (<test>-results, <test>-test.log) into results/tests/ as one after another leaves them,
# the rest of each run in results/tests/<tag><k>/<n>-<unit>/; the status as that of
# tools/test-programs.sh (1: a test failed)
tests_run() {
    _o="$1"; _tag="$2"; qd="$tmp/q.$2"
    if [ $# -lt 3 ] || ! tests_queue "$3"; then
        if [ $# -ge 3 ]; then run_tests "$_o" "$3"; else run_tests "$_o"; fi
        return
    fi
    tlog="results/tests/${_tag}s.txt"
    : > "$tlog"
    lsay "the tests in $nl lanes at once, a unit at a time from a queue of $(nlines "$qd/queue") (the longest first, by the seconds of run 49318325890; lane 1 takes those that install packages of FreeBSD-ports first, the other lanes last): $(awk '{ t = ""; for (i = 5; i <= NF; i++) t = t (i > 5 ? " " : "") $i
        printf "%s%s%s %s s%s", (NR > 1 ? ", " : ""), $2, (t == $2 ? "" : " (" t ")"), $3, ($4 == "official" ? " official" : "") }' "$qd/queue")"
    lane_pids=""
    k=1
    while [ "$k" -le "$nl" ]; do
        _l="$_tag$k"
        rm -f "$tmp/$_l.rc" "$tmp/$_l.note"
        if [ -e "results/tests/$_l" ]; then mv "results/tests/$_l" "results/tests/$_l.before-$$"; fi
        mkdir -p "results/tests/$_l"
        : > "results/tests/$_l/units.txt"
        if [ "$k" = 1 ]; then
            lane_run "$_tag" 1 &
        else
            (
                CR="$AZBSD_CR.$_l"
                cr_cache=own
                _t0="$(date +%s)"
                if cr_up; then
                    lane_run "$_tag" "$k"
                    root_end "lane $k of the tests" "$_t0"
                else
                    # no unit taken: the lanes with a root take them all
                    echo "checks: WARN (no root of the checks for the lane $k of the tests: the other lanes took its units)" > "$tmp/$_l.note"
                    echo "0 0" > "$tmp/$_l.rc"
                fi
                cr_down > /dev/null 2>&1 || echo "the root of the checks of the lane $k: not torn down (the next job does it)"
            ) &
        fi
        lane_pids="$lane_pids $!"
        k=$((k + 1))
    done
    # shellcheck disable=SC2086
    wait $lane_pids
    lane_pids=""
    _r=0
    : > "$tmp/$_tag.pub"; : > "$tmp/$_tag.priv"
    k=1
    while [ "$k" -le "$nl" ]; do
        _l="$_tag$k"
        _x="$(cut -d ' ' -f 1 "$tmp/$_l.rc" 2> /dev/null)"
        cat "$tmp/$_l.note" >> "$tmp/$_tag.pub" 2> /dev/null
        _us=""
        while read -r _c _u _ux _uts _uf _; do
            _d="results/tests/$_l/$_c-$_u"
            cat "$_d/checks.txt" >> "$tmp/$_tag.pub" 2> /dev/null
            cat "$_d/tests/checks.txt" >> "$tmp/$_tag.priv" 2> /dev/null
            for _f in "$_d"/tests/*-results "$_d"/tests/*-test.log; do
                [ -e "$_f" ] || continue
                [ -e "results/tests/${_f##*/}" ] || mv "$_f" results/tests/
            done
            # the output of a run that stopped before its tests ended: its last line in that
            # of nonblocking
            case "$_ux" in 0|1) ;; *) [ -n "$tp_stop" ] || tp_stop="$_d/test-programs.out" ;; esac
            if [ "$_uf" = - ]; then _uf="no test began"; else _uf="first test after $_uf s"; fi
            _us="$_us${_us:+, }$_u (exit $_ux, $_uts s, $_uf)"
        done < "results/tests/$_l/units.txt"
        case "$_x" in
            0) ;;
            1) _r=1 ;;
            ''|*[!0-9]*) _r=1; _x="none (it did not end)" ;;
            *) [ "$_r" = 1 ] || _r="$_x" ;;
        esac
        lsay "lane $k: exit $_x, $(cut -s -d ' ' -f 2 "$tmp/$_l.rc" 2> /dev/null) s; units: ${_us:-none}"
        k=$((k + 1))
    done
    for _f in pub:results/checks.txt priv:results/tests/checks.txt; do
        awk -v names=" $3 " '{ k = $2; sub(/:$/, "", k) } ($1 == "test" && index(names, " " k " ")) || !s[$0]++' \
            "$tmp/$_tag.${_f%%:*}" >> "${_f#*:}"
    done
    return "$_r"
}
# room_watch: the room in the tmpfs of the roots every 15 s ("<time> <KB used> <KB free>"),
# in the background while the checks run at once; check_roots: what the roots of their own
# took (root_end) and the least room left, into results/tests/check-roots.txt (private)
room_watch() {
    while :; do
        df -kP "${AZBSD_CR%/*}" 2> /dev/null | awk -v t="$(date '+%H:%M:%S')" 'NR == 2 { print t, $3, $4 }'
        sleep 15
    done
}
room_begin() {
    [ "$tslots" -gt 1 ] || [ "$pslots" -gt 1 ] || return 0
    room_watch > "$tmp/room.txt" 2> /dev/null &
    room_pid=$!
}
check_roots() {
    if [ -n "${room_pid:-}" ]; then kill "$room_pid" 2> /dev/null; room_pid=""; fi
    [ -s "$tmp/roots.txt" ] || [ -s "$tmp/room.txt" ] || return 0
    mkdir -p results/tests
    {
        echo "the checks at once: up to $roots roots (AZBSD_CHECK_ROOTS): $tslots lanes of the tests and $pslots versions of PHP at once"
        cat "$tmp/roots.txt" 2> /dev/null
        awk 'NR == 1 || $3 < m { m = $3; u = $2; t = $1 } END { if (NR) printf "the tmpfs of the roots: the least free %.1fG (%.1fG used) at %s, of %d looks every 15 s\n", m / 1048576, u / 1048576, t, NR }' "$tmp/room.txt" 2> /dev/null
    } >> results/tests/check-roots.txt
}
# par_stop: what the checks at once left (the trap): their processes outside the roots
# that still run (the pids of those that ended are cleared: no other process of the jail
# that got the pid of one is killed), then the roots of their own
par_stop() {
    # shellcheck disable=SC2086
    for _p in $php_pid $lane_pids $room_pid; do kill "$_p" 2> /dev/null; done
    [ -n "${AZBSD_CR:-}" ] || return 0
    for _r in "$AZBSD_CR".*; do
        [ -d "$_r" ] || continue
        (CR="$_r"; cr_down) > /dev/null 2>&1
    done
}

# state_update <mode> <exit status of the tests>: what this run found of the tests, for
# the state of the level ($st/tests-state-update.txt, which state-push applies): "t ..."
# of each test that passed (its line of state.txt of the plan), "fail <test>" of each
# that failed, "last" and, when every test ran, none failed and the tests ended well,
# "full": <commit of the tests> <run> <UTC time> <mode>. Only of the repository of main
# and of the tests of main (AZBSD_TESTS_REF: the tests of a branch are not the state)
state_update() {
    [ -n "$st" ] && [ -s "$sdir/state.txt" ] || return 0
    [ "${AZBSD_TESTS_REF:-main}" = main ] || return 0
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
    budget
    if ! cr_up; then
        echo "checks: FAIL (no root of the checks)" >> results/checks.txt
        return 1
    fi
    # the versions of PHP to check: as build-jail.yml (those a package of this run or of a
    # draft is of, and the input php_checks), and with tests=changed those of the packages
    # new against the release
    pv="$({ awk '$1 ~ /\// && $2 == "OK" { print $3 }' results/summary.txt 2> /dev/null; cat drafts-packages.txt 2> /dev/null; } | sed -n -E 's/^(mod_)?php([0-9])([0-9])-.*/\2.\3/p')"
    case " ${AZBSD_PHP_CHECKS:-} " in
        *" all "*) pv="$pv $(ls "$crepo" 2> /dev/null | sed -n -E 's/^php([0-9])([0-9])-[0-9][^/]*\.pkg$/\1.\2/p')" ;;
        *) pv="$pv ${AZBSD_PHP_CHECKS:-}" ;;
    esac
    if [ ! -f tools/test-programs.sh ]; then
        n0="$(nlines results/checks.txt)"
        php_begin "$pv"
        php_end "$n0"
        echo "programs: SKIP (no tools/test-programs.sh: the tests of azsupport/azsupport were not fetched)" >> results/checks.txt
        leftovers ""
        cr_down || echo "the root of the checks: not torn down (the next job does it)"
        return "$rc"
    fi
    mkdir -p results/tests
    if ! make_plan; then
        # no plan: every test here in the root of the checks, as before (the checks of PHP at
        # the same time in their own roots, with more than one)
        echo "tests: every test, in this job (no plan of tools/test-programs.sh: $(tail -n 1 "$sdir/plan.out" 2> /dev/null | cut -c1-120))" >> results/checks.txt
        n0="$(nlines results/checks.txt)"
        room_begin
        php_begin "$pv"
        r=0
        run_tests results/tests/test-programs.out || r=$?
        php_end "$n0"
        nonblocking "$r"
        leftovers ""
        check_roots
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
    if [ -n "${AZBSD_SPLIT_CHECKS:-}" ]; then
        partner="${AZBSD_CHECK_RUNNER:-}"
        me="${AZBSD_RUNNER:-${RUNNER_NAME:-}}"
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
            echo "repo=$repo_real"; echo "world=$AZBSD_WORLD"
            echo "world_stamp=$(sed -n '1s/ [^ ]*$//p' "$AZBSD_WORLD/.az-world" 2> /dev/null)"
            echo "tests_commit=$tc"; echo "tests=$run2"; echo "partial=${AZBSD_PORTS:+1}"; echo "roots=$roots"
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
    # second part); with more than one root, the checks of PHP in their own roots and the
    # tests in lanes, all at the same time (the checks at once)
    n0="$(nlines results/checks.txt)"; p0="$(nlines results/tests/checks.txt)"
    room_begin
    php_begin "$pv"
    r1=0
    if [ -n "$split" ]; then names="$run1"; else names="$(plan_names any run)"; fi
    if [ -n "$names" ]; then
        tests_run results/tests/test-programs.out lane "$names" || r1=$?
    else
        say "no test of the plan to run here"
    fi
    php_end "$n0"
    n0=$((n0 + n_php))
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
                    tests_run results/tests/test-programs-part2.out part2-lane "$run2" || r2=$?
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
    [ "$mrc" = 0 ] || rc=1
    r="$r1"; [ "$r2" = 0 ] || r="$r2"
    [ "$r1" = 1 ] || [ "$r2" = 1 ] && r=1
    # the line of tests_nonblocking before that of the leftovers, as build-jail.yml had them
    nonblocking "$r"
    cat "$tmp/left1" >> results/checks.txt 2> /dev/null
    # the state of the tests of the level: of the repository of main alone
    if [ "${GITHUB_REF_NAME:-}" = main ]; then state_update "$tests_mode" "$((r + mrc))"; fi
    check_roots
    cr_down || echo "the root of the checks: not torn down (the next job does it)"
    [ -z "$H" ] || rm -rf "$H"
    rm -rf "$tmp"
    return "$rc"
}

cmd_part() {
    rc=0
    hn="${AZBSD_HANDOFF:-}"
    case "$hn" in
        *[!0-9a-z-]*|'') echo "::error title=checks::not a directory of the two parts: $hn"; return 2 ;;
    esac
    H="$hbase/$hn"
    if [ ! -f "$H/request" ]; then
        echo "::notice title=checks::no $hn here: the build took the second part itself, or this is not the second runner of its server"
        return 0
    fi
    val() { sed -n "s/^$1=//p" "$H/request" | head -n 1; }
    [ "$(val level)" = "$level" ] && [ "$(val sha)" = "${AZBSD_SHA:-}" ] || { echo "::error title=checks::the request of $hn is of another level or commit"; return 1; }
    crepo="$(val repo)"; repo_real="$crepo"
    AZBSD_WORLD="$(val world)"
    names="$(val tests)"
    tpart="AZBSD_TESTS_PARTIAL=$(val partial | tr -cd 1) "
    # the checks at once: the roots of the build (its AZBSD_CHECK_ROOTS), as the room of
    # this jail allows (budget)
    roots="$(val roots)"
    case "$roots" in ''|*[!0-9]*) roots=1 ;; esac
    [ "$roots" -ge 1 ] || roots=1
    if [ ! -f "$crepo/meta.conf" ] || [ ! -x "$AZBSD_WORLD/bin/sh" ] ||
        [ "$(sed -n '1s/ [^ ]*$//p' "$AZBSD_WORLD/.az-world" 2> /dev/null)" != "$(val world_stamp)" ]; then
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
    echo "${AZBSD_RUNNER:-${RUNNER_NAME:-the-second-runner}} $(date -u +%s)" > "$H/claim/by"
    t0="$(date +%s)"
    mkdir -p results/tests
    : > results/checks.txt
    tmp="$(mktemp -d "${TMPDIR:-/tmp}/jail-checks.XXXXXX")" || return 1
    budget
    r=0
    if cr_up; then
        room_begin
        tests_run results/tests/test-programs.out lane "$names" || r=$?
        leftovers " (the second part)"
        check_roots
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
    tpart="AZBSD_TESTS_PARTIAL= "
    core_check=""
    crepo="${AZBSD_REPO:-}"
    [ -n "$crepo" ] && [ -f "$crepo/meta.conf" ] || { echo "::error title=checks::no catalog in the repository ${crepo:-given}"; return 1; }
    repo_real="$(realpath "$crepo")" || return 1
    crepo="$repo_real"
    tmp="$(mktemp -d "${TMPDIR:-/tmp}/jail-checks.XXXXXX")" || return 1
    budget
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
    case " ${AZBSD_PHP_CHECKS:-all} " in
        *" none "*) pv="" ;;
        *" all "*) pv="$(ls "$crepo" 2> /dev/null | sed -n -E 's/^php([0-9])([0-9])-[0-9][^/]*\.pkg$/\1.\2/p')" ;;
        *) pv="${AZBSD_PHP_CHECKS:-}" ;;
    esac
    # the checks of PHP: with more than one root at the same time as the tests, their lines
    # before those of the tests (php_end)
    np0="$(nlines results/checks.txt)"
    room_begin
    php_begin "$pv"
    if [ ! -f tools/test-programs.sh ]; then
        php_end "$np0"
        echo "programs: SKIP (no tools/test-programs.sh: the tests of azsupport/azsupport were not fetched)" >> results/checks.txt
        rc=1
    elif ! make_plan; then
        echo "tests: every test (no plan of tools/test-programs.sh: $(tail -n 1 "$sdir/plan.out" 2> /dev/null | cut -c1-120))" >> results/checks.txt
        r=0
        run_tests results/tests/test-programs.out || r=$?
        php_end "$np0"
        nonblocking "$r"
    else
        nrun="$(plan_names any run | wc -w | tr -d ' ')"; nskip="$(plan_names any skip | wc -w | tr -d ' ')"
        [ "$nskip" = 0 ] || echo "tests: $nrun of $((nrun + nskip)) by the plan (tests=${AZBSD_TESTS:-all}; the others SKIP)" >> results/checks.txt
        n0="$(nlines results/checks.txt)"; p0="$(nlines results/tests/checks.txt)"
        r=0
        names="$(plan_names any run)"
        [ -z "$names" ] || tests_run results/tests/test-programs.out lane "$names" || r=$?
        php_end "$np0"
        n0=$((n0 + n_php))
        cut_lines results/checks.txt "$n0" "$tmp/t.pub"
        cut_lines results/tests/checks.txt "$p0" "$tmp/t.priv"
        merge_lines "$tmp/t.pub" "$tmp/t.priv"
        [ "$mrc" = 0 ] || rc=1
        nonblocking "$r"
        # the state of the tests of the level: of the repository of main alone
        case "$crepo" in */repo/main/*) state_update "$tests_mode" "$((r + mrc))" ;; esac
    fi
    leftovers ""
    check_roots
    cr_down || echo "the root of the checks: not torn down (the next job does it)"
    rm -rf "$tmp"
    return "$rc"
}

# the plan alone: the root of the checks, tools/test-programs.sh --plan in it, the root
# away; the names of the tests to run on the standard output
cmd_plan() {
    rc=0
    crepo="${AZBSD_REPO:-repo}"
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
        [ -n "$level" ] && [ -n "$CR" ] || { echo "jail-checks.sh $cmd: AZBSD_CPUTYPE and AZBSD_CR are to be set" >&2; exit 2; }
        if [ "$cmd" != part ]; then
            [ -n "${AZBSD_WORLD:-}" ] && [ -x "$AZBSD_WORLD/bin/sh" ] || { echo "jail-checks.sh $cmd: no world of the level (AZBSD_WORLD)" >&2; exit 2; }
        fi
        # what a job before left of the roots of the checks at once (stopped), before any
        # root here; the same at the end of this one
        par_stop
        trap 'par_stop; cr_down > /dev/null 2>&1' EXIT
        "cmd_$cmd"
        exit $?
        ;;
    release-list) cmd_release_list "${2:-}"; exit $? ;;
    state-fetch) cmd_state_fetch; exit 0 ;;
    state-push) cmd_state_push; exit 0 ;;
    *) sed -n '/^# Usage/,/^# Environment/p' "$0" | sed '$d; s/^# \{0,1\}//' >&2; exit 2 ;;
esac
