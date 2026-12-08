#!/bin/sh
# azsupport-renames.sh - move a server to the names of the packages of azsupport of 21.11.2026: the
# version first, as php84 and php84-gd (phpXY-fpm, phpXY-cgi, node24-npm, ruby34 ...),
# the modules of Apache with the Apache first (apache24-phpXY, before mod_phpXY;
# apache24-mod_fastcgi ...), and the FPM and the CGI of PHP packages of their own
# (phpXY-fpm with the rc.d script phpXY_fpm, phpXY-cgi), out of the core phpXY; and to
# those of 07.12.2026, the packages renamed in place in the database of pkg (pkg set, as
# README.md of azsupport/ports gives it): nginx-devel and its modules nginx-devel-<module> as
# nginx and nginx-<module>, elasticsearch6 and kibana6 as elasticsearch68 and kibana68,
# php56-phpmyadmin as php56-phpmyadmin49, phpXY-phpmyadmin as phpXY-phpmyadmin52, rocketchat8
# as rocketchat89, and the new directories of the ports of apache24-phpXY (www/apache24-phpXY,
# before www/mod_phpXY) and of virtualbox72, -kmod and -additions (emulators/virtualbox72...,
# before emulators/virtualbox-ose-72...), whose names stay; and to those of 08.12.2026, the
# ports named in lower case, in place as well: ImageMagick6, ImageMagick7, ImageMagick67,
# GraphicsMagick and p5-SNMP_Session as imagemagick6, imagemagick7, imagemagick67,
# graphicsmagick and p5-snmp_session (graphics/imagemagick6 ... net-mgmt/p5-snmp_session).
#
# Usage (as root, FreeBSD, the repository azsupport configured):
#   sh azsupport-renames.sh            what it would do; nothing is changed
#   sh azsupport-renames.sh --apply    do it
#
# What it does, in this order:
#   1. pkg update -r azsupport, in both modes (it changes no package);
#   2. the packages of the repository azsupport installed under an old name: the new name
#      for each (a package of another repository under an old name is left alone:
#      the official ruby is not ours);
#   2b. the names and directories of 07.12.2026 and 08.12.2026: a package of azsupport installed
#      under its old name or origin (pkg info -e, so that a second run renames nothing again; the
#      package of FreeBSD of the same old name, ImageMagick7, is not ours), when no other
#      installed package has the old name or origin in its own (pkg set -p replaces a part: it
#      would rename that one too); rocketchat8: rocketchat8.conf copied to rocketchat89.conf
#      when there is none, and Rocket.Chat stopped when it runs (its rc.d script rocketchat8
#      goes with the old package), started again as rocketchat89;
#   3. PHP XY of azsupport with the FPM or the CGI in its core (sbin/php-fpmXY, bin/php-cgiXY,
#      etc/rc.d/php_fpmXY): phpXY-fpm when rc.conf enables php_fpmXY (or profiles of it),
#      it runs or a file names sbin/php-fpmXY; phpXY-cgi when php-cgiXY runs or a file
#      names it: a file of /etc or /usr/local/etc (spawn-fcgi, the FastCGI of Apache), a
#      crontab, or a wrapper of a site with it on its #! line (the php-bin/php of
#      suexec), a small file at most 4 levels under /var/www, /home or /usr/local/www;
#      the php-fpm of the old rc.d script php_fpmXY stopped when it runs (with its
#      profiles), started again as phpXY_fpm;
#   4. pkg set -p -o and -n of 2b, pkg upgrade -r azsupport (the core of PHP without its FPM and
#      CGI; the packages of 2b under their new names), then pkg install -r azsupport of the new
#      names of 2 (pkg takes the packages of the old names away: the same files); pkg asks
#      before each;
#   5. in the files of 3, php-cgiXY becomes phpXY-cgi and sbin/php-fpmXY sbin/phpXY-fpm
#      (sed, each file said);
#   6. the variables php_fpmXY_* of rc.conf (sysrc) as phpXY_fpm_* (enable, profiles,
#      the profiles' enable and flags, umask ...); a file /etc/rc.conf.d/php_fpmXY or
#      /usr/local/etc/rc.conf.d/php_fpmXY is said, not changed;
#   7. phpXY_fpm started where php_fpmXY ran; the variables rocketchat8_* of rc.conf as
#      rocketchat89_*, and rocketchat89 started where rocketchat8 ran.
# The configuration files are kept as they are: php-fpm.conf of before keeps its pid,
# log and socket (/var/run/php-fpmXY.pid, /var/log/php-fpmXY.log,
# /var/run/php-fpmXY.sock), which the rc.d script phpXY_fpm takes from it; the web
# servers need no change. Apache with a module of PHP or an Apache module renamed, and
# nginx with Passenger: restart them yourself (said at the end); nginx of nginx-devel takes
# its new binary with service nginx upgrade (said at the end), Elasticsearch and Kibana go on
# as they run.
#
# Exit status: 0 done (or nothing to do), 1 a step failed, 2 usage.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
apply=0
case "${1:-}" in
"") ;;
--apply) apply=1 ;;
*) echo "usage: sh $0 [--apply]" >&2; exit 2 ;;
esac
[ "$(id -u)" = 0 ] || { echo "$0: run it as root" >&2; exit 2; }
command -v pkg > /dev/null 2>&1 || { echo "$0: no pkg" >&2; exit 2; }
P=/usr/local

