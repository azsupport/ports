# mail/opendmarc of azsupport/ports: the official port (Mk/azbsd-official.mk), OpenDMARC
# 1.4.2, the DMARC milter of Postfix (aZ, 16.12.2026), with the options SPF and DOCS off.
# Without SPF (aZ, 16.12.2026 20:18: «тогда выпиливай спф с опендмарк наверно чтобы было
# меньше зависимостей и кода, раз всё равно другой демон этим занимается?»): configure
# without --with-spf, so no WITH_SPF - no check of SPF of its own (SPFSelfValidate), no
# SPFIgnoreResults, no libspf2. The SPF result of a message is that of the SPF policy
# server of Postfix, policyd-spf of mail/py-spf-engine: the first Received-SPF field of the
# message, the one the policy server prepends (opendmarc.c of 1.4.2 reads the first such
# field only, when no Authentication-Results field of a trusted authserv-id has an SPF pass
# of the envelope), so the Received-SPF fields a sender writes lie below it, not read; the
# Authentication-Results fields that come from outside are removed before it by Postfix
# (header_checks "/^Authentication-Results:/ IGNORE", RFC 8601 section 5) and those with
# the trusted authserv-id by OpenDKIM of mail/opendkim too (RemoveARAll: it keeps a field
# it cannot parse, such as one with "=" inside a value, which opendmarc 1.4.2 parses and
# trusts, so RemoveARAll alone is not enough). The libmilter of
# mail/libmilter (WITH_SENDMAIL_PORT, as mail/opendkim: a base system may be built without
# sendmail).
# Without the scripts of the aggregate reports (opendmarc-expire, -import, -importstats,
# -params, -reports: Perl on DBI and DBD::mysql, which read the HistoryFile into MySQL): the
# milter writes no HistoryFile here and sends no report, so the package needs no Perl, no
# p5-* and no client of MySQL (aZ, 26.11.2026 13:09: «лишние зависимости убираем»); after the
# official Makefile RUN_DEPENDS keeps dns/public_suffix_list alone (PublicSuffixList: the
# DMARC record of the organizational domain, RFC 7489 6.6.3) and LIB_DEPENDS the libmilter
# alone (USES=mysql of the official Makefile adds the client library of MySQL, which no file
# of the package links); Perl only to build (USE_PERL5, the shebangs of those scripts).
# The fixes (files/, in this order, each on 1.4.2 without fuzz; 1.4.2 of 2021 is the last
# release, its fixes are in upstream develop): the crashes of upstream ec1e30e5fe9a
# (CVE-2024-25768 and others), the parsers of the ARC fields of upstream b9efc7fc5ea4 and
# 479042b91cfa (a field "ARC-Seal: i=1; none" aborted the milter, a signature of 512
# characters or more crashed it), the bounds of the parser of the Authentication-Results
# fields (ours: 17 or more methods or properties wrote past the struct on the stack), and
# upstream 2c4c094b1ec8, 5d7fccfd17e7, ecd88ba65413 (a DMARC record, the From field, strict
# alignment); mail/research/261216-opendmarc.md of azsupport/azsupport.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	mail/opendmarc
OPTIONS_EXCLUDE=	DOCS SPF
WITH_SENDMAIL_PORT=	yes
USE_PERL5=	build
EXTRA_PATCHES=	${.CURDIR}/files/extra-patch-upstream-ec1e30e \
		${.CURDIR}/files/extra-patch-arc-parsers \
		${.CURDIR}/files/extra-patch-ares-bounds \
		${.CURDIR}/files/extra-patch-upstream-2c4c094 \
		${.CURDIR}/files/extra-patch-upstream-5d7fccf \
		${.CURDIR}/files/extra-patch-upstream-ecd88ba
# the rc.d script opendmarc of the official port, with the line of aZsupport.com:
# files/ here (identical but for that line); the patches of the official port stay
# (PATCHDIR), applied after EXTRA_PATCHES
FILESDIR=	${.CURDIR}/files

# before USES=autoreconf (do-autoreconf, 470 of configure): the subdirectory reports out of
# the build
pre-configure:
	@${REINPLACE_CMD} -e '/^SUBDIRS[[:space:]]*=/s/[[:space:]]reports//' ${WRKSRC}/Makefile.am
	@! ${GREP} -q -E '^SUBDIRS[[:space:]]*=.*reports' ${WRKSRC}/Makefile.am || \
		{ ${ECHO_MSG} "===>  ${WRKSRC}/Makefile.am: reports still in SUBDIRS"; ${FALSE}; }

# after generate-plist (400 of the stage) and do-install: the scripts of the reports and
# their manual pages out of the plist (none of them in the stage), the ELF files stripped
# (tools/strip-elf.sh: the official post-install strips libopendmarc.so.2 alone); defined
# before the official Makefile, which has no post-stage
post-stage:
	@for f in opendmarc-expire opendmarc-import opendmarc-importstats opendmarc-params opendmarc-reports; do \
		[ ! -e ${STAGEDIR}${PREFIX}/sbin/$$f ] || { ${ECHO_MSG} "===>  sbin/$$f in the stage"; exit 1; }; \
		${SED} -i '' -e "\|^sbin/$$f\$$|d" -e "\|^share/man/man8/$$f\.8\.gz\$$|d" ${TMPPLIST}; \
	done
	@! ${GREP} -q -E 'opendmarc-(expire|import|params|reports)' ${TMPPLIST} || \
		{ ${ECHO_MSG} "===>  the plist names a script of the reports still"; ${FALSE}; }
	@${SETENV} STRIP_CMD="${STRIP_CMD}" ${SH} ${.CURDIR:H:H}/tools/strip-elf.sh ${STAGEDIR}${PREFIX}/sbin ${STAGEDIR}${PREFIX}/lib

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"

RUN_DEPENDS:=	${RUN_DEPENDS:M*\:dns/public_suffix_list}
LIB_DEPENDS:=	${LIB_DEPENDS:Mlibmilter.so*}
