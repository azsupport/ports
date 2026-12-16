# ftp/vsftpd-ext-openssl of azsupport/ports: the official ftp/vsftpd-ext
# (Mk/azbsd-official.mk) with VSFTPD_SSL (FTP over TLS, the OpenSSL of security/openssl
# of this tree) and RC_SCRIPT, as the package vsftpd-ext-openssl (the official port
# names it vsftpd-ext-ssl); the same files as vsftpd-ext (aZ, 10.11.2026), the
# same fixes (12.11.2026).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	ftp/vsftpd-ext
PKGNAMESUFFIX=	-openssl
OPTIONS_SLAVE=	RC_SCRIPT VSFTPD_SSL
CONFLICTS_INSTALL=	vsftpd-ext
# CVE-2021-3618 (ALPACA), which vsftpd-ext 3.0.3.1 lacks: the fixes of vsftpd 3.0.5
# on its files, the same file as ftp/vsftpd-ext's (see it): ALPN only "ftp",
# ssl_sni_hostname, the HTTP methods and the 11th unknown command before the login
# close the connection (12.11.2026). And ours, the same files as ftp/vsftpd-ext's
# (aZ, 12.11.2026; each file says what and why): CVE-2026-119567, cmds_allowed and
# cmds_denied take XMKD, XRMD, XCWD, XCUP, XPWD and P@SW as MKD, RMD, CWD, CDUP,
# PWD and PASV; deny_file denies the paths through a denied directory;
# CVE-2026-119568, a data connection over TLS resumes only a session of its own
# login (no stateless session tickets).
# Then deny_file by the real path too, the part of the fix of CVE-2015-1419 that
# vsftpd-ext lacks (Debian 0050, 0070 and 0082): a symbolic link to a denied
# directory or file, made other than by FTP, led past it; and Debian's 0080 (Red
# Hat): a SIGCHLD of a process a PAM module had started and reaped (pam_exec) hung
# the privileged process of the login in wait(2); and openSUSE's: the client socket
# was the stderr of a session, so what a library printed there (NSS, PAM, libwrap)
# went to the FTP client
# The rc.d script vsftpd: the official files/vsftpd.in with the check of ftp in
# /etc/inetd.conf only where the file is there (aZ, 19.11.2026: a base built
# WITHOUT_INETD has none, and grep complained at each start); the patches of the
# official port stay where they are (PATCHDIR of its directory)
FILESDIR=	${.CURDIR}/files
EXTRA_PATCHES=	${.CURDIR}/files/patch-CVE-2021-3618 \
		${.CURDIR}/files/patch-CVE-2026-119567 \
		${.CURDIR}/files/patch-deny_file \
		${.CURDIR}/files/patch-CVE-2026-119568 \
		${.CURDIR}/files/patch-deny_file-realpath \
		${.CURDIR}/files/patch-pam-exec-hang:-p1 \
		${.CURDIR}/files/patch-no-stderr-on-control-connection

# the link of vsftpd on the OpenSSL of security/openssl: the Makefile of vsftpd-ext sets LDFLAGS
# (-fPIE -pie -Wl,-z,relro -Wl,-z,now) in the place of those of the environment, so -lssl -lcrypto
# took the OpenSSL of the base system while its headers were those of security/openssl (the full
# check 49101518949, 13.12.2026: vsftpd-ext-openssl needed libcrypto.so.35 and libssl.so.35);
# post-configure adds them to those of the environment (the -L of OPENSSLLIB of the official port),
# post-stage checks the NEEDED of vsftpd
post-configure:
	@${REINPLACE_CMD} -e '/^LDFLAGS/s/=/+=/' ${WRKSRC}/Makefile

post-stage:
	@d="$$(/usr/bin/readelf -d ${STAGEDIR}${PREFIX}/libexec/vsftpd)" || exit 1; \
	n="$$(printf '%s\n' "$$d" | ${SED} -n -E 's/.*NEEDED.*\[(lib(ssl|crypto)\.so\.[0-9]+)\].*/\1/p' | ${SORT} | ${TR} '\n' ' ')"; \
	[ "$$n" = "libcrypto.so.${OPENSSL_SHLIBVER} libssl.so.${OPENSSL_SHLIBVER} " ] || \
		{ ${ECHO_MSG} "===>  libexec/vsftpd links $${n:-no libssl and libcrypto}, not libcrypto.so.${OPENSSL_SHLIBVER} and libssl.so.${OPENSSL_SHLIBVER} of security/openssl"; exit 1; }

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