say() { printf '%s\n' "$*"; }
run() {
    say "# $*"
    [ "$apply" = 1 ] || return 0
    "$@"
}
# the repository a package came from (its annotation repository)
repo_of() { pkg query '%At %Av' "$1" 2> /dev/null | awk '$1 == "repository" { print $2; exit }'; }
# the files that name $1 (php-cgiXY or sbin/php-fpmXY), a line each: those of /etc and
# /usr/local/etc (not the rc.d scripts, which go with their packages) and the crontabs;
# for php-cgiXY also the wrappers of sites, a small file with it on a #! line
refs_of() {
    grep -rlsF "$1" /etc "$P/etc" /var/cron/tabs 2> /dev/null | grep -v "^$P/etc/rc\.d/"
    case "$1" in
    php-cgi*)
        for d in /var/www /home "$P/www"; do
            [ -d "$d" ] || continue
            find "$d" -maxdepth 4 -type f -size -4k -exec grep -lsE "^#!.*$1([^0-9]|\$)" {} + 2> /dev/null
        done
        ;;
    esac
}
tab="$(printf '\t')"
edits="$(mktemp "${TMPDIR:-/tmp}/azsupport-renames.XXXXXXXX")" || { echo "$0: mktemp failed" >&2; exit 1; }
trap 'rm -f "$edits"' EXIT

