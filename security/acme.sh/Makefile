# security/acme.sh of azsupport/ports: the official port (Mk/azsupport-official.mk), acme.sh
# 3.1.7 (aZ, 08.12.2026 18:14: «добавь ещё нам порты acme.sh и iperf3»), the ACME client in
# shell that the servers of aZ run as the user acme, with the options of the official default
# but two: EXAMPLES on (an OPTIONS_SLAVE: off in the make.conf of the builds), as the hooks of
# acme.sh are there and not in the script: dnsapi/ (dns_nsupdate.sh, the DNS-01 of the servers
# through the update-policy of their named), deploy/ and notify/, which acme.sh finds in its
# home (the official port links them into /var/db/acme/.acme.sh); STANDALONE off: its net/socat,
# not a port of this tree (aZ, 26.11.2026 13:09: the repository self-contained, no needless
# dependencies), is only for --standalone, the server of HTTP-01 acme.sh runs itself on 80,
# where nginx and Apache listen (--alpn, on 443, runs openssl s_server). CURL (curl of
# ftp/curl of this tree); no BINDTOOLS (nsupdate of dns/bind-tools of this tree: bind920
# installs it where named runs, pkg install bind-tools where acme.sh updates the named of
# another server), IDN, DOCS.
# files/patch-acme.sh: ACME_PACKAGED on, the variable acme.sh has for the packages of the
# distributions (7fa30182, issue 7135): acme.sh --upgrade and the AUTO_UPGRADE of its cron
# refuse, pkg upgrade updates it; --install copies nothing into the home.
# The owners of the configuration (aZ, 08.12.2026 15:41: the configuration root's, the group
# of the program read only; ports/research/261208-acme-iperf3.md of azsupport/azsupport):
# account.conf is acme.sh's own, as the official port has it, acme:acme 0640 in /var/db/acme
# 0750: acme.sh writes it itself at its runs, a new file in the directory moved over it
# (_write_conf, _setopt: the server and key of nsupdate and the keys of the other DNS APIs as
# SAVED_..., at each issue and renewal of dnsapi/; the e-mail of the account, NOTIFY_...), and
# so are the files of each domain and ca/; it runs as acme, never as root, which would run the
# shell code of account.conf (acme.sh sources it). The samples of newsyslog and cron: root's.
# files/ here: those of the official port with the line of aZsupport.com (the message: with
# the notes of this package), and the patch; pkg-post-install too (the log of acme.sh).
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZSUPPORT_OFFICIAL=	security/acme.sh
OPTIONS_SLAVE=	EXAMPLES
OPTIONS_EXCLUDE=	STANDALONE
FILESDIR=	${.CURDIR}/files
PKGPOSTINSTALL=	${.CURDIR}/pkg-post-install
# the example of cron (EXAMPLES): a configuration file a server copies (Mk/azsupport-copyright.sh)
AZSUPPORT_CONFIG_FILES=	share/examples/acme.sh/acme.sh-cron.d

.include "${.CURDIR:H:H}/Mk/azsupport-official.mk"
