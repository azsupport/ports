# mail/libmilter of azsupport/ports: the official port (Mk/azbsd-official.mk), the
# Sendmail milter library of py-pymilter (aZ, 19.11.2026), with BIND_NOW: the link of its
# shared library is ${LD} ${LDOPTS_SO} of the sharedlibrary.m4 of the official port, LDOPTS_SO
# of devtools/M4/UNIX/defines.m4 of Sendmail (confLDOPTS_SO of devtools/OS/FreeBSD: -shared),
# without the LDFLAGS of the framework (libmilter.so.7 had RELRO, the default of ld.lld, and
# no BIND_NOW: tests/ports/hardening of azsupport/azsupport, 12.12.2026). post-configure
# appends them to confLDOPTS_SO in the site.config.m4 the official do-configure writes
# (APPENDDEF, the way of devtools/Site: Build reads it after the file of the OS), without
# -pie, which is for programs; quoted twice, as the commas of -Wl,-znow would end the
# argument of the define of APPENDDEF (devtools/M4/header.m4) after one expansion.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	mail/libmilter

post-configure:
	@${PRINTF} "APPENDDEF(\`confLDOPTS_SO', \`\`%s'')\n" "${LDFLAGS:N-pie}" >> ${WCONF}/site.config.m4
	@${GREP} -q -- '-znow' ${WCONF}/site.config.m4 || \
		{ ${ECHO_MSG} "${WCONF}/site.config.m4: no -znow in confLDOPTS_SO"; ${FALSE}; }

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
