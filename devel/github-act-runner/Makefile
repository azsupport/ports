# devel/github-act-runner of azsupport/ports: the official port as it is
# (Mk/azbsd-official.mk), github-act-runner, the self-hosted runner of GitHub Actions
# in Go (aZ, 20.11.2026: the builds in a jail of FreeBSD; actions/runner of GitHub
# has no FreeBSD build), with cgo (the official port: CGO_ENABLED=0, a static binary).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	devel/github-act-runner
# cgo on, for the protections of the ports (aZ, 12.12.2026 09:34: «не забудь про наши флаги
# оптимизации и секурити»): with WITH_PIE of tools/make.conf.in USES=go builds with
# -buildmode=pie, which Go 1.27 links on freebsd/amd64 with the external linker alone
# (InternalLinkPIESupported of src/internal/platform/supported.go has no freebsd/amd64), so
# with cgo (run 45682330516: "-buildmode=pie requires external (cgo) linking, but cgo is not
# enabled"; it was PIE_UNSAFE until 12.12.2026: EXEC, no RELRO, no BIND_NOW). A PIE now,
# with RELRO and BIND_NOW (Mk/Uses/azgo.mk, AZBSD_USES) and GOAMD64 of the level; it
# links the libc and libthr of the base system, which every jail has. A variable of the
# command line: the CGO_ENABLED= 0 of the official Makefile does not replace it.
.MAKEFLAGS:	CGO_ENABLED=1
AZBSD_USES=	azgo
# A job cancelled on GitHub stops on the runner (aZ, 24.11.2026 21:28: «надо бы
# пофиксить чтобы через гитхаб работало»; run 45475520418 of build-jail.yml, cancelled
# and force-cancelled, went on with its steps until make was killed on the server):
# - actionsrunner/runner.go: while a job runs, the messages are fetched until it ends,
#   not one only, so its JobCancellation comes in (upstream 7aa5ae4 of 07.03.2026,
#   "Fix job cancellation broker listener", issue 236, after v0.13.0); the message of
#   that loop deleted with a context of its own (upstream issue 243: the context of the
#   listening is cancelled by then); a session the broker answers "RunnerSessionInvalid"
#   for (it did after the forced cancellation, and the runner retried it every 10 s and
#   took no job for minutes) made again at once, in the loop of a job and in that of the
#   listening;
# - protocol/session.go: GetNextMessage gives that error back instead of retrying;
# - act-cli (vendor/, pkg/container/host_environment.go): a cancelled step ends whole:
#   its process group gets SIGTERM, then SIGKILL 30 seconds later (exec.CommandContext
#   alone killed the first process only, its children went on).
EXTRA_PATCHES=	${.CURDIR}/files/patch-actionsrunner_runner.go \
		${.CURDIR}/files/patch-protocol_session.go \
		${.CURDIR}/files/patch-vendor_github.com_actions-oss_act-cli_pkg_container_host__environment.go
# the message of the official port, with the line of aZsupport.com: pkg-message here
# (identical but for that line)
PKGMESSAGE=	${.CURDIR}/pkg-message

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
