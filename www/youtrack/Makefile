# www/youtrack of azsupport/ports (there is no official port of YouTrack, nor one in pkgsrc
# or the OpenBSD ports, in all their history): the issue tracker YouTrack Server of
# JetBrains on FreeBSD. JetBrains ships it as a Docker image alone since 2025.2
# (jetbrains/youtrack; the last ZIP is 2025.1.148120, the last JAR 2022.3.65379). Its
# application, /opt/youtrack of the image (Jetty, Hub and YouTrack, the database Xodus,
# the start script of Gradle), is Java and runs as it is on the OpenJDK of FreeBSD.
# The package has no file of JetBrains: the YouTrack Server License Agreement (3(e)(vi))
# lets no one hand YouTrack to others. What it has:
# - the command youtrack (files/youtrack.sh.in; /bin/sh, curl and the base tools): fetch
#   takes a version from Docker Hub on the server itself (the newest tag by default; the
#   layers of the amd64 image that copy into /opt/youtrack, their sha256 checked against
#   their digests, unpacked as they are into ${PREFIX}/youtrack/<version>), upgrade
#   switches to it (the service stopped, conf and data copied to
#   /var/db/youtrack/upgrade-backups, the link ${PREFIX}/youtrack/current,
#   JETBRAINS_YOUTRACK_UPGRADE_BACKUP_CONFIRMED from a version before 2026.3, the service
#   started and waited for; the version before stays: the databases have no way back but
#   the copy), versions lists them, restore runs the restore of the image, run starts
#   YouTrack as the entrypoint of the image does;
# - the rc script youtrack: daemon(8) as the user youtrack (UID and GID 3001: files/UIDs and
#   files/GIDs, after the 3000 of net-im/rocketchat89), its Java in youtrack_java (default
#   our java/openjdk21: the image runs on Java 21, Amazon Corretto), conf, data, backups in
#   /var/db/youtrack, the logs in /var/log/youtrack.
# The name has no version: the port follows YouTrack by itself (aZ, 08.12.2026 01:02:
# «порт называем www/youtrack раз он будет у нас поддерживать обновления сам»).
# On FreeBSD: the text recognition of images is off (Tesseract of JavaCPP is built for
# Linux and Windows only), so is the native CatBoost (Linux, Windows, macOS); GraalJS
# runs the JavaScript of workflows in the interpreter of Truffle (no TruffleAttach and no
# polyglot isolate for FreeBSD) with -Dpolyglot.engine.userResourceCache, which it wants on
# a platform it does not know.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	youtrack
PORTVERSION=	261208
PORTREVISION=	${AZSUPPORT_STAMP:U0}
CATEGORIES=	www devel java
DISTFILES=	# none

MAINTAINER=	github@azsupport.com
COMMENT=	Fetch, upgrade and run YouTrack Server of JetBrains (of azsupport/ports)
WWW=		https://www.jetbrains.com/youtrack/ \
		https://github.com/azsupport/ports

LICENSE=	BSD2CLAUSE

ONLY_FOR_ARCHS=	amd64
ONLY_FOR_ARCHS_REASON=	the x86-64 levels of azsupport/ports only; it fetches the amd64 image of YouTrack

RUN_DEPENDS=	${LOCALBASE}/openjdk21/bin/java:java/openjdk21 \
		curl:ftp/curl

USE_RC_SUBR=	youtrack

NO_ARCH=	yes
NO_BUILD=	yes
NO_WRKSUBDIR=	yes
SUB_FILES=	pkg-message youtrack.sh
SUB_LIST=	GROUPS=${GROUPS} \
		JAVA_HOME=${LOCALBASE}/openjdk21 \
		USERS=${USERS}

USERS=		youtrack
GROUPS=		youtrack
UID_FILES=	${PORTSDIR}/UIDs ${FILESDIR}/UIDs
GID_FILES=	${PORTSDIR}/GIDs ${FILESDIR}/GIDs

PLIST_SUB=	GROUPS=${GROUPS} \
		USERS=${USERS}

do-install:
	${INSTALL_SCRIPT} ${WRKDIR}/youtrack.sh ${STAGEDIR}${PREFIX}/sbin/youtrack
	${MKDIR} ${STAGEDIR}${PREFIX}/youtrack ${STAGEDIR}/var/db/youtrack ${STAGEDIR}/var/log/youtrack

.include <bsd.port.mk>
