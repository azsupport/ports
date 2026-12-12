# named-writes.awk: where named writes, from the configuration as named-checkconf -p
# prints it (a statement a line, a block opened at the end of its line and closed by
# a line "};"):
#   zone <dynamic|secondary> <view, or -> <zone> <file> <journal>
# for each zone whose file named writes: of type secondary, slave, mirror or stub, or
# a primary with update-policy, an allow-update other than none (of the zone, its
# view or options), inline-signing or a dnssec-policy other than none (of the zone,
# its view or options); the journal is the file with .jnl but for a journal of the
# zone;
#   dir <option> <path>
# for directory, key-directory and managed-keys-directory; paths relative to
# directory made whole. "end" after them, "error" alone when nothing was read or the
# braces do not close. The rc script named reads it at a start, and by hand:
#   named-checkconf -p | awk -f named-writes.awk
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

function str(s) {
	sub(/^[^"]*"/, "", s)
	sub(/";$/, "", s)
	return s
}
function word(s) {
	sub(/;$/, "", s)
	gsub(/"/, "", s)
	return s
}
function close_block() {
	if (b[d] == "allow-update") {
		if (b[d - 1] == "zone")
			za[cz] = au
		else if (b[d - 1] == "view")
			va[cv] = au
		else if (b[d - 1] == "options")
			ga = au
	}
	d--
	if (d < 0)
		bad = 1
}
function abs(p) {
	if (p == "" || substr(p, 1, 1) == "/")
		return p
	return (dir == "" ? "/" : dir "/") p
}
{
	l = $0
	sub(/^[ \t]+/, "", l)
	if (l == "")
		next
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
		}
		if (w[1] == "allow-update")
			au = 0
		if (w[1] == "update-policy" && b[d - 1] == "zone")
			zu[cz] = 1
		next
	}
	if (l == "};") {
		close_block()
		next
	}
	if (b[d] == "allow-update") {
		if (l != "\"none\";" && l != "none;")
			au = 1
		next
	}
	if (d == 1 && b[1] == "options") {
		if (w[1] == "directory")
			dir = str(l)
		else if (w[1] == "key-directory")
			kd = str(l)
		else if (w[1] == "managed-keys-directory")
			md = str(l)
		else if (w[1] == "dnssec-policy")
			gp = word(w[2])
	}
	if (d == 1 && b[1] == "view" && w[1] == "dnssec-policy")
		vp[cv] = word(w[2])
	if (d >= 1 && b[d] == "zone") {
		if (w[1] == "type")
			zt[cz] = word(w[2])
		else if (w[1] == "file")
			zf[cz] = str(l)
		else if (w[1] == "journal")
			zj[cz] = str(l)
		else if (w[1] == "update-policy")
			zu[cz] = 1
		else if (w[1] == "inline-signing")
			zs[cz] = word(w[2])
		else if (w[1] == "dnssec-policy")
			zp[cz] = word(w[2])
	}
}
END {
	if (n == 0 || d != 0 || bad) {
		print "error"
		exit
	}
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
	if (dir != "")
		print "dir\tdirectory\t" abs(dir)
	if (kd != "" || dir != "")
		print "dir\tkey-directory\t" abs(kd != "" ? kd : dir)
	if (md != "" || dir != "")
		print "dir\tmanaged-keys-directory\t" abs(md != "" ? md : dir)
	print "end"
}
