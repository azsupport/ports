#!/bin/sh
# runner-pkgs.sh - the packages of the jail of a runner of this tree: what is installed from
# which repository, what is outdated or vulnerable, and (update) the jail brought to the rule
# of the runners: only the packages of our repository azbsd; a package that azbsd does not
# have yet is listed for a new port of this tree, never taken from elsewhere without one
# (the jails of the runners are kept up to date by the workflows of this tree, not by hand).
# Copyright aZBSD.com (https://azbsd.com), aZsupport.com (https://azsupport.com). BSD-2-Clause.
#
# Usage: sh tools/runner-pkgs.sh check|update [minutes]
#   check   the report only (pkg update for the catalogues, nothing installed)
#   update  the report, then, when no other job of the runners works in this jail (the
#           act directories of their jobs, /root/.cache/act/<id>, besides this one), and
#           waiting for that up to <minutes> (default 60): every package installed from
#           another repository that azbsd has, installed again from azbsd; then pkg upgrade
#           (each package in its own repository, CONSERVATIVE_UPGRADE); the report after it
# Output: a report in markdown on stdout; its first line «Итог: …».

set -u
mode="${1:-check}"
wait_min="${2:-60}"
case "$mode" in check|update) ;; *) echo "usage: sh tools/runner-pkgs.sh check|update [minutes]" >&2; exit 2;; esac
case "$wait_min" in ''|*[!0-9]*) echo "runner-pkgs: minutes must be a number: $wait_min" >&2; exit 2;; esac

ours=azbsd
vulnxml="https://github.com/azsupport/ports/releases/download/vuxml/vuln.xml.xz"
t="$(mktemp -d /tmp/runner-pkgs.XXXXXX)"
# The name of the runner, given by the workflow: the line «Итог» goes into the public log,
# and the names of the servers never do.
host="${JAIL_RUNNER:-this jail}"

# The act directory of this job, so that it is not counted as another job of the jail.
own="$(pwd | sed -n 's|^\(/root/\.cache/act/[^/]*\).*|\1|p')"
others() {
	n=0
	for d in /root/.cache/act/*; do
		[ -d "$d" ] || continue
		[ "$d" = "$own" ] && continue
		n=$((n + 1))
	done
	echo "$n"
}

by_repo() { pkg query '%R' | sort | uniq -c | awk '{printf "%s %s; ", $2, $1}' | sed 's/; $//'; }

# Installed packages not from azbsd, and of them those that azbsd has (by name).
not_ours() { pkg query '%n %v %R' | awk -v o="$ours" '$3 != o'; }
switchable() {
	not_ours | while read -r n v r; do
		if pkg rquery -r "$ours" '%n' "$n" > /dev/null 2>&1 && [ -n "$(pkg rquery -r "$ours" '%n' "$n" 2>/dev/null)" ]; then
			echo "$n $v $r"
		fi
	done
}

report() {
	# $1: the title of the state
	echo "### $1"
	echo
	echo "- repositories: $(by_repo)"
	not_ours > "$t/not-ours"
	switchable > "$t/switch"
	awk 'NR==FNR {s[$1]=1; next} !($1 in s)' "$t/switch" "$t/not-ours" > "$t/missing"
	echo "- not from $ours: $(wc -l < "$t/not-ours" | tr -d ' '), of them $ours has $(wc -l < "$t/switch" | tr -d ' ') (to install again from $ours), has not $(wc -l < "$t/missing" | tr -d ' ') (a port of this tree needed)"
	if [ -s "$t/missing" ]; then
		echo
		echo "Not in $ours — a new port of this tree for each (name, version, repository; required by):"
		echo
		while read -r n v r; do
			rb="$(pkg query '%rn' "$n" | tr '\n' ' ' | sed 's/ $//')"
			echo "- $n $v ($r)${rb:+; required by: $rb}"
		done < "$t/missing"
	fi
	if [ -s "$t/switch" ]; then
		echo
		echo "In $ours, installed from elsewhere:"
		echo
		sed 's/^/- /' "$t/switch"
	fi
	pkg version -R -l '<' > "$t/outdated" 2>/dev/null
	echo
	echo "- outdated against the repositories: $(wc -l < "$t/outdated" | tr -d ' ')"
	[ -s "$t/outdated" ] && sed 's/^/  - /' "$t/outdated"
	env VULNXML_SITE="$vulnxml" pkg audit -F -q > "$t/audit" 2>&1
	echo "- vulnerable by our vuln.xml: $(grep -c . "$t/audit" | tr -d ' ')"
	[ -s "$t/audit" ] && sed 's/^/  - /' "$t/audit"
	echo
}

# pkg does not build the database of pkg rwhich (the list of the files of every package of a
# repository, downloaded and compressed with zstd -19 at each update of the catalogue: minutes of CPU
# for nothing) - the rule for every pkg of this tree; set before the first pkg update of this run.
rwhich_off() {
	c=/usr/local/etc/pkg.conf
	if grep -q -E '^[[:space:]]*PKG_RWHICH_DATABASE[[:space:]]*[=:][[:space:]]*(NO|no|false|FALSE)' "$c" 2>/dev/null; then
		echo "PKG_RWHICH_DATABASE = NO (already)"
	elif grep -q -E '^[[:space:]]*PKG_RWHICH_DATABASE' "$c" 2>/dev/null; then
		sed -i '' -E 's/^[[:space:]]*PKG_RWHICH_DATABASE.*/PKG_RWHICH_DATABASE = NO;/' "$c" && echo "PKG_RWHICH_DATABASE set to NO (was on)"
	else
		printf '%s\n' 'PKG_RWHICH_DATABASE = NO;' >> "$c" && echo "PKG_RWHICH_DATABASE = NO added"
	fi
}