# the old name and the new one
map="mod_php56:apache24-php56 mod_php74:apache24-php74 mod_php81:apache24-php81 mod_php82:apache24-php82
mod_php83:apache24-php83 mod_php84:apache24-php84 ap24-mod_fastcgi:apache24-mod_fastcgi
ap24-mod_maxminddb:apache24-mod_maxminddb npm-node18:node18-npm yarn-node18:node18-yarn
corepack-node18:node18-corepack npm-node24:node24-npm yarn-node24:node24-yarn
corepack-node24:node24-corepack phpMyAdmin-php56:php56-phpmyadmin49
phpMyAdmin5-php74:php74-phpmyadmin52 phpMyAdmin5-php81:php81-phpmyadmin52
phpMyAdmin5-php82:php82-phpmyadmin52 phpMyAdmin5-php83:php83-phpmyadmin52
phpMyAdmin5-php84:php84-phpmyadmin52 mtr-nox11:mtr ruby:ruby34 rubygem-etc:ruby34-etc
rubygem-logger:ruby34-logger rubygem-rack:ruby34-rack rubygem-rackup:ruby34-rackup
rubygem-rake:ruby34-rake rubygem-bundler:ruby34-bundler
rubygem-passenger-nginx:ruby34-passenger-nginx virtualbox-ose-nox11-72:virtualbox72
virtualbox-ose-kmod-72:virtualbox72-kmod virtualbox-ose-additions-nox11-72:virtualbox72-additions"
# the renames of 07.12.2026 and 08.12.2026, in place: <old name>:<new name>:<old origin>:<new
# origin>, the name the same where only the directory moved; in this order, a name or an origin
# that is a part of another one renamed before it (nginx-devel-stream-lua before
# nginx-devel-stream, the modules before nginx-devel, databases/phpmyadmin5-phpXY before
# databases/phpmyadmin5 before databases/phpmyadmin, ImageMagick67 before ImageMagick6)
map2="nginx-devel-stream-lua:nginx-stream-lua:www/nginx-devel-stream-lua:www/nginx-stream-lua
nginx-devel-stream:nginx-stream:www/nginx-devel-stream:www/nginx-stream
nginx-devel-dav-ext:nginx-dav-ext:www/nginx-devel-dav-ext:www/nginx-dav-ext
nginx-devel-dav:nginx-dav:www/nginx-devel-dav:www/nginx-dav
nginx-devel-image-filter:nginx-image-filter:www/nginx-devel-image-filter:www/nginx-image-filter
nginx-devel-lua:nginx-lua:www/nginx-devel-lua:www/nginx-lua
nginx-devel-vts:nginx-vts:www/nginx-devel-vts:www/nginx-vts
nginx-devel-cache-purge:nginx-cache-purge:www/nginx-devel-cache-purge:www/nginx-cache-purge
nginx-devel-testcookie:nginx-testcookie:www/nginx-devel-testcookie:www/nginx-testcookie
nginx-devel-vod:nginx-vod:www/nginx-devel-vod:www/nginx-vod
nginx-devel-modsecurity3:nginx-modsecurity3:www/nginx-devel-modsecurity3:www/nginx-modsecurity3
nginx-devel-passenger:nginx-passenger:www/nginx-devel-passenger:www/nginx-passenger
nginx-devel:nginx:www/nginx-devel:www/nginx
virtualbox72:virtualbox72:emulators/virtualbox-ose-72:emulators/virtualbox72
virtualbox72-kmod:virtualbox72-kmod:emulators/virtualbox-ose-kmod-72:emulators/virtualbox72-kmod
virtualbox72-additions:virtualbox72-additions:emulators/virtualbox-ose-additions-72:emulators/virtualbox72-additions
elasticsearch6:elasticsearch68:textproc/elasticsearch6:textproc/elasticsearch68
kibana6:kibana68:textproc/kibana6:textproc/kibana68
php74-phpmyadmin:php74-phpmyadmin52:databases/phpmyadmin5-php74:databases/php74-phpmyadmin52
php81-phpmyadmin:php81-phpmyadmin52:databases/phpmyadmin5-php81:databases/php81-phpmyadmin52
php82-phpmyadmin:php82-phpmyadmin52:databases/phpmyadmin5-php82:databases/php82-phpmyadmin52
php83-phpmyadmin:php83-phpmyadmin52:databases/phpmyadmin5-php83:databases/php83-phpmyadmin52
php85-phpmyadmin:php85-phpmyadmin52:databases/phpmyadmin5-php85:databases/php85-phpmyadmin52
php84-phpmyadmin:php84-phpmyadmin52:databases/phpmyadmin5:databases/php84-phpmyadmin52
php56-phpmyadmin:php56-phpmyadmin49:databases/phpmyadmin:databases/php56-phpmyadmin49
apache24-php56:apache24-php56:www/mod_php56:www/apache24-php56
apache24-php74:apache24-php74:www/mod_php74:www/apache24-php74
apache24-php81:apache24-php81:www/mod_php81:www/apache24-php81
apache24-php82:apache24-php82:www/mod_php82:www/apache24-php82
apache24-php83:apache24-php83:www/mod_php83:www/apache24-php83
apache24-php84:apache24-php84:www/mod_php84:www/apache24-php84
apache24-php85:apache24-php85:www/mod_php85:www/apache24-php85
rocketchat8:rocketchat89:net-im/rocketchat8:net-im/rocketchat89
ImageMagick67:imagemagick67:graphics/ImageMagick67:graphics/imagemagick67
ImageMagick6:imagemagick6:graphics/ImageMagick6:graphics/imagemagick6
ImageMagick7:imagemagick7:graphics/ImageMagick7:graphics/imagemagick7
GraphicsMagick:graphicsmagick:graphics/GraphicsMagick:graphics/graphicsmagick
p5-SNMP_Session:p5-snmp_session:net-mgmt/p5-SNMP_Session:net-mgmt/p5-snmp_session"

