# ---- bsnmp-common.awk of net-mgmt/nagios-check_bsnmp: the part of SNMP of its plugins ----
# Put into each plugin by do-build of the port (in the place of its line BSNMP_COMMON between
# two at signs), so that every plugin is one file. The text is in single quotes of sh: no
# single quote in it (SQ below).
# What a plugin sets before bs_get(), bs_walk(): BS_HOST, BS_PORT, BS_VERSION ("2c" or "3"),
# BS_COMMUNITY; for SNMPv3 BS_USER, BS_LEVEL (noAuthNoPriv, authNoPriv, authPriv),
# BS_AUTHPROTO (md5, sha), BS_AUTHPASS, BS_PRIVPROTO (aes, des), BS_PRIVPASS; BS_TIMEOUT (the
# seconds of one try) and BS_RETRIES (the tries after the first); BS_VERBOSE (the runs of
# bsnmpget and what they printed, without the community, the passwords and the keys).
# BS_STAGE after a timeout of SNMPv3, as Net::SNMP names it: "discovery" (no engine), and
# "synchronization" when the first request after the discovery gets no answer (Net::SNMP sends
# its first authenticated message there: a wrong key or a level the agent refuses); else "".
# SNMPv3 with bsnmpget: the engine of the agent by its discovery (bsnmpget -D, with the user
# and the authentication password: its engine id, boots and time, and the authentication key
# localized to it), the privacy key localized from the privacy password (bsnmpget -K with the
# engine id: nothing sent; the first 16 octets of the key of the hash of the authentication
# protocol, RFC 3414 A.2 and RFC 3826 3.1.2.1), then each request with those keys (-U, -A, -P):
# so the two passwords may differ, which the one SNMPPASSWD of bsnmpget cannot do.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

