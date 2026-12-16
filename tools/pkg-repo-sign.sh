#!/bin/sh
# pkg-repo-sign.sh: the catalog of pkg repo for a directory of packages, signed when
# the key of the repository azbsd is there (FreeBSD; the workflows run it in the VM).
#
#   sh tools/pkg-repo-sign.sh <directory> <log>
#
# AZBSD_PKG_KEY_FILE: a file with the RSA private key (PEM) of the repository, base64 in
# one line (the workflows: the secret PKG_SIGNING_KEY through base64 -w0 on the runner,
# masked, into the VM with envs: of vmactions, where the first line of each block
# moves it into /root/.az-pkg-key.b64 and unsets it, so that no build or test of the
# VM has it in its environment; the block removes the file at its end). AZBSD_PKG_KEY,
# the same in the environment, is taken when there is no file. With it the key goes
# into a file of mode 600 in a directory of mode 700 under /tmp (outside the work
# directory, which the VM gives back to the runner), pkg repo <directory> <key> signs the catalog (pkg-repo(8):
# the catalog holds the SHA-256 of each package, so the signature covers them all),
# and the key is removed at once; then the signature is checked without the network:
# the directory as a file:// repository with signature_type "pubkey" and the public
# key of that key (openssl rsa -pubout), pkg update -f of it into a database of its
# own. Without it: pkg repo <directory> unsigned, with a warning; the build goes on.
#
# The output of pkg repo and pkg update goes to <log>; the last line on the screen
# and in <log> says what was done ("pkg repo: signed ..." / "pkg repo: not signed
# ..." / "pkg repo failed: ..."). Exit: 0 done; 1 pkg repo failed, the key is not
# an RSA key, or the signature does not verify.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

usage="usage: sh tools/pkg-repo-sign.sh <directory> <log>"
dir="${1:?$usage}"
log="${2:?$usage}"
[ -d "$dir" ] || { echo "pkg repo failed: no directory $dir"; exit 1; }
# the directory itself, not a link to it: pkg repo does not follow a link given as the
# directory ("No package files have been found"; repo/ of build-jail.yml is a link to
# the repository of the branch and level in the jail, 25.11.2026)
dir="$(realpath "$dir")" || { echo "pkg repo failed: no real path of $1"; exit 1; }
: > "$log" || { echo "pkg repo failed: cannot write $log"; exit 1; }
line() { printf '%s\n' "$*"; printf '%s\n' "$*" >> "$log"; }
fail() { _t="$(tail -n 2 "$log" | tr '\n' ' ')"; line "pkg repo failed: $* ${_t:+($_t)}"; exit 1; }

b64=""
if [ -n "${AZBSD_PKG_KEY_FILE:-}" ] && [ -s "$AZBSD_PKG_KEY_FILE" ]; then b64="$(cat "$AZBSD_PKG_KEY_FILE")"
elif [ -n "${AZBSD_PKG_KEY:-}" ]; then b64="$AZBSD_PKG_KEY"; fi
unset AZBSD_PKG_KEY
if [ -z "$b64" ]; then
    echo "::warning::the repository is not signed: no PKG_SIGNING_KEY"
    pkg repo "$dir" >> "$log" 2>&1 || fail "pkg repo $dir"
    line "pkg repo: not signed (no PKG_SIGNING_KEY)"
    exit 0
fi

kd="$(umask 077 && mktemp -d /tmp/azbsd-pkg-sign.XXXXXX)" || fail "no directory for the key"
trap 'rm -rf "$kd"' EXIT
trap 'exit 1' HUP INT TERM
# the mode 600 only for the key: the catalog pkg repo writes keeps the usual modes
(umask 077 && printf '%s' "$b64" | openssl base64 -d -A > "$kd/azbsd.key") 2>> "$log"
b64=""
chmod 600 "$kd/azbsd.key"
# the forms of the secret: PEM (as in php-src); the base64 of a PEM pasted as the secret
# (decoded once more); CR LF line ends; a PEM on one line (header, body, footer apart
# by blanks). An OpenSSH key is not one pkg can use.
tr -d '\r' < "$kd/azbsd.key" > "$kd/k" && cat "$kd/k" > "$kd/azbsd.key" && rm -f "$kd/k"
if ! grep -q -e '-----BEGIN' "$kd/azbsd.key"; then
    if (umask 077 && openssl base64 -d -A < "$kd/azbsd.key" | tr -d '\r' > "$kd/k") 2>> "$log" &&
        grep -q -e '-----BEGIN' "$kd/k"; then
        cat "$kd/k" > "$kd/azbsd.key"; line "the key: the base64 of a PEM key, decoded once more"
    fi
    rm -f "$kd/k"