say "== 1. the catalog of the repository azsupport (pkg update changes no package)"
pkg update -q -r azsupport || { say "pkg update -r azsupport failed: is the repository azsupport configured?"; exit 1; }

say "== 2. the packages of azsupport under an old name"
want=""
apache=0; nginx=0
for m in $map; do
    o="${m%%:*}"; n="${m#*:}"
    pkg info -e "$o" || continue
    r="$(repo_of "$o")"
    if [ "$r" != azsupport ]; then
        say "$o: from the repository ${r:-unknown (pkg add of a file)}, not azsupport: left alone"
        continue
    fi
    say "$o -> $n"
    want="$want $n"
    case "$o" in mod_php*|ap24-*) apache=1 ;; rubygem-passenger-nginx) nginx=1 ;; esac
done

say "== 2b. the names and the directories of 07.12.2026 and 08.12.2026, in place (pkg set)"
ren=""; want2=""; rocket=0; ngx=0
# the old names and origins of the renames taken so far (done before the next ones, in order)
acc=""
for m in $map2; do
    on="${m%%:*}"; r_="${m#*:}"; nn="${r_%%:*}"; r_="${r_#*:}"; oo="${r_%%:*}"; no="${r_#*:}"
    pkg info -e "$on" || continue
    # under its old origin: not moved yet (where the name stays, the origin tells)
    [ "$(pkg query '%o' "$on" 2> /dev/null)" = "$oo" ] || continue
    r="$(repo_of "$on")"
    if [ "$r" != azsupport ]; then
        say "$on: from the repository ${r:-unknown (pkg add of a file)}, not azsupport: left alone"
        continue
    fi
    # pkg set -p renames every name and origin that has the old one in it: only where no other
    # installed package has it in its own, but those renamed before it here
    on_="$(pkg query -a '%n' | grep -F -e "$on" | grep -v -x -F -e "$on" | grep -v -x -F -e "$acc" | tr '\n' ' ')"
    [ "$on" = "$nn" ] && on_=""
    oo_="$(pkg query -a '%o' | grep -F -e "$oo" | grep -v -x -F -e "$oo" | grep -v -x -F -e "$acc" | tr '\n' ' ')"
    if [ -n "$on_$oo_" ]; then
        say "$on: other packages have $on or $oo in their names or origins (${on_}${oo_}): pkg set -p would rename them too; $on left alone, rename it by hand"
        continue
    fi
    if [ "$on" = "$nn" ]; then
        say "$on: its port $oo -> $no (the same name)"
    else
        say "$on -> $nn ($oo -> $no)"
        want2="$want2 $nn"
    fi
    ren="$ren $m"
    acc="$(printf '%s\n%s\n%s' "$acc" "$on" "$oo")"
    case "$on" in rocketchat8) rocket=1 ;; nginx-devel) ngx=1 ;; esac