function bs_shq(s,    n, p, k, o) {
	n = split(s, p, SQ)
	o = SQ p[1]
	for (k = 2; k <= n; k++)
		o = o SQ "\\" SQ SQ p[k]
	return o SQ
}
function bs_init() {
	SQ = "\047"
	STX = "\001"
	ETX = "\002"
	BSNMPGET = "/usr/bin/bsnmpget"
	BSNMPWALK = "/usr/bin/bsnmpwalk"
	BS_V3READY = 0
	BS_V3OK = 0
	BS_ERR = ""
	BS_STAGE = ""
	BS_TIMEDOUT = 0
}
# the server of -s of bsnmpget: an IPv6 address in brackets
function bs_server(withcomm,    h) {
	h = BS_HOST
	if (index(h, ":") && substr(h, 1, 1) != "[")
		h = "[" h "]"
	if (withcomm)
		return "udp::" BS_COMMUNITY "@" h ":" BS_PORT
	return "udp::" h ":" BS_PORT
}
# one run of a command through sh: OUTL[1..NOUT] its standard output (OUTNL[k]: the line
# ended with a newline, not cut by a mark), ERRL[1..NERR] its standard error, BRC its exit
# status; the lines of its standard error are marked by STX, its status by ETX
function bs_run(cmd, shown,    full, line, p1, p2, p, eol) {
	if (BS_VERBOSE)
		printf "run: %s\n", shown
	full = "{ { " cmd " 2>&1 1>&3 3>&-; printf \"\\002%d\\n\" \"$?\" 1>&3; } | while IFS= read -r l || [ -n \"$l\" ]; do printf \"\\001%s\\n\" \"$l\"; done; } 3>&1"
	NOUT = 0
	NERR = 0
	BRC = ""
	while ((full | getline line) > 0) {
		if (BS_VERBOSE) {
			p = line
			gsub(STX, "(stderr) ", p)
			gsub(ETX, "(exit) ", p)
			print "  " bs_mask(p)
		}
		p1 = index(line, STX)
		p2 = index(line, ETX)
		if (p1 == 0 && p2 == 0) {
			OUTL[++NOUT] = line
			OUTNL[NOUT] = 1
			continue
		}
		p = (p1 && (p2 == 0 || p1 < p2)) ? p1 : p2
		if (p > 1) {
			OUTL[++NOUT] = substr(line, 1, p - 1)
			OUTNL[NOUT] = 0
		}
		if (p == p1)
			ERRL[++NERR] = substr(line, p + 1)
		else
			BRC = substr(line, p + 1)
	}
	close(full)
}
# a line of bsnmpget for the verbose output: its keys (0x and 32 hex digits or more) hidden
function bs_mask(s,    o) {
	o = ""
	while (match(s, /0x[0-9a-fA-F]+/)) {
		o = o substr(s, 1, RSTART - 1) ((RLENGTH >= 34) ? "0x<key>" : substr(s, RSTART, RLENGTH))
		s = substr(s, RSTART + RLENGTH)
	}
	return o s
}
# what bsnmpget said on its standard error, in one line
function bs_errtext(    k, s) {
	s = ""
	for (k = 1; k <= NERR; k++)
		s = s ((s == "") ? "" : "; ") ERRL[k]
	return s
}
# after a run: 1 when the agent did not answer (bsnmpget exits with 0 then, and says why on its
# standard error: the end of its tries, or a refusal of the port), with BS_ERR
function bs_noanswer(    k) {
	for (k = 1; k <= NERR; k++) {
		if (ERRL[k] ~ /: (Operation timed out|Connection refused)$/) {
			BS_TIMEDOUT = 1
			BS_ERR = ERRL[k]
			return 1
		}
	}
	return 0
}
# the options of bsnmpget for the version and the credentials (v3: after bs_v3())
function bs_cred(    s) {
	if (BS_VERSION != "3")
		return "-v 2"
	s = "-v 3 -U " bs_shq("engine=" BS_ENGINE ",engine-boots=" BS_BOOTS ",engine-time=" BS_ETIME ",name=" BS_USER)
	if (BS_LEVEL != "noAuthNoPriv")
		s = s " -A " bs_shq("proto=" BS_AUTHPROTO ",key=" BS_AKEY)
	if (BS_LEVEL == "authPriv")
		s = s " -P " bs_shq("proto=" BS_PRIVPROTO ",key=" BS_PKEY)
	return s
}
function bs_cred_shown() {
	if (BS_VERSION != "3")
		return "-v 2"
	return "-v 3 -U engine=" BS_ENGINE ",engine-boots=" BS_BOOTS ",engine-time=" BS_ETIME ",name=" BS_USER ((BS_LEVEL != "noAuthNoPriv") ? " -A proto=" BS_AUTHPROTO ",key=<key>" : "") ((BS_LEVEL == "authPriv") ? " -P proto=" BS_PRIVPROTO ",key=<key>" : "")
}
# the key a password gives for the hash of proto, localized to the engine BS_ENGINE (bsnmpget -K:
# no request); "" with BS_ERR when bsnmpget gives none
function bs_v3key(proto, pass,    cmd, k, key) {
	cmd = "SNMPAUTH=" proto " SNMPPASSWD=" bs_shq(pass) " " BSNMPGET " -v 3 -K -o verbose -U " bs_shq("engine=" BS_ENGINE) " -s " bs_shq(bs_server(0))
	bs_run(cmd, "SNMPAUTH=" proto " SNMPPASSWD=<password> " BSNMPGET " -v 3 -K -o verbose -U engine=" BS_ENGINE " -s " bs_server(0))
	key = ""
	for (k = 1; k <= NOUT; k++)
		if (OUTL[k] ~ /^(MD5|SHA) : 0x[0-9a-f]+$/)
			key = substr(OUTL[k], 7)
	if (length(key) < 34) {
		BS_ERR = "bsnmpget -K gave no key" ((NERR > 0) ? " (" bs_errtext() ")" : "")
		return ""
	}
	return key
}
# SNMPv3: the discovery of the engine of the agent and the keys of the user; 1 when done, else
# 0 with BS_ERR (BS_TIMEDOUT: no answer)
function bs_v3(    cmd, shown, k, l) {
	if (BS_V3READY)
		return 1
	if (BS_USER == "" || BS_USER ~ /[,=]/) {
		BS_ERR = "the user of SNMPv3 is empty or has \",\" or \"=\", which the options of bsnmpget cannot carry"
		return 0
	}
	cmd = "SNMPUSER=" bs_shq(BS_USER)
	shown = "SNMPUSER=" BS_USER
	if (BS_LEVEL != "noAuthNoPriv") {
		cmd = cmd " SNMPAUTH=" BS_AUTHPROTO " SNMPPASSWD=" bs_shq(BS_AUTHPASS)
		shown = shown " SNMPAUTH=" BS_AUTHPROTO " SNMPPASSWD=<password>"
	}
	cmd = cmd " " BSNMPGET " -v 3 -D -o verbose -t " BS_TIMEOUT " -r " BS_RETRIES " -s " bs_shq(bs_server(0))
	shown = shown " " BSNMPGET " -v 3 -D -o verbose -t " BS_TIMEOUT " -r " BS_RETRIES " -s " bs_server(0)
	bs_run(cmd, shown)
	if (bs_noanswer()) {
		BS_STAGE = "discovery"
		return 0
	}
	BS_ENGINE = ""
	BS_BOOTS = ""
	BS_ETIME = ""
	BS_AKEY = ""
	for (k = 1; k <= NOUT; k++) {
		l = OUTL[k]
		if (l ~ /^Engine ID 0x[0-9a-f]+$/)
			BS_ENGINE = substr(l, 11)
		else if (l ~ /^Boots : [0-9]+[ \t]+Time : -?[0-9]+$/) {
			sub(/^Boots : /, "", l)
			BS_BOOTS = l
			sub(/[ \t].*$/, "", BS_BOOTS)
			sub(/^[0-9]+[ \t]+Time : /, "", l)
			BS_ETIME = l
		} else if (l ~ /^(MD5|SHA) : 0x[0-9a-f]+$/)
			BS_AKEY = substr(l, 7)
	}
	if (BS_ENGINE == "" || BS_BOOTS == "") {
		BS_ERR = "no engine of SNMPv3 discovered" ((NERR > 0) ? " (" bs_errtext() ")" : "")
		return 0
	}
	if (BS_LEVEL != "noAuthNoPriv" && BS_AKEY == "") {
		BS_ERR = "no authentication key from the discovery" ((NERR > 0) ? " (" bs_errtext() ")" : "")
		return 0
	}
	if (BS_LEVEL == "authPriv") {
		if (BS_PRIVPASS == BS_AUTHPASS)
			BS_PKEY = BS_AKEY
		else if ((BS_PKEY = bs_v3key(BS_AUTHPROTO, BS_PRIVPASS)) == "")
			return 0
		# the privacy key: 16 octets (AES-128; DES: the key and the pre-IV)
		BS_PKEY = substr(BS_PKEY, 1, 34)
	}
	BS_V3READY = 1
	return 1
}
# the lines bsnmpget -o verbose prints before the values of SNMPv3 (its engine, its keys)
function bs_preamble(l) {
	return (l ~ /^Engine ID 0x/ || l ~ /^Boots : / || l ~ /^Localized keys for / || l ~ /^(MD5|SHA|DES|AES) : 0x/)
}
# the text of a value of bsnmpget -o verbose: BS_T its type (Integer, OctetString, OID,
# IpAddress, Counter32, Gauge, TimeTicks, Counter64; an empty OctetString has none) and BS_V the
# value; 0 when it is not one
function bs_value(v) {
	if (v == "") {
		BS_T = "OctetString"
		BS_V = ""
		return 1
	}
	if (match(v, /^(Integer|OctetString|OID|IpAddress|Counter32|Gauge|TimeTicks|Counter64) : /)) {
		BS_T = substr(v, 1, RLENGTH - 3)
		BS_V = substr(v, RLENGTH + 1)
		return 1
	}
	return 0
}
# bs_get(n, OID): one request GET of the OIDs OID[1..n] (numbers without the leading dot), one
# PDU, as Net::SNMP sends them: VAL[i] and TYP[i] (the type; noSuchObject, noSuchInstance or
# endOfMibView when the agent has no value). "ok", "timeout" or "error" with BS_ERR
function bs_get(n, OID,    cmd, shown, s, k, i, pre, nxt, p, v, m, nm, MS) {
	BS_ERR = ""
	BS_STAGE = ""
	BS_TIMEDOUT = 0
	if (BS_VERSION == "3" && !bs_v3())
		return BS_TIMEDOUT ? "timeout" : "error"
	cmd = BSNMPGET " -n -o verbose " bs_cred() " -t " BS_TIMEOUT " -r " BS_RETRIES " -s " bs_shq(bs_server(BS_VERSION != "3"))
	shown = BSNMPGET " -n -o verbose " bs_cred_shown() " -t " BS_TIMEOUT " -r " BS_RETRIES " -s " ((BS_VERSION != "3") ? "udp::<community>@" substr(bs_server(0), 6) : bs_server(0))
	for (i = 1; i <= n; i++) {
		cmd = cmd " " bs_shq(OID[i])
		shown = shown " " OID[i]
	}
	bs_run(cmd, shown)
	if (bs_noanswer()) {
		if (BS_VERSION == "3" && !BS_V3OK)
			BS_STAGE = "synchronization"
		return "timeout"
	}
	if (BS_VERSION == "3")
		BS_V3OK = 1
	s = ""
	for (k = 1; k <= NOUT; k++) {
		if (OUTNL[k] && bs_preamble(OUTL[k]))
			continue
		if (OUTL[k] ~ /^Agent .* returned error *$/ || index(OUTL[k], " caused error - ") || OUTL[k] == "Invalid error index in PDU") {
			BS_ERR = BS_ERR ((BS_ERR == "") ? "" : ": ") OUTL[k]
			sub(/ +$/, "", BS_ERR)
			continue
		}
		s = s OUTL[k] (OUTNL[k] ? "\n" : "")
	}
	if (BS_ERR != "")
		return "error"
	nm = 0
	for (k = 1; k <= NERR; k++)
		if (ERRL[k] == "No Such Object" || ERRL[k] == "No Such Instance")
			MS[++nm] = ERRL[k]
	m = 0
	for (i = 1; i <= n; i++) {
		pre = OID[i] " = "
		if (substr(s, 1, length(pre)) != pre) {
			BS_ERR = (NERR > 0) ? bs_errtext() : ("unexpected output of bsnmpget: " substr(s, 1, 200))
			return "error"
		}
		s = substr(s, length(pre) + 1)
		nxt = (i < n) ? OID[i + 1] " = " : ""
		if (s == "" || (nxt != "" && substr(s, 1, length(nxt)) == nxt)) {
			m++
			TYP[i] = (m <= nm && MS[m] == "No Such Instance") ? "noSuchInstance" : "noSuchObject"
			VAL[i] = ""
			continue
		}
		p = index(s, "\n")
		if (p == 0) {
			v = s
			s = ""
		} else {
			v = substr(s, 1, p - 1)
			s = substr(s, p + 1)
		}
		if (v == "End of Mib View") {
			TYP[i] = "endOfMibView"
			VAL[i] = ""
			continue
		}
		if (!bs_value(v)) {
			BS_ERR = "unexpected output of bsnmpget: " OID[i] " = " v
			return "error"
		}
		TYP[i] = BS_T
		VAL[i] = BS_V
	}
	return "ok"
}
# bs_walk(root): the objects of the subtree root (a number without the leading dot), as
# Net::SNMP get_table gives them: WN of them, WO[k] the OID, WT[k] the type, WV[k] the value.
# "ok" (WN may be 0: an empty table), "timeout" or "error" with BS_ERR
function bs_walk(root,    cmd, shown, k, l, p) {
	BS_ERR = ""
	BS_STAGE = ""
	BS_TIMEDOUT = 0
	WN = 0
	if (BS_VERSION == "3" && !bs_v3())
		return BS_TIMEDOUT ? "timeout" : "error"
	cmd = BSNMPWALK " -n -o verbose " bs_cred() " -t " BS_TIMEOUT " -r " BS_RETRIES " -s " bs_shq(bs_server(BS_VERSION != "3")) " " bs_shq(root)
	shown = BSNMPWALK " -n -o verbose " bs_cred_shown() " -t " BS_TIMEOUT " -r " BS_RETRIES " -s " ((BS_VERSION != "3") ? "udp::<community>@" substr(bs_server(0), 6) : bs_server(0)) " " root
	bs_run(cmd, shown)
	if (bs_noanswer()) {
		if (BS_VERSION == "3" && !BS_V3OK)
			BS_STAGE = "synchronization"
		return "timeout"
	}
	if (BS_VERSION == "3")
		BS_V3OK = 1
	for (k = 1; k <= NOUT; k++) {
		l = OUTL[k]
		if (bs_preamble(l))
			continue
		if (l ~ /^Agent .* returned error *$/ || index(l, " caused error - ")) {
			BS_ERR = BS_ERR ((BS_ERR == "") ? "" : ": ") l
			sub(/ +$/, "", BS_ERR)
			continue
		}
		if ((p = index(l, " = ")) == 0 || substr(l, 1, length(root) + 1) != root ".")
			continue
		if (!bs_value(substr(l, p + 3)))
			continue
		WO[++WN] = substr(l, 1, p - 1)
		WT[WN] = BS_T
		WV[WN] = BS_V
	}
	if (BS_ERR != "")
		return "error"
	if (WN == 0 && NERR > 0 && BRC != "0") {
		BS_ERR = bs_errtext()
		return "error"
	}
	return "ok"
}
# the seconds of the clock (date of the base system)
function bs_now(    t, c) {
	c = "/bin/date +%s"
	c | getline t
	close(c)
	return t + 0
}
# a number as Perl prints it: an integer below 2^64 by its digits, else "%.15g" (an NV)
function pnstr(x) {
	if (x == int(x) && x < 18446744073709551616 && x > -9223372036854775809)
		return sprintf("%.0f", x)
	return sprintf("%.15g", x)
}
# a string of hex octets of bsnmpget (a value of OctetString that is not printable) as text
function bs_unhex(v,    k, n, o, c, d, x) {
	if (v !~ /^0x([0-9a-fA-F][0-9a-fA-F])+$/)
		return v
	x = "0123456789abcdef"
	v = tolower(substr(v, 3))
	o = ""
	n = length(v)
	for (k = 1; k < n; k += 2) {
		c = index(x, substr(v, k, 1)) - 1
		d = index(x, substr(v, k + 1, 1)) - 1
		o = o sprintf("%c", c * 16 + d)
	}
	return o
}
# the options as Getopt::Long takes them with "bundling", for the plugins that were Perl:
# go_def("x|long|...", kind): the names of an option, the first its own; kind "!" (a flag), "=s"
# and "=i" (a value it must have: a string, an integer), ":s" and ":i" (a value it may have).
# One character: -x, bundled (-vx, a value of the last one after it: -xVALUE, or the next
# argument); more: --long, --long=VALUE (any case, a unique prefix too). go_parse() sets
# GO[name] and GOSET[name], GO_ARGS[1..GO_NARGS] the other arguments; what Getopt::Long warns
# about goes to the standard error, and GO_ERR is set (its GetOptions returns false then)
function go_def(names, kind,    n, a, k) {
	n = split(names, a, "|")
	for (k = 1; k <= n; k++) {
		if (length(a[k]) == 1)
			GO_SHORT[a[k]] = a[1]
		else
			GO_LONG[tolower(a[k])] = a[1]
	}
	GO_KIND[a[1]] = kind
}
function go_warn(msg) {
	printf "%s\n", msg > "/dev/stderr"
	GO_ERR = 1
}
function go_set(name, shown, val, has,    kind) {
	kind = GO_KIND[name]
	if (kind == "!") {
		GO[name] = 1
		GOSET[name] = 1
		return
	}
	if (!has) {
		if (substr(kind, 1, 1) == "=") {
			go_warn("Option " shown " requires an argument")
			return
		}
		val = (kind == ":i") ? 0 : ""
	}
	if (substr(kind, 2) == "i" && val !~ /^[-+]?[0-9]+$/) {
		go_warn("Value \"" val "\" invalid for option " shown " (number expected)")
		return
	}
	GO[name] = val
	GOSET[name] = 1
}
# 1 when the argument i may be the value of an option of kind (and is taken)
function go_takes(kind, i,    a) {
	if (i >= ARGC)
		return 0
	a = ARGV[i]
	if (substr(kind, 1, 1) == "=")
		return 1
	if (substr(kind, 2) == "i")
		return (a ~ /^[-+]?[0-9]+$/)
	return (a == "-" || substr(a, 1, 1) != "-")
}
function go_parse(    i, a, n, j, c, name, eq, val, k, cnt, hit) {
	GO_NARGS = 0
	GO_ERR = 0
	for (i = 1; i < ARGC; i++) {
		a = ARGV[i]
		if (a == "--") {
			for (i++; i < ARGC; i++)
				GO_ARGS[++GO_NARGS] = ARGV[i]
			break
		}
		if (substr(a, 1, 2) == "--") {
			name = substr(a, 3)
			eq = index(name, "=")
			if (eq) {
				val = substr(name, eq + 1)
				name = substr(name, 1, eq - 1)
			}
			n = tolower(name)
			if (!(n in GO_LONG)) {
				cnt = 0
				for (k in GO_LONG)
					if (substr(k, 1, length(n)) == n && (cnt == 0 || GO_LONG[k] != hit)) {
						cnt++
						hit = GO_LONG[k]
					}
				if (cnt != 1 || n == "") {
					go_warn((cnt > 1 ? "Option " name " is ambiguous" : "Unknown option: " n))
					continue
				}
				n = hit
			} else
				n = GO_LONG[n]
			if (GO_KIND[n] == "!") {
				if (eq)
					go_warn("Option " name " does not take an argument")
				else
					go_set(n, name, "", 0)
				continue
			}
			if (eq)
				go_set(n, name, val, 1)
			else if (go_takes(GO_KIND[n], i + 1))
				go_set(n, name, ARGV[++i], 1)
			else
				go_set(n, name, "", 0)
			continue
		}
		if (substr(a, 1, 1) == "-" && a != "-") {
			for (j = 2; j <= length(a); j++) {
				c = substr(a, j, 1)
				if (!(c in GO_SHORT)) {
					go_warn("Unknown option: " c)
					continue
				}
				n = GO_SHORT[c]
				if (GO_KIND[n] == "!") {
					go_set(n, c, "", 0)
					continue
				}
				if (j < length(a))
					go_set(n, c, substr(a, j + 1), 1)
				else if (go_takes(GO_KIND[n], i + 1))
					go_set(n, c, ARGV[++i], 1)
				else
					go_set(n, c, "", 0)
				break
			}
			continue
		}
		GO_ARGS[++GO_NARGS] = a
	}
}
# ---- end of bsnmp-common.awk ----
