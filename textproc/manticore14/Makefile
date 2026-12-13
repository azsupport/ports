# textproc/manticore14 of azsupport/ports (aZ, 16.11.2026: Manticore Search 14 and the
# current line, 32 since 20.11.2026, one of the two installed; with Galera; Buddy after
# his check): Manticore Search 14.7.6 of 29.11.2025, the last of the line 14
# (textproc/manticore32: the current line). The build, the patches, the rc.d script with
# profiles, the sample, newsyslog and the user: textproc/manticore/Makefile.common, which
# textproc/manticore32 reads too (07.12.2026: the line 32 a slave of this port no more,
# aZ 19:43: «конечно!»; a new version of the one builds the other no more). Here what the
# line 14 has of its own: cctz cf11f75, nlohmann/json 3.10.5 and the API of columnar
# c27-s18-k9 of its sources (COLUMNAR_LOCATOR; its libraries:
# textproc/manticore14-columnar), the distinfo and pkg-descr.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

DISTVERSION=	14.7.6
PKGNAMESUFFIX=	14

MC_TUPLES=	manticoresoftware:cctz:cf11f758e2532161c9e21c3ec2461b0fafb15853:cctz/freebsd-deps/cctz \
		nlohmann:json:v3.10.5:nljson/freebsd-deps/nljson \
		manticoresoftware:columnar:c27-s18-k9:columnar/freebsd-deps/columnar
MC_COLUMNAR_ENV=	COLUMNAR_LOCATOR="SOURCE_DIR ${MC_DEPS}/columnar"
# the other line, and Sphinx: bin/indexer, indextool, spelldump, wordbreaker
CONFLICTS_INSTALL=	manticore32 sphinxsearch

.include "${.CURDIR:H}/manticore/Makefile.common"
.include <bsd.port.mk>