{
	rw="$(rwhich_off)"
	pkg update -q > "$t/update.log" 2>&1 || true
	report "Before ($mode)" > "$t/before.md"
	did="nothing installed (check)"
	if [ "$mode" = update ]; then
		waited=0
		while [ "$(others)" -gt 0 ] && [ "$waited" -lt "$wait_min" ]; do
			sleep 60
			waited=$((waited + 1))
		done
		if [ "$(others)" -gt 0 ]; then
			did="update skipped: $(others) other job(s) still in this jail after ${wait_min} min"
		else
			: > "$t/actions.log"
			if [ -s "$t/switch" ]; then
				# shellcheck disable=SC2046
				pkg install -f -y -r "$ours" $(awk '{print $1}' "$t/switch") >> "$t/actions.log" 2>&1
				echo "install -f -r $ours: exit $?" >> "$t/actions.log"
			fi
			pkg upgrade -y >> "$t/actions.log" 2>&1
			echo "upgrade: exit $?" >> "$t/actions.log"
			did="updated after ${waited} min of waiting ($(grep -c -E '^(\[[^]]*\] )?(Installing|Upgrading|Reinstalling)' "$t/actions.log" | tr -d ' ') packages)"
		fi
	fi
	if [ "$mode" = update ] && [ -f "$t/actions.log" ]; then
		report "After" > "$t/after.md"
	fi
	last="$t/before.md"; [ -f "$t/after.md" ] && last="$t/after.md"
	miss="$(grep -c '^- .* (.*)' "$last" 2>/dev/null | tr -d ' ')"
	echo "Итог: $host, $mode: $did; $rw; $(sed -n 's/^- repositories: //p' "$last"); not in $ours: $(sed -n 's/^- not from .*, has not \([0-9]*\) .*/\1/p' "$last"); outdated: $(sed -n 's/^- outdated against the repositories: //p' "$last"); vulnerable: $(sed -n 's/^- vulnerable by our vuln.xml: //p' "$last")"
	echo
	cat "$t/before.md"
	if [ -f "$t/actions.log" ]; then
		echo "### What pkg did"
		echo
		echo '```'
		grep -E '^(\[[^]]*\] )?(Installing|Upgrading|Reinstalling|Deinstalling)|exit [0-9]+$|[Ee]rror' "$t/actions.log" | head -200
		echo '```'
		echo
	fi
	[ -f "$t/after.md" ] && cat "$t/after.md"
	: "$miss"
}
