# www/youtrack of azsupport/ports (there is no official port of YouTrack, nor one in pkgsrc
# or the OpenBSD ports, in all their history): the issue tracker YouTrack Server of
# JetBrains on FreeBSD. JetBrains ships it as a Docker image alone since 2025.2
# (jetbrains/youtrack; the last ZIP is 2025.1.148120, the last JAR 2022.3.65379). Its
# application, /opt/youtrack of the image (Jetty, Hub and YouTrack, the database Xodus,
# the start script of Gradle), is Java and runs as it is on the OpenJDK of FreeBSD:
# 2026.3.21046 in a jail, started by the command youtrack of this port, on our
# java/openjdk21 and on the official openjdk25: the setup without the wizard, a token of
# the Hub API, a project, an issue, a workflow in JavaScript (its comment on the issue), a
# backup, a restart, the issue and the workflow again; no ERROR in the logs, up in 50 to
# 60 s, 2.6 to 2.8 GB of memory on 21, 3.1 to 3.3 GB on 25. 2026.3.21549 (08.12.2026): youtrack
# upgrade from 2026.3.21046 with the service, in a jail of FreeBSD 15.1: the data, an
# attachment (its sha256 the same), a workflow, no ERROR in the logs.
# The package has no file of JetBrains: the YouTrack Server License Agreement (3(e)(vi))
# lets no one hand YouTrack to others. What it has:
# - the command youtrack (files/youtrack.sh.in; /bin/sh, curl and the base tools): fetch
#   takes a version from Docker Hub on the server itself (YOUTRACK_VERSION below by default,
#   the version of the package; newest: the newest tag; the
#   layers of the amd64 image whose step copies into /opt/youtrack, their sha256 checked
#   against their digests, unpacked as they are into ${PREFIX}/youtrack/<version>), upgrade
#   switches to it (the service stopped, conf and data copied to
#   /var/db/youtrack/upgrade-backups, the link ${PREFIX}/youtrack/current,
#   JETBRAINS_YOUTRACK_UPGRADE_BACKUP_CONFIRMED from a version before 2026.3, the service
#   started and waited for; the version before stays: the databases have no way back but
#   the copy), versions lists them, restore runs the restore of the image, run starts
#   YouTrack as the entrypoint of the image does;
# - the rc script youtrack: daemon(8) as the user youtrack (UID and GID 3001: files/UIDs and
#   files/GIDs, after the 3000 of net-im/rocketchat89), its Java in youtrack_java (our
#   java/openjdk21 by default: the image runs on Java 21, Amazon Corretto; the official
#   openjdk25 takes some 0.5 GB more and gives GraalJS nothing on FreeBSD), conf, data,
#   backups in /var/db/youtrack, the logs in /var/log/youtrack.
# The name has no version: the port follows YouTrack by itself (aZ, 08.12.2026 01:02:
# «порт называем www/youtrack раз он будет у нас поддерживать обновления сам»).
# On FreeBSD: the text recognition of images is off (Tesseract of JavaCPP is built for
# Linux and Windows only), so is the native CatBoost (Linux, Windows, macOS). GraalJS runs
# the JavaScript of workflows in the interpreter of Truffle: there is no TruffleAttach for
# FreeBSD (no runtime compilation, on Java 25 neither) and no polyglot isolate, which the
# workflows do without; it needs -Dpolyglot.engine.userResourceCache on a platform it does
# not know, else YouTrack does not start (its agent of Grazie builds an engine at start):
# youtrack run gives it.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	youtrack
PORTVERSION=	${YOUTRACK_VERSION}
PORTREVISION=	${AZBSD_STAMP:U0}
PORTEPOCH=	1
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
		USERS=${USERS} \
		YOUTRACK_VERSION=${YOUTRACK_VERSION}

# The version of YouTrack that youtrack fetch and youtrack upgrade take by default, the
# one this port was last tried with, and the version of the package (aZ, 08.12.2026 19:00:
# «ну всё равно чтобы порт был свежий?»): a new one comes with the release row of youtrack
# of freebsd/upstream.conf of azsupport/php-src (the tags of Docker Hub), tried, then here.
# PORTEPOCH 1: the first packages had the date of the port as their version (261208).
YOUTRACK_VERSION=	2026.3.22418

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
