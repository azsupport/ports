# security/sudo of azsupport/ports: the official port (Mk/azbsd-official.mk) with
# PAM, without AUDIT (BSM), NLS (translations: gettext), LOGSRVD (sudo_logsrvd, the
# server of the I/O logs of other hosts) and SSL (TLS for that server and for the
# client of log_servers of sudoers) (aZ, 10.11.2026), so without OpenSSL; with the
# fixes of CVE-2026-96512 (11.11.2026), CVE-2026-35535 and of @includedir (12.11.2026).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	security/sudo
OPTIONS_EXCLUDE=	AUDIT LOGSRVD NLS SSL
# no OpenSSL at all: without --enable-openssl the configure of sudo takes any OpenSSL
# it finds while its log client is on (enable_openssl=maybe of configure.ac): the
# libssl and libcrypto of the base system (the check of 13.12.2026, repo-deps), for the
# TLS of the log_servers of sudoers.so and the SHA-2 of the Digest_Spec of sudoers in
# libsudo_util, which without it are sudo's own (lib/util/sha2.c); --disable-openssl
# by the helper of the excluded SSL, which bsd.options.mk applies after the
# CONFIGURE_ARGS= of the official Makefile; post-stage checks that no ELF file of the
# stage needs libssl or libcrypto
SSL_CONFIGURE_OFF=	--disable-openssl
# the fix of CVE-2026-96512 (the time zone of the user), which the official port
# lacks: the three upstream commits, as OpenBSD carries them (see the file); that
# of CVE-2026-35535 (the mailer, which sudo starts by default, e.g. for a user not
# in sudoers, ran as root with the groups of the user) and that of a file of an
# @includedir with ":" in its name (read as a list of paths): the upstream commits
# 3e474c2 and ff0b6be, which no release has yet, as Debian sid carries them on
# 1.9.17p2 (see the files)
EXTRA_PATCHES=	${.CURDIR}/files/patch-CVE-2026-96512:-p1 \
		${.CURDIR}/files/patch-CVE-2026-35535:-p1 \
		${.CURDIR}/files/patch-open_sudoers-includedir:-p1
# the configuration of PAM of the official port (etc/pam.d/sudo.default), with the line
# of aZsupport.com: files/ here (identical but for that line); not its rc.d script
# sudo_logsrvd (LOGSRVD, off here); the patches stay those of the official port
# (PATCHDIR)
FILESDIR=	${.CURDIR}/files

# its libsudo_util.so stripped: the official port installs it as it was linked (no
# debug in our packages, aZ 17.11.2026); then the ELF files of bin, sbin and libexec
# without NEEDED libssl or libcrypto (--disable-openssl above), bin/sudo (setuid:
# file(1) says "setuid ELF"), sudoers.so and libsudo_util.so among them;
# defined before the official Makefile, so that bsd.port.mk runs it in the stage
post-stage:
	@${SETENV} STRIP_CMD="${STRIP_CMD}" ${SH} ${.CURDIR:H:H}/tools/strip-elf.sh ${STAGEDIR}${PREFIX}
	@cd ${STAGEDIR}${PREFIX} || exit 1; \
	for f in bin/sudo libexec/sudo/sudoers.so libexec/sudo/libsudo_util.so; do \
		${FILE} -L -b "$$f" | ${GREP} -q -E '(^| )ELF ' || { ${ECHO_MSG} "===>  $$f is no ELF file of the stage"; exit 1; }; \
	done; \
	n=0; b=""; \
	for f in $$(${FIND} bin sbin libexec -type f | ${SORT}); do \
		${FILE} -b "$$f" | ${GREP} -q -E '(^| )ELF ' || continue; \
		n=$$((n + 1)); \
		l="$$(/usr/bin/readelf -d "$$f" | ${SED} -n -E 's/.*NEEDED.*\[(lib(ssl|crypto)\.so[.0-9]*)\].*/\1/p' | ${TR} '\n' ' ')"; \
		[ -z "$$l" ] || b="$$b $$f: $$l;"; \
	done; \
	[ -z "$$b" ] || { ${ECHO_MSG} "===>  linked with OpenSSL, configured with --disable-openssl:$$b"; exit 1; }; \
	${ECHO_MSG} "===>  $$n ELF files of bin, sbin and libexec: no NEEDED libssl or libcrypto"

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
