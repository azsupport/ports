# named-writes.awk: where named writes, from the configuration as named-checkconf -p
# prints it (a statement a line, ended by ";", a block opened by "{" at the end of its
# line and closed by a line "};"):
#   zone <dynamic|secondary> <view, or -> <zone> <file> <journal>
# for each zone whose file named writes: of type secondary, slave, mirror or stub, or
# a primary with update-policy, an allow-update other than none (of the zone, its
# view or options), inline-signing or a dnssec-policy other than none (of the zone,
# its view or options); the journal is the file with .jnl but for a journal of the
# zone;
#   file <option> <path>
# for the files of the options named writes (pid-file, session-keyfile, dump-file,
# statistics-file, memstatistics-file, secroots-file, recursing-file, lock-file) and
# those of the channels of logging;
#   dir <option> <path>
# for directory, key-directory (of the options or of a zone), managed-keys-directory
# and new-zones-directory; paths relative to directory made whole. "end" after them.
# named-checkconf prints its warnings and errors on its standard output, before the
# configuration: such lines go to the standard error. "error" alone when no line of
# the configuration was read (named-checkconf failed), a line of another kind comes
# after them or the braces do not close. The rc script named reads it at a start,
# and by hand:
#   named-checkconf -p | awk -f named-writes.awk
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

function q(s) {
	if (match(s, /"[^"]*"/))
		return substr(s, RSTART + 1, RLENGTH - 2)
	return ""
}
function word(s) {
	sub(/;$/, "", s)
	gsub(/"/, "", s)
	return s
}
function close_block() {
	if (aud && d == aud) {
		if (zd && d - 1 == zd)
			za[cz] = au
		else if (d == 2 && b[1] == "view")
			va[cv] = au
		else if (d == 2 && b[1] == "options")
			ga = au
		aud = 0
	}
	if (zd && d == zd)
		zd = 0
	d--
	if (d < 0)
		bad = 1
}
function abs(p) {
	if (p == "" || substr(p, 1, 1) == "/")
		return p
	return base "/" p
}
{
	l = $0
	sub(/^[ \t]+/, "", l)
	sub(/[ \t]+$/, "", l)
	if (l == "")
		next
	if (l !~ /[{;]$/) {
		print "named-writes.awk: not a line of the configuration: " l > "/dev/stderr"
		if (n)
			bad = 1
		next
	}
	n++
	# a line that closes a block and opens the next ("} keys {" of controls)
	if (l ~ /^\}./ && l != "};") {
		close_block()
		l = substr(l, 2)
		sub(/^[ \t]+/, "", l)
	}
	split(l, w, /[ \t]+/)
	if (l ~ /\{$/) {
		d++
		b[d] = w[1]
		# a block within allow-update (an ACL of its own) is not none
		if (aud)
			au = 1
		if (d == 1 && w[1] == "view") {
			nv++
			vn[nv] = word(w[2])
			cv = nv
		}
		if (w[1] == "zone" && (d == 1 || (d == 2 && b[1] == "view"))) {
			nz++
			zn[nz] = word(w[2])
			zv[nz] = (d == 2) ? cv : 0
			cz = nz
			zd = d
		}
		if (w[1] == "allow-update" && !aud &&
		    ((zd && d == zd + 1) || (d == 2 && (b[1] == "view" || b[1] == "options")))) {
			aud = d
			au = 0
		}
		if (w[1] == "update-policy" && zd && d == zd + 1)
			zu[cz] = 1
		if (d == 2 && b[1] == "logging" && w[1] == "channel")
			ch = word(w[2])
		next
	}
	if (l == "};") {
		close_block()
		next
	}
	if (aud) {
		if (d > aud || (l != "\"none\";" && l != "none;"))
			au = 1
		next
	}
	if (d == 1 && b[1] == "options") {
		if (w[1] == "directory")
			dir = q(l)
		else if (w[1] == "key-directory")
			kd = q(l)
		else if (w[1] == "managed-keys-directory")
			md = q(l)
		else if (w[1] == "new-zones-directory")
			nd = q(l)
		else if (w[1] == "dnssec-policy")
			gp = word(w[2])
		else if (w[1] ~ /^(pid-file|session-keyfile|dump-file|statistics-file|memstatistics-file|secroots-file|recursing-file|lock-file)$/ && q(l) != "") {
			nf++
			fo[nf] = w[1]
			fp[nf] = q(l)
		}
	}
	if (d == 1 && b[1] == "view" && w[1] == "dnssec-policy")
		vp[cv] = word(w[2])
	if (d == 2 && b[1] == "logging" && b[2] == "channel" && w[1] == "file" && q(l) != "") {
		nf++
		fo[nf] = "logging channel " ch
		fp[nf] = q(l)
	}
	if (zd && d == zd) {
		if (w[1] == "type")
			zt[cz] = word(w[2])
		else if (w[1] == "file")
			zf[cz] = q(l)
		else if (w[1] == "journal")
			zj[cz] = q(l)
		else if (w[1] == "update-policy")
			zu[cz] = 1
		else if (w[1] == "inline-signing")
			zs[cz] = word(w[2])
		else if (w[1] == "dnssec-policy")
			zp[cz] = word(w[2])
		else if (w[1] == "key-directory")
			zk[cz] = q(l)
	}
}
END {
	if (n == 0 || d != 0 || bad) {
		print "error"
		exit
	}
	# a relative directory is taken from the directory named starts in, / by rc
	base = dir
	if (base != "" && substr(base, 1, 1) != "/")
		base = "/" base
	for (i = 1; i <= nz; i++) {
		k = ""
		if (zt[i] ~ /^(secondary|slave|mirror|stub)$/)
			k = "secondary"
		else if (zt[i] ~ /^(primary|master)$/) {
			a = (i in za) ? za[i] : ((zv[i] in va) ? va[zv[i]] : ga)
			p = (i in zp) ? zp[i] : ((zv[i] in vp) ? vp[zv[i]] : gp)
			if (zu[i] || a == 1 || zs[i] ~ /^(yes|true|1)$/ || (p != "" && p != "none"))
				k = "dynamic"
		}
		if (k == "" || zf[i] == "")
			continue
		f = abs(zf[i])
		print "zone\t" k "\t" (zv[i] ? vn[zv[i]] : "-") "\t" zn[i] "\t" f "\t" (zj[i] != "" ? abs(zj[i]) : f ".jnl")
	}
	for (i = 1; i <= nz; i++)
		if (zk[i] != "")
			print "dir\tkey-directory of the zone " zn[i] "\t" abs(zk[i])
	for (i = 1; i <= nf; i++)
		print "file\t" fo[i] "\t" abs(fp[i])
	if (base != "")
		print "dir\tdirectory\t" base
	if (kd != "" || base != "")
		print "dir\tkey-directory\t" abs(kd != "" ? kd : base)
	if (md != "" || base != "")
		print "dir\tmanaged-keys-directory\t" abs(md != "" ? md : base)
	if (nd != "")
		print "dir\tnew-zones-directory\t" abs(nd)
	print "end"
}
