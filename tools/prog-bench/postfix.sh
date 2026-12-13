# SPDX-License-Identifier: BSD-2-Clause
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
# tools/prog-bench/postfix.sh: the group postfix of tools/prog-bench.sh (sourced by it): Postfix
# 3.11.8 alone, its build and its benchmark of the group mail (tools/prog-bench/mail.sh, whose
# functions it takes): mail/postfix had no measurement (the one of the group mail, run
# 45918232254 of 27.11.2026, stopped at its postfix-install), and the compiler of a port of the
# tree is chosen by one (aZ, 08.12.2026 11:06: «или может ты для новых портов не делаешь замеры
# и флаги не ставишь?»).

# shellcheck disable=SC1091
. "$top/tools/prog-bench/mail.sh"

g_progs="postfix"

g_need() {
    need pcre2
}

g_build() {
    set_cc "$1"
    postfix_fetch
    postfix_build "$1"
}

g_keep() { echo "$W/postfix-$1"; }

g_bench() {
    pbrd
    postfix_users
    postfix_ss
    for r in $(seq 1 "$rounds"); do
        say "postfix: round $r of $rounds"
        for v in $(order "$r"); do
            postfix_round "$v"
        done
    done
}