done
[ -n "$ren" ] || say "none"

say "== 3. the FPM and the CGI of PHP"
fpm_was=""
fpm_new=""
for v in 56 74 81 82 83 84; do
    pkg info -e "php$v" || continue
    r="$(repo_of "php$v")"
    [ "$r" = azsupport ] || { say "php$v: from the repository ${r:-unknown}, not azsupport: left alone"; continue; }
    # the FPM: phpXY-fpm when rc.conf enables php_fpmXY (or a profile of it), it runs or
    # a file names sbin/php-fpmXY
    # (rc.conf alone: a run cut short after pkg upgrade, the core without its FPM)
    if [ -e "$P/sbin/php-fpm$v" ] || [ -e "$P/etc/rc.d/php_fpm$v" ] ||
        [ -n "$(sysrc -n "php_fpm${v}_enable" "php_fpm${v}_profiles" 2> /dev/null)" ]; then
        used=""
        sysrc -n "php_fpm${v}_enable" 2> /dev/null | grep -qiE '^(yes|true|on|1)$' && used="enabled in rc.conf"
        [ -n "$(sysrc -n "php_fpm${v}_profiles" 2> /dev/null)" ] && used="${used:-its profiles in rc.conf}"
        # it runs: a live pid in /var/run/php-fpmXY.pid or that of a profile
        for pf in "/var/run/php-fpm$v.pid" /var/run/php-fpm"$v"-*.pid; do
            [ -f "$pf" ] && kill -0 "$(cat "$pf")" 2> /dev/null && { fpm_was="$fpm_was $v"; used="${used:-it runs}"; break; }
        done
        refs="$(refs_of "sbin/php-fpm$v")"
        [ -n "$refs" ] && used="${used:-files name sbin/php-fpm$v}"
        if [ -n "$used" ]; then
            say "php$v: its FPM ($used) -> php$v-fpm (sbin/php$v-fpm, the rc.d script php${v}_fpm)"
            want="$want php$v-fpm"
            fpm_new="$fpm_new $v"
            [ -n "$refs" ] && printf '%s\n' "$refs" | while IFS= read -r f; do
                say "  $f names sbin/php-fpm$v: sbin/php$v-fpm in step 5"
                printf '%s\t%s\t%s\n' "sbin/php-fpm$v" "sbin/php$v-fpm" "$f" >> "$edits"
            done
        else
            say "php$v: its FPM is neither enabled nor running, no file names it: no php$v-fpm (pkg install -r azsupport php$v-fpm when it is needed)"
        fi
    fi
    # the CGI: phpXY-cgi when php-cgiXY runs or a file names it (bin/phpXY-cgi then)
    if [ -e "$P/bin/php-cgi$v" ]; then
        refs="$(refs_of "php-cgi$v")"
        runs=""
        pgrep -f "php-cgi$v" > /dev/null 2>&1 && runs=" (php-cgi$v runs now)"
        if [ -n "$refs" ] || [ -n "$runs" ]; then
            say "php$v: its CGI$runs -> php$v-cgi ($P/bin/php$v-cgi)"
            want="$want php$v-cgi"
            [ -n "$refs" ] && printf '%s\n' "$refs" | while IFS= read -r f; do
                say "  $f names php-cgi$v: php$v-cgi in step 5"
                printf '%s\t%s\t%s\n' "php-cgi$v" "php$v-cgi" "$f" >> "$edits"
            done
            [ -n "$refs" ] || say "  no file found that names php-cgi$v: change by hand what runs it to $P/bin/php$v-cgi"
        else
            say "php$v: php-cgi$v does not run, no file names it (/etc, $P/etc, /var/cron/tabs, the #! lines of small files 4 levels under /var/www, /home, $P/www): no php$v-cgi (pkg install -r azsupport php$v-cgi when it is needed: $P/bin/php$v-cgi)"
        fi
    fi
    for f in "/etc/rc.conf.d/php_fpm$v" "$P/etc/rc.conf.d/php_fpm$v"; do
        [ -e "$f" ] && say "$f: there, not changed: its variables php_fpm${v}_* to php${v}_fpm_* by hand, as /etc/rc.conf below"
    done