fi
if [ "$(awk 'END { print NR }' "$kd/azbsd.key")" -le 1 ] && grep -q -e '-----BEGIN [A-Z ]*-----.*-----END' "$kd/azbsd.key"; then
    awk '{
        match($0, /-----BEGIN [A-Z ]+-----/); h = substr($0, RSTART, RLENGTH); r = substr($0, RSTART + RLENGTH)
        match(r, /-----END [A-Z ]+-----/); f = substr(r, RSTART, RLENGTH); b = substr(r, 1, RSTART - 1)
        gsub(/[ \t]/, "", b); print h
        while (length(b) > 64) { print substr(b, 1, 64); b = substr(b, 65) }
        if (length(b)) print b; print f
    }' "$kd/azbsd.key" > "$kd/k" && cat "$kd/k" > "$kd/azbsd.key" && rm -f "$kd/k"
    line "the key: a PEM key on one line, put back into lines"
fi
if grep -q -e '-----BEGIN OPENSSH PRIVATE KEY' "$kd/azbsd.key"; then
    rm -f "$kd/azbsd.key"; fail "PKG_SIGNING_KEY is an OpenSSH key, not an RSA private key in PEM (ssh-keygen -p -m PEM -f <file> converts a copy)"
fi
line "the key: $(sed -n 's/^-----BEGIN \([A-Z ]*\)-----$/\1/p' "$kd/azbsd.key" | head -n 1 | sed 's/^$/no PEM header/')"
openssl rsa -in "$kd/azbsd.key" -pubout -out "$kd/azbsd.pub" >> "$log" 2>&1 ||
    { rm -f "$kd/azbsd.key"; fail "PKG_SIGNING_KEY is not an RSA private key in PEM"; }
pkg repo "$dir" "$kd/azbsd.key" >> "$log" 2>&1
rc=$?
rm -f "$kd/azbsd.key"
[ "$rc" = 0 ] || fail "pkg repo $dir with the key"

# the check: the catalog as a server reads it, with the key the servers have, keys/azbsd.pub
# of this tree, which has to be the public key of PKG_SIGNING_KEY. pkg update -f leaves with
# 0 after "Invalid signature, removing repository." (pkg 2.9.4; the agent of ports-mgmt/pkg,
# 13.12.2026): so not its status alone, but no such line in its output and the packages of
# the directory in the catalog it took (pkg rquery)
abs="$(cd "$dir" && pwd)"
treekey="$(cd "$(dirname "$0")/.." && pwd)/keys/azbsd.pub"
[ -s "$treekey" ] || fail "no $treekey, the key of the repository azbsd the servers have"
kdig() { openssl pkey -pubin -in "$1" -outform DER 2>> "$log" | openssl dgst -sha256 | sed 's/.*= //'; }
kt="$(kdig "$treekey")"; kp="$(kdig "$kd/azbsd.pub")"
[ -n "$kt" ] && [ "$kt" = "$kp" ] ||
    fail "PKG_SIGNING_KEY is not the key of keys/azbsd.pub (the public keys: ${kp:-none} and ${kt:-none}, SHA-256 of DER)"
mkdir -p "$kd/repos" "$kd/db" "$kd/cache"
printf 'azsign: { url: "file://%s", signature_type: "pubkey", pubkey: "%s", enabled: yes }\n' \
    "$abs" "$treekey" > "$kd/repos/azsign.conf"
pkg -R "$kd/repos" -o PKG_DBDIR="$kd/db" -o PKG_CACHEDIR="$kd/cache" update -f -r azsign > "$kd/update.out" 2>&1
rc=$?
cat "$kd/update.out" >> "$log"
[ "$rc" = 0 ] || fail "the signature does not verify with keys/azbsd.pub (pkg update -f of file://$abs: status $rc)"
if grep -q -i -e 'invalid signature' -e 'no signature' -e 'removing repository' "$kd/update.out"; then
    fail "the signature does not verify with keys/azbsd.pub (pkg update -f of file://$abs: $(grep -i -m 1 -e signature -e removing "$kd/update.out"))"
fi
want="$(find "$abs" -maxdepth 1 -name '*.pkg' ! -name packagesite.pkg ! -name data.pkg ! -name digests.pkg ! -name filesite.pkg | grep -c .)"
have="$(pkg -R "$kd/repos" -o PKG_DBDIR="$kd/db" -o PKG_CACHEDIR="$kd/cache" rquery -r azsign '%n' 2>> "$log" | grep -c .)"
[ "$have" -gt 0 ] || [ "$want" = 0 ] ||
    fail "the catalog of file://$abs read with keys/azbsd.pub has no package (pkg rquery -r azsign), the directory has $want"
fp="$(openssl dgst -sha256 < "$treekey" | sed 's/.*= //')"
line "pkg repo: signed, the signature checked (pkg update -f of file://$abs with signature_type pubkey and keys/azbsd.pub of this tree, no line of a bad signature, $have packages in the catalog read); the public key: SHA-256 $fp (sha256 of keys/azbsd.pub)"
exit 0
