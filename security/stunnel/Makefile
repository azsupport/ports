# security/stunnel of azsupport/ports: the official port (Mk/azbsd-official.mk), the TLS
# wrapper of plain network services, stunnel 5.82 (aZ, 19.11.2026: «stunnel добавь в
# наши порты ещё»), with the options of aZ (23.11.2026: «да»): IPV6 and the PTHREAD
# model of threads (the defaults of the official port); without FIPS (the FIPS mode of
# OpenSSL), LIBWRAP (TCP wrappers: none in his configurations), the FORK and UCONTEXT
# models, DOCS and EXAMPLES (the make.conf of the builds); the OpenSSL of security/openssl
# of this tree, its rc.d script stunnel, the user and the group stunnel; no bin/stunnel3.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	security/stunnel
OPTIONS_EXCLUDE=	FIPS FORK LIBWRAP UCONTEXT
# the rc.d script stunnel, its conf.d/00-daemon.conf and the message of the official
# port, with the line of aZsupport.com: files/ and pkg-message here (identical but for
# that line)
FILESDIR=	${.CURDIR}/files
PKGMESSAGE=	${.CURDIR}/pkg-message

# no bin/stunnel3 (aZ, 23.11.2026: «убирай»): the wrapper of the command line of
# stunnel 3.x, a Perl script, and Perl is for the build alone (USE_PERL5=build of the
# official port), so on the servers it could not run. Out of the stage and the plist
# (generate-plist comes before post-stage); defined before the official Makefile, so
# that bsd.port.mk runs it in the stage
post-stage:
	${RM} ${STAGEDIR}${PREFIX}/bin/stunnel3
	@${SED} -i '' -e '/^bin\/stunnel3$$/d' ${TMPPLIST}

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
