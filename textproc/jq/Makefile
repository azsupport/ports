# textproc/jq of azsupport/ports: the official port (Mk/azbsd-official.mk), jq 1.8.2, the command-line JSON
# processor, with its regular expressions on the oniguruma of this tree (devel/oniguruma, the option ONIGURUMA of
# the official default) and the decNumber of jq built in, without DOCS (the make.conf of the builds) (aZ, 19.12.2026
# 20:20: «заведи порт [jq], полезная утилита же»; the runners of this tree on its packages alone (aZ, 19.12.2026
# 20:11): publish-request.yml calls jq, and gh api --jq of about.yml, build-jail.yml, caches.yml, checks-jail.yml
# and delete-branches.yml runs filters of its language).
# jq 1.8.2 fixes the 16 CVEs of 2026 of jq that Alpine lists for its package of 1.8.2, which has no patch of its own
# (CVE-2026-32316 to CVE-2026-54679); the news of its releases: the release row of jqlang/jq in
# freebsd/upstream.conf of azsupport/php-src.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
AZBSD_OFFICIAL=	textproc/jq

# its ELF files stripped (no debug in our packages, aZ 17.11.2026; tools/debug-check.sh): the make install of the port
# installs them itself, not INSTALL_PROGRAM of the framework: what it leaves not stripped strip-elf.sh strips;
# defined before the official Makefile, which has no post-stage
post-stage:
	@${SETENV} STRIP_CMD="${STRIP_CMD}" ${SH} ${.CURDIR:H:H}/tools/strip-elf.sh ${STAGEDIR}${PREFIX}/bin ${STAGEDIR}${PREFIX}/lib

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
