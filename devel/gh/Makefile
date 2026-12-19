# devel/gh of azsupport/ports: the official port (Mk/azbsd-official.mk), the command line
# tool of GitHub (aZ, 20.11.2026: the steps of the builds on the runner in a jail of
# FreeBSD, devel/github-act-runner, call gh api), on the git of our devel/git, with its
# telemetry off unless the user turns it on (aZ, 21.11.2026: «ну конечно!»): gh sends
# GitHub a device id and the commands it runs by default since 2.9x.
# - files/extra-patch-telemetry-opt-in: the patch of Fedora (its package gh, commit
#   d679c3d, 24.04.2026): only a true value of GH_TELEMETRY (1, true, yes, enabled, on)
#   or of the config option telemetry turns it on, log prints it instead of sending;
# - files/extra-patch-telemetry-config-default: the default of the option "disabled"
#   (ours): the patch of Fedora takes the default "enabled" of the option for an
#   opt-in, so without this one gh would still send it where nobody chose it.
# Turning it on: gh config set telemetry enabled, or GH_TELEMETRY=1.
# Built by the go of lang/go127 of this tree with the flags of the ports (Mk/Uses/azgo.mk,
# AZBSD_USES: GOAMD64 of the level, the CFLAGS of the ports for its cgo, RELRO and
# BIND_NOW of its link; aZ, 12.12.2026 09:34).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	devel/gh
AZBSD_USES=	azgo
EXTRA_PATCHES=	${.CURDIR}/files/extra-patch-telemetry-opt-in:-p1 \
		${.CURDIR}/files/extra-patch-telemetry-config-default:-p1

# 2.108.0 before the pin: ahead of the official port (2.103.3 on main 1c7dbca145, 2026-12-19), for
# the fix of 2.106.0 that gh skill update takes the skills from the repository they were installed
# from alone (e46032f75, merged from a private fork); the distinfo of ours (the module of
# proxy.golang.org) and a pkg-plist of ours: that of the official port and the seven pages of the
# new gh event (gh-event, -listen, -subscription and its create, delete, list, view), the 243 pages
# gen-docs makes (jail.yml 50487167701); a pin with 2.108.0 or newer brings them by itself, then
# these lines go
.MAKEFLAGS:	DISTVERSION=2.108.0
DISTINFO_FILE=	${.CURDIR}/distinfo
PLIST=		${.CURDIR}/pkg-plist
.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
