# security/acme.sh of azsupport/ports: the official port (Mk/azbsd-official.mk), acme.sh
# 3.1.8 (aZ, 08.12.2026 18:14: «добавь ещё нам порты acme.sh и iperf3»), the ACME client in
# shell that the servers of aZ run as the user acme, with the options of the official default
# and EXAMPLES on (an OPTIONS_SLAVE: off in the make.conf of the builds; aZ, 08.12.2026 20:10:
# «хорошо»), as the hooks of acme.sh are there and not in the script: dnsapi/ (dns_nsupdate.sh,
# the DNS-01 of the servers through the update-policy of their named), deploy/ and notify/,
# which acme.sh finds in its home (the official port links them into /var/db/acme/.acme.sh);
# STANDALONE on, as in the official default (aZ, 08.12.2026 20:10: «добавляй в дерево портов
# socat»): --standalone, the server of HTTP-01 acme.sh runs itself on port 80, listens
# through socat of net/socat of this tree (--alpn, on 443, runs openssl s_server). CURL (curl
# of ftp/curl of this tree); no BINDTOOLS (nsupdate of dns/bind-tools of this tree: bind920
# installs it where named runs, pkg install bind-tools where acme.sh updates the named of
# another server), IDN, DOCS.
# The patches (EXTRA_PATCHES: the PATCHDIR of the port is that of the official one, which has
# none), in this order:
# files/patch-acme.sh: ACME_PACKAGED on, the variable acme.sh has for the packages of the
# distributions (7fa30182, issue 7135): acme.sh --upgrade and the AUTO_UPGRADE of its cron
# refuse, pkg upgrade updates it; --install copies nothing into the home.
# files/patch-acme.sh-keylength: domain keys ec-256 by default, as Cloudflare serves its
# certificates (aZ, 12.12.2026 13:27: «делаем как на клаудфларе»; ports/research/
# 261212-acme-ec256-ec384.md of azsupport/azsupport): a new key of ec-256 made without --force,
# a renewal keeping the key length of the certificate; the account key as in 3.1.8 (ec-384 by
# default, ec-256 with --force).
# files/patch-acme.sh-dnssleep: without --dnssleep, dns-01 waits DEFAULT_DNS_SLEEP seconds, 0
# unless account.conf sets another, with no checks of the TXT records through public DNS over
# HTTPS (aZ, 12.12.2026 13:29: «давай по умолчанию 0 и если кто-то хочет задать больше, то
# может через опцию эту»); --dnssleep <seconds> as it was, saved for the domain.
# Not set (aZ, 12.12.2026 13:29): --cert-profile (classic, 90 days: «меньше дней точно не
# надо»), --ocsp («не ставить»: Let's Encrypt has no OCSP); no second certificate of RSA 2048
# (aZ, 13:31: for the speed no use, it serves only the clients without ECDSA).
# The owners of the configuration (aZ, 08.12.2026 15:41: the configuration root's, the group
# of the program read only; ports/research/261208-acme-iperf3.md of azsupport/azsupport):
# account.conf is acme.sh's own, as the official port has it, acme:acme 0640 in /var/db/acme
# 0750: acme.sh writes it itself at its runs, a new file in the directory moved over it
# (_write_conf, _setopt: the server and key of nsupdate and the keys of the other DNS APIs as
# SAVED_..., at each issue and renewal of dnsapi/; the e-mail of the account, NOTIFY_...), and
# so are the files of each domain and ca/; it runs as acme, never as root, which would run the
# shell code of account.conf (acme.sh sources it). The samples of newsyslog and cron: root's.
# files/ here: those of the official port with the line of aZBSD.com and aZsupport.com (the
# message: with the notes of this package, the line ssl_ecdh_curve
# X25519MLKEM768:X25519:prime256v1 for nginx, aZ 12.12.2026 13:27), and the patches;
# pkg-post-install too (the log of acme.sh), which also gives /var/db/acme its 0750 (the
# @dir of the plist): the pre-install of USERS makes the home with install -d, 0755, before
# pkg extracts the package, at each installation and upgrade, and pkg keeps the mode of a
# directory that is there (build-jail.yml 49011424802: 755 after the installation).
# account.conf.sample (pkg makes account.conf of it): DEFAULT_ACME_SERVER of Let's Encrypt,
# the CA of new certificates (3.1.8: ZeroSSL), and no DEFAULT_DNS_SLEEP="10", which 3.1.8 did
# not read and files/patch-acme.sh-dnssleep reads. The example of cron: a PATH with
# LOCALBASE/bin and LOCALBASE/sbin (nsupdate, curl, socat): acme.sh adds to the PATH of cron
# the USER_PATH of account.conf, which it writes itself at each run outside cron.
#
# acme.sh 3.1.8 (10.12.2026) ahead of the official port at the pin (3.1.7_1): the version (a
# variable of the command line: the PORTVERSION= of the official Makefile does not replace
# it), the distinfo and the pkg-plist (five hooks more in dnsapi/) of freebsd-ports
# 0a2dfacc5b, its update to 3.1.8 (10.12.2026), here; the files of the official port are the
# same at both. 3.1.8 keeps the data of the CA out of the eval of the deploy hooks (b90c487c:
# only whole CERTIFICATE blocks of its answer go into ca.cer and fullchain.cer), refuses a new
# key of ec-256 without --force and renews a certificate of ec-256 on a new key of ec-384
# (b2ef1dda, as Let's Encrypt recommends; a certificate of a CSR of the user's own, or issued
# with --keylength ec-256 --force, keeps its key), makes new keys ec-384 by default (5891cc04,
# f394df7d), and has NSUPDATE_FOLLOW_CNAME for dns_nsupdate.sh (22d14408); the keys of ec-384
# are those files/patch-acme.sh-keylength keeps to the account key. Back to the official
# version once the pin has 3.1.8 or later, the files and patches of this port kept.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	security/acme.sh
OPTIONS_SLAVE=	EXAMPLES
DISTINFO_FILE=	${.CURDIR}/distinfo
PLIST=		${.CURDIR}/pkg-plist
.MAKEFLAGS:	PORTVERSION=3.1.8
FILESDIR=	${.CURDIR}/files
EXTRA_PATCHES=	${.CURDIR}/files/patch-acme.sh \
		${.CURDIR}/files/patch-acme.sh-keylength \
		${.CURDIR}/files/patch-acme.sh-dnssleep
PKGPOSTINSTALL=	${.CURDIR}/pkg-post-install
# the example of cron (EXAMPLES): a configuration file a server copies (Mk/azbsd-copyright.sh)
AZBSD_CONFIG_FILES=	share/examples/acme.sh/acme.sh-cron.d

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