done
[ -n "$want$ren" ] || { say "nothing to move: no package of azsupport under an old name, no FPM or CGI in a core of PHP"; exit 0; }

# every new package in the catalog of azsupport before anything is changed: a catalog of before
# the new names (one level of x86-64 published before the other) stops it here
miss=""
for p in $want $want2; do
    [ -n "$(pkg rquery -r azsupport '%n' "$p" 2> /dev/null)" ] || miss="$miss $p"
done
if [ -n "$miss" ]; then
    say "not in the catalog of the repository azsupport:$miss (its new names are not published for this server yet): nothing changed"
    exit 1
fi

for v in $fpm_was; do
    say "php_fpm$v runs: stopped now, php${v}_fpm started at the end"
    run service "php_fpm$v" stop || { say "service php_fpm$v stop failed"; exit 1; }
done
# Rocket.Chat 8.9 under its new name: its configuration as rocketchat89.conf (the package of
# that name keeps one that is there), stopped while its old rc.d script is there
rocket_was=0
if [ "$rocket" = 1 ]; then
    if [ -f "$P/etc/rocketchat8.conf" ] && [ ! -e "$P/etc/rocketchat89.conf" ]; then
        run cp -p "$P/etc/rocketchat8.conf" "$P/etc/rocketchat89.conf" || { say "cp of rocketchat8.conf failed"; exit 1; }
    fi
    if [ -x "$P/etc/rc.d/rocketchat8" ] && service rocketchat8 status > /dev/null 2>&1; then
        rocket_was=1
        say "rocketchat8 runs: stopped now (its rc.d script goes with the old name), rocketchat89 started at the end"
        run service rocketchat8 stop || { say "service rocketchat8 stop failed"; exit 1; }
    fi
fi

say "== 4. pkg set of 2b, pkg upgrade -r azsupport, then the new names of 2"
for m in $ren; do
    on="${m%%:*}"; r_="${m#*:}"; nn="${r_%%:*}"; r_="${r_#*:}"; oo="${r_%%:*}"; no="${r_#*:}"
    run pkg set -y -p -o "$oo:$no" || { say "pkg set -o $oo:$no failed: nothing more done"; exit 1; }
    [ "$on" = "$nn" ] || run pkg set -y -p -n "$on:$nn" || { say "pkg set -n $on:$nn failed: nothing more done"; exit 1; }
done
if [ "$apply" = 1 ]; then
    if ! pkg upgrade -r azsupport; then
        say "pkg upgrade -r azsupport failed or was refused: nothing more done"
        for v in $fpm_was; do
            [ -e "$P/etc/rc.d/php_fpm$v" ] && { service "php_fpm$v" start || say "service php_fpm$v start failed"; }
        done
        exit 1
    fi
    # shellcheck disable=SC2086
    if [ -n "$want" ] && ! pkg install -r azsupport $want; then
        say "pkg install -r azsupport$want failed or was refused: nothing more done"
        [ -n "$fpm_was" ] && say "the FPM stopped:$fpm_was: sh $0 --apply again (it finds them in rc.conf)"
        exit 1
    fi
else
    say "# pkg upgrade -r azsupport"
    [ -z "$want" ] || say "# pkg install -r azsupport$want"
fi
left=""
for m in $map; do
    o="${m%%:*}"
    [ "$apply" = 1 ] && pkg info -e "$o" && [ "$(repo_of "$o")" = azsupport ] && left="$left $o"
done
[ -n "$left" ] && say "still installed under an old name:$left (pkg delete them once their new packages are there)"

