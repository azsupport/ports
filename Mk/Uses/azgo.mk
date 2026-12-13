# The Go programs of azsupport/ports with the flags of the ports (aZ, 12.12.2026 09:34: «не
# забудь про наши флаги оптимизации и секурити»): a USES of the overlay azsupport/ports (the
# official tree has no such file), with USES=go, for devel/gh, devel/github-act-runner and
# net/rclone (ports of Mk/azbsd-official.mk: AZBSD_USES=azgo) and
# databases/mongodb-tools. Mk/Uses/go.mk of the pinned tree builds them with -trimpath,
# -buildmode=pie (WITH_PIE of the make.conf of the builds), the go of lang/go127 of this tree
# and CGO_CFLAGS and CGO_LDFLAGS of its own, -I and -L of LOCALBASE: the CFLAGS and LDFLAGS of
# the ports (the level, the stack protections, FORTIFY, RELRO, BIND_NOW) do not reach Go.
# Here:
# - GOAMD64 of the level, v2 at x86-64-v2 and v3 at x86-64-v3 (CPUTYPE; the default of the
#   go127 of this tree too): Mk/Uses/go.mk gives GOAMD64 to go build.
# - CGO_CFLAGS: the CFLAGS of the port, for the C of cgo (runtime/cgo, net and os/user of the
#   standard library, the C of the program: the OpenSSL of the base system in mongodb-tools).
# - CGO_LDFLAGS: -Wl,-zrelro and -Wl,-znow, as Mk/Features/relro.mk and bind_now.mk give the
#   LDFLAGS of the other ports (WITH_RELRO, WITH_BIND_NOW, without RELRO_UNSAFE and
#   BIND_NOW_UNSAFE). go build records the CGO_LDFLAGS of the environment in the packages
#   of cgo (//go:cgo_ldflag, src/cmd/go/internal/work/exec.go) and cmd/link gives them to the
#   external linker (src/cmd/link/internal/ld/lib.go): a PIE of Go on freebsd/amd64 is
#   always linked so (Go 1.27 has no internal linking of PIE there:
#   InternalLinkPIESupported of src/internal/platform/supported.go), whatever -ldflags the
#   port gives (gh and rclone give their own). A program linked by Go alone (CGO_ENABLED=0,
#   -buildmode=exe) takes none of this: it is static, with no PIE, RELRO or BIND_NOW.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

.if !defined(_INCLUDE_USES_AZGO_MK)
_INCLUDE_USES_AZGO_MK=	yes

.  if !empty(azgo_ARGS)
IGNORE=	USES=azgo takes no arguments
.  endif

GOAMD64=	${CPUTYPE:U:Mx86-64-v[234]:S/x86-64-//}
CGO_CFLAGS+=	${CFLAGS}
.  if defined(WITH_RELRO) && !defined(RELRO_UNSAFE)
CGO_LDFLAGS+=	-Wl,-zrelro
.  endif
.  if defined(WITH_BIND_NOW) && !defined(BIND_NOW_UNSAFE)
CGO_LDFLAGS+=	-Wl,-znow
.  endif

.endif
