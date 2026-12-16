# mail/libspf2 of azsupport/ports: the official port (Mk/azbsd-official.mk), libspf2
# 1.2.11 (shevek/libspf2 d14abff, with the fixes of CVE-2021-20314, CVE-2021-33912,
# CVE-2021-33913 and CVE-2023-42118), the SPF check of mail/opendmarc (SPFSelfValidate;
# aZ, 16.12.2026 17:05: OpenDMARC on as6). The SPF code built into OpenDMARC 1.4.2 (configure
# --with-spf without libspf2) is not used: its macro expansion writes past its stack
# buffer (opendmarc_spf_macro_expand, no bound on the output; ASan, 16.12.2026: an SPF
# record "a:%{d}%{d}..." of the domain of the envelope, which the sender controls), and
# upstream calls it a fallback, libspf2 the path of production
# (mail/research/261216-opendmarc.md of azsupport/azsupport).
# Without the static programs spf_example_static, spfd_static, spfquery_static and
# spftest_static of the official package: our ports link the shared libraries (aZ,
# 13.12.2026 11:37); spfquery, spftest, spfd and spf_example stay, on libspf2.so.2.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	mail/libspf2

# <string.h> for memset() of spf_utils.c: with autoconf 2.70 and later (USES=autoreconf)
# it is an implicit declaration, an error of clang 16 and later (pkgsrc and Alpine carry
# the same; files/extra-patch-src_libspf2_spf__utils.c)
EXTRA_PATCHES=	${.CURDIR}/files/extra-patch-src_libspf2_spf__utils.c

# after generate-plist (400 of the stage) and do-install: the static programs out of the
# stage and of the plist; defined before the official Makefile, which has no post-stage
post-stage:
	@for f in spf_example_static spfd_static spfquery_static spftest_static; do \
		${RM} ${STAGEDIR}${PREFIX}/bin/$$f; \
		${SED} -i '' -e "\|^bin/$$f\$$|d" ${TMPPLIST}; \
	done
	@! ${GREP} -q '_static$$' ${TMPPLIST} || \
		{ ${ECHO_MSG} "===>  the plist names a static program still: $$(${GREP} '_static$$' ${TMPPLIST} | ${TR} '\n' ' ')"; ${FALSE}; }

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