say "== 5. the files that name the programs of before"
if [ -s "$edits" ]; then
    while IFS="$tab" read -r o n f; do
        say "$f: $o -> $n"
        [ "$apply" = 1 ] || continue
        sed -i '' "s|$o|$n|g" "$f" || say "$f: sed failed: change $o to $n there by hand"
    done < "$edits"
else
    say "none"
fi

say "== 6. the variables of rc.conf"
for v in 56 74 81 82 83 84; do
    sysrc -a 2> /dev/null | sed -n "s/^php_fpm${v}_\([A-Za-z0-9_]*\): \(.*\)\$/\1 \2/p" | while read -r k val; do
        say "php_fpm${v}_$k=\"$val\" -> php${v}_fpm_$k"
        if [ "$apply" = 1 ]; then
            if sysrc "php${v}_fpm_$k=$val" > /dev/null; then
                sysrc -x "php_fpm${v}_$k" || say "sysrc -x php_fpm${v}_$k failed: remove it by hand"
            else
                say "sysrc php${v}_fpm_$k failed: php_fpm${v}_$k left as it was"
            fi
        else
            say "# sysrc php${v}_fpm_$k=\"$val\" && sysrc -x php_fpm${v}_$k"
        fi
    done
done

if [ "$rocket" = 1 ]; then
    sysrc -a 2> /dev/null | sed -n 's/^rocketchat8_\([A-Za-z0-9_]*\): \(.*\)$/\1 \2/p' | while read -r k val; do
        # its configuration: the copy of 2b (the old file may go with the old package)
        [ "$k" = config ] && [ "$val" = "$P/etc/rocketchat8.conf" ] && val="$P/etc/rocketchat89.conf"
        say "rocketchat8_$k -> rocketchat89_$k=\"$val\""
        if [ "$apply" = 1 ]; then
            if sysrc "rocketchat89_$k=$val" > /dev/null; then
                sysrc -x "rocketchat8_$k" || say "sysrc -x rocketchat8_$k failed: remove it by hand"
            else
                say "sysrc rocketchat89_$k failed: rocketchat8_$k left as it was"
            fi
        else
            say "# sysrc rocketchat89_$k=\"$val\" && sysrc -x rocketchat8_$k"
        fi
    done
fi

say "== 7. the FPM again"
# where it ran, and where rc.conf enables it and it does not run (a run cut short)
for v in $fpm_new; do
    if [ "$apply" = 1 ]; then
        [ -e "$P/etc/rc.d/php${v}_fpm" ] || { say "no $P/etc/rc.d/php${v}_fpm: is php$v-fpm installed?"; continue; }
        case " $fpm_was " in
        *" $v "*) ;;
        *) sysrc -n "php${v}_fpm_enable" 2> /dev/null | grep -qiE '^(yes|true|on|1)$' ||
               [ -n "$(sysrc -n "php${v}_fpm_profiles" 2> /dev/null)" ] || continue ;;
        esac
        service "php${v}_fpm" status > /dev/null 2>&1 && { say "php${v}_fpm runs already"; continue; }
    fi
    run service "php${v}_fpm" start || say "service php${v}_fpm start failed"
done
if [ "$rocket_was" = 1 ]; then
    say "rocketchat89: started, where rocketchat8 ran"
    run service rocketchat89 start || say "service rocketchat89 start failed"
fi
[ "$apache" = 1 ] && say "Apache: a module of it was renamed (apache24-phpXY, apache24-mod_fastcgi, apache24-mod_maxminddb): restart its instances"
[ "$ngx" = 1 ] && say "nginx: nginx-devel is nginx now: service nginx configtest && service nginx upgrade (the new binary, no stop)"
[ "$nginx" = 1 ] && say "nginx: its Passenger agent is ruby34-passenger-nginx now: restart nginx"
[ "$apply" = 1 ] || say "nothing changed: sh $0 --apply does it"
exit 0
