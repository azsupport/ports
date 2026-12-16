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
# The configuration root's, read by the group stunnel (aZ, 08.12.2026 15:41:
# «почему бы не делать рута владельцем, а группой юзера программы давать только
# чтение?», as textproc/manticore): stunnel reads it as root at its start, drops
# to setuid and setgid of conf.d/00-daemon.conf (stunnel) and reads it again as
# that user at a reload (SIGHUP), with its certificates and keys; so in the same
# post-stage ETCDIR and conf.d root:stunnel 0750, stunnel.conf-sample and
# 00-daemon.conf root:stunnel 0640 (root:wheel 0755 and 0644 in the official
# port); pkg changes no configuration installed before: the rc script warns,
# with the commands
# A new ETCDIR is made by pkg-install (files/pkg-install.in, made in the same
# post-stage) before the extraction, root:stunnel 0750: pkg (2.9.2 of the builds,
# 2.9.4, and its main of 11.12.2026) extracts a directory that is not there into a
# temporary one, makes conf.d in it as it writes conf.d/00-daemon.conf, which pkg
# create puts before the directories, and keeps the owner and mode of a directory
# it then finds there (create_dir of libpkg/pkg_add.c): conf.d was root:wheel 0755
# on a system without stunnel; in an ETCDIR that is there conf.d is a new one, and
# gets the owner and mode of the plist (the same as textproc/opensearch217, the
# check of 08.12.2026, build-jail.yml 48130713140)
PKGINSTALL=	${WRKDIR}/pkg-install
post-stage:
	${RM} ${STAGEDIR}${PREFIX}/bin/stunnel3
	@${SED} -i '' -e '/^bin\/stunnel3$$/d' \
		-e 's|^@dir etc/stunnel$$|@dir(root,${STUNNEL_GROUP},0750) etc/stunnel|' \
		-e 's|^@dir etc/stunnel/conf\.d$$|@dir(root,${STUNNEL_GROUP},0750) etc/stunnel/conf.d|' \
		-e 's|^etc/stunnel/stunnel\.conf-sample$$|@(root,${STUNNEL_GROUP},0640) etc/stunnel/stunnel.conf-sample|' \
		-e 's|^etc/stunnel/conf\.d/00-daemon\.conf$$|@(root,${STUNNEL_GROUP},0640) etc/stunnel/conf.d/00-daemon.conf|' ${TMPPLIST}
	@[ "$$(${GREP} -c -E '^@(dir)?\(root,${STUNNEL_GROUP},0(750|640)\) etc/stunnel' ${TMPPLIST})" = 4 ] || \
		{ ${ECHO_MSG} "the plist of the official port: not the two directories and two files of etc/stunnel: $$(${GREP} 'etc/stunnel' ${TMPPLIST} | ${TR} '\n' ' ')"; ${FALSE}; }
	@${SED} -e 's|%%ETCDIR%%|${ETCDIR}|g' -e 's|%%STUNNEL_GROUP%%|${STUNNEL_GROUP}|g' \
		${FILESDIR}/pkg-install.in > ${PKGINSTALL}
	@${GREP} -q -F 'etc="$${PKG_ROOTDIR%/}${ETCDIR}"' ${PKGINSTALL} && \
		${GREP} -q -F 'groupshow ${STUNNEL_GROUP} ' ${PKGINSTALL} && \
		! ${GREP} -q '%%' ${PKGINSTALL} && ${SH} -n ${PKGINSTALL} || \
		{ ${ECHO_MSG} "pkg-install: no ETCDIR made before the extraction, root:${STUNNEL_GROUP} 0750, or not a script of sh"; ${FALSE}; }

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
