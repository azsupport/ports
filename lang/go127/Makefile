# lang/go127 of azsupport/ports in the place of the official one (its Makefile and
# lang/go/bsd.go.mk, one file here, distinfo, files/ and the pkg-descr-subports of lang/go at
# freebsd-ports d8a336e698c9, 08.12.2026): the Go toolchain that builds the Go programs of
# this tree (devel/gh, devel/github-act-runner, net/rclone, databases/mongodb-tools; GO_DEFAULT
# 1.27 of the pin), built by us with the level of the CPU (aZ, 12.12.2026 09:34: «добавляй
# go127 в наши порты и что им надо собирать - собирай им, не забудь про наши флаги оптимизации
# и секурити»). 1.27.5 ahead of the pin of tools/build.sh, which has 1.27.4: the security
# release of the line, that of the official port (d8a336e698c9: the version and distinfo
# only), CVE-2026-97047 (the trailers of the HTTP/2 server deduplicated in O(N^2)),
# CVE-2026-97048 (mime.ParseMediaType: the transient memory of RFC 2231 continuations; net/http
# and mime/multipart no longer use it), CVE-2026-97049 (mime/multipart: a small name pinned a
# large Content-Disposition), CVE-2026-97050 (encoding/json with its legacy error semantics:
# an error allocated again for each error of a small input), CVE-2026-97053 (net/http: no
# HTTP/2 to a proxy, whose connection could take the place of that of its target in the pool),
# and the security fix of golang.org/x/net in the standard library (024d240).
# Ours:
# - GOAMD64 of the level by default, the option V2 at x86-64-v2 and V3 at x86-64-v3
#   (CPUTYPE of the make.conf of the builds; the official default is V1): make.bash builds
#   the toolchain with it (src/cmd/dist/build.go reads GOAMD64), and it is the default of
#   what the toolchain builds (const DefaultGOAMD64 of src/internal/buildcfg, written by
#   src/cmd/dist/buildruntime.go; go env GOAMD64): a Go program built by it on a server takes
#   the level too. The programs of the ports take it by Mk/Uses/azgo.mk of this tree.
# - files/patch-go.env: GOTOOLCHAIN=local, as Gentoo, Alpine and OpenBSD have it (the review
#   of their patches: docs/distro-patches-go-261212.md of azsupport/azsupport): the go command
#   fetches and runs no other toolchain when a go.mod asks for a newer Go.
# - make.bash with CC=cc, the default C compiler of cgo of the toolchain (do-build).
# - No testdata directories in the package (do-install), as Gentoo and Alpine install Go:
#   with them 18 ELF programs not stripped, which tools/debug-check.sh fails.
# - The programs of the toolchain stay static and not PIE: cmd/dist builds them with
#   CGO_ENABLED=0 (toolenv of src/cmd/dist/build.go), and Go 1.27 has no internal linking of
#   PIE on freebsd/amd64 (InternalLinkPIESupported of src/internal/platform/supported.go).
# Back to the official port (Mk/azbsd-official.mk, with V2 and V3 by the level) when the
# pin has d8a336e698c9.
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

DISTVERSION=	1.27.5
BOOTSTRAP_VER=	1.25.14
PORTNAME=	go
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	lang
MASTER_SITES=	https://go.dev/dl/
PKGNAMESUFFIX=	${DISTVERSION:C/^([0-9]+)\.([0-9]+).*/\1\2/}
DISTFILES=	go${DISTVERSION}.src.tar.gz \
		go${BOOTSTRAP_VER}.${OPSYS:tl}-${GOARCH_${ARCH}}.tar.gz
EXTRACT_ONLY=	${DISTFILES:[1]}

MAINTAINER=	github@azsupport.com
COMMENT=	Go programming language (of azsupport/ports)
WWW=		https://golang.org

LICENSE=	BSD3CLAUSE
LICENSE_FILE=	${WRKSRC}/LICENSE

.ifdef QEMU_EMULATING
IGNORE=		fails to build with qemu-user-static
.endif

ONLY_FOR_ARCHS=	aarch64 amd64 armv6 armv7 i386 riscv64

BUILD_DEPENDS=	bash:shells/bash
RUN_DEPENDS=	${RUN_DEPENDS_${ARCH}}
# ld.bfd from devel/binutils is needed for working cgo on aarch64
RUN_DEPENDS_aarch64=	binutils>0:devel/binutils

TEST_DEPENDS=	${TEST_DEPENDS_${ARCH}}
# ld.bfd from devel/binutils is needed for working cgo on aarch64
TEST_DEPENDS_aarch64=	binutils>0:devel/binutils

USES=		cpe shebangfix

WRKSRC=		${WRKDIR}/go
BOOTSTRAP_WRKSRC=	${WRKDIR}/go-${OPSYS:tl}-${GOARCH_${ARCH}}${GOARM_${ARCH}}-bootstrap
DESCR=		${.CURDIR}/pkg-descr

CPE_VENDOR=	golang
NO_SHLIB_REQUIRES_GLOB=	*

SHEBANG_FILES=	lib/wasm/go_js_wasm_exec lib/wasm/go_wasip1_wasm_exec
SHEBANG_GLOB=	*.bash *.pl *.sh

REINPLACE_ARGS=	-i''
# Example: 1.24.2 matches go124, 1.25.2 matches go125, etc.
PORTSCOUT=	limit:^${DISTVERSION:R:S/./\./g}\.

BASH=		${LOCALBASE}/bin/bash

OPTIONS_DEFINE_i386=	SOFTFLOAT
# ours: the level of the builds (CPUTYPE x86-64-v2 or x86-64-v3), else V1 as the official
_GO_LEVEL=	${CPUTYPE:U:Mx86-64-v[234]:S/x86-64-v/V/}
.if !empty(_GO_LEVEL)
OPTIONS_DEFAULT_amd64=	${_GO_LEVEL}
.else
OPTIONS_DEFAULT_amd64=	V1
.endif
OPTIONS_SINGLE=	${OPTIONS_SINGLE_${ARCH}}
OPTIONS_SINGLE_amd64=	GOAMD64
OPTIONS_SINGLE_GOAMD64=	V1 V2 V3 V4

SOFTFLOAT_DESC=	Use soft float on non-SSE2 processors (Pentium 4 and older)
SOFTFLOAT_VARS=	GO386=softfloat
V1_DESC=	Use baseline x86-64 instruction set
V1_VARS=	GOAMD64=v1
V2_DESC=	V1 instructions plus CMPXCHG16B, LAHF, SAHF, POPCNT, SSE*
V2_VARS=	GOAMD64=v2
V3_DESC=	V2 instructions plus AVX*, BMI*, F16C, FMA, LZCNT, MOVBE, OSXSAVE
V3_VARS=	GOAMD64=v3
V4_DESC=	V3 instructions plus AVX512*
V4_VARS=	GOAMD64=v4

GO_SUFFIX=	${PKGNAMESUFFIX}

GOARCH_aarch64=	arm64
GOARCH_amd64=	amd64
GOARCH_armv6=	arm
GOARCH_armv7=	arm
GOARCH_i386=	386
GOARCH_riscv64=	riscv64
GOARM_armv6=	6
GOARM_armv7=	7

.include <bsd.port.pre.mk>

pre-extract:
	${MKDIR} ${BOOTSTRAP_WRKSRC}
	cd ${BOOTSTRAP_WRKSRC} && ${EXTRACT_CMD} ${EXTRACT_BEFORE_ARGS} \
		${DISTDIR}/${DIST_SUBDIR}/${DISTFILES:[2]} \
		--strip-components 1 ${EXTRACT_AFTER_ARGS}

post-extract:
	@[ -z "${GH_TAGNAME}" ] || \
		${ECHO_CMD} "devel ${DISTVERSION}-${GH_TAGNAME} ${OPSYS:tl}/${GOARCH_${ARCH}}" > ${WRKSRC}/VERSION

post-patch:
	@${REINPLACE_CMD} -e 's|type -ap |type |' ${WRKSRC}/src/make.bash
	@${REINPLACE_CMD} -e 's|^if ulimit -T|false \&\& &|' ${WRKSRC}/src/run.bash

.if ${ARCH} != riscv64
pre-build:
	# Check that the running kernel has COMPAT_FREEBSD11 required by lang/go{,-devel} post-ino64
	@${SETENV} CC="${CC}" OPSYS="${OPSYS}" OSVERSION="${OSVERSION}" WRKDIR="${WRKDIR}" \
		${SH} ${SCRIPTSDIR}/rust-compat11-canary.sh
.endif

# CC=cc, the clang of the base system, not ${CC}: make.bash writes it into the toolchain as
# the default C compiler of cgo (defaultCC of cmd/go/internal/cfg, from the CC of
# src/cmd/dist/build.go), which a server without the clang of the builds (devel/llvm23 of
# Mk/bsd.overlay.mk) would not have; the ports build their cgo with the ${CC} of MAKE_ENV
do-build:
	cd ${WRKSRC}/src ; ${SETENV} \
		XDG_CACHE_HOME=${WRKDIR} \
		GOROOT_BOOTSTRAP=${WRKDIR}/go-${OPSYS:tl}-${GOARCH_${ARCH}}${GOARM_${ARCH}}-bootstrap \
		GOROOT=${WRKSRC} \
		GOROOT_FINAL=${PREFIX}/go${GO_SUFFIX} \
		GOBIN= \
		GOOS=${OPSYS:tl} \
		GOARCH=${GOARCH_${ARCH}} \
		GO386=${GO386} \
		GOARM=${GOARM_${ARCH}} \
		GOAMD64=${GOAMD64} \
		CC=cc \
		${BASH} make.bash -v

do-install:
	@cd ${WRKSRC} ; \
		${RM} -r .gitattributes .gitignore .github favicon.ico robots.txt \
		pkg/obj pkg/bootstrap pkg/${OPSYS:tl}_${GOARCH_${ARCH}}/cmd
	@${MKDIR} ${STAGEDIR}${PREFIX}/go${GO_SUFFIX}
	@${CP} -a ${WRKSRC}/* ${STAGEDIR}${PREFIX}/go${GO_SUFFIX}
	@${STRIP_CMD} ${STAGEDIR}${PREFIX}/go${GO_SUFFIX}/bin/*
	@${STRIP_CMD} ${STAGEDIR}${PREFIX}/go${GO_SUFFIX}/pkg/tool/${OPSYS:tl}_${GOARCH_${ARCH}}/*
# ours: no testdata directories in the package, as Gentoo (dev-lang/go) and Alpine (community/go)
# install it (Homebrew: those of debug/elf, debug/dwarf and runtime/pprof): the data of the tests
# of Go, not needed by a build; among them 18 ELF programs that are not stripped (debug/elf,
# debug/dwarf, runtime/pprof), which tools/debug-check.sh fails
	@cd ${STAGEDIR}${PREFIX}/go${GO_SUFFIX} && ${FIND} . -type d -name testdata -prune -exec ${RM} -r {} +
.for f in go gofmt
	${LN} -sf ../go${GO_SUFFIX}/bin/${f} ${STAGEDIR}${PREFIX}/bin/${f}${GO_SUFFIX}
	@${ECHO_CMD} bin/${f}${GO_SUFFIX} >> ${TMPPLIST}
.endfor
	@cd ${STAGEDIR}${PREFIX} && ${FIND} go${GO_SUFFIX} -type f >> ${TMPPLIST}

do-test:
	cd ${WRKSRC}/src && ${SETENV} \
		${TEST_ENV} \
		GOROOT=${WRKSRC} \
		PATH=${WRKSRC}/bin:${PATH} \
		GOOS=${OPSYS:tl} \
		GOARCH=${GOARCH_${ARCH}} \
		GO386=${GO386} \
		GOARM=${GOARM_${ARCH}} \
		GOAMD64=${GOAMD64} \
		CC=${CC} \
		${SH} run.bash -no-rebuild

.if !defined(_GO_MAKESUM_GUARD)
makesum:
	${MAKE} -D_GO_MAKESUM_GUARD makesum ARCH=${ONLY_FOR_ARCHS:O:[1]} DISTINFO_FILE=${DISTINFO_FILE}.tmp
.for arch in ${ONLY_FOR_ARCHS:O:[2..-1]}
	${MAKE} -D_GO_MAKESUM_GUARD makesum ARCH=${arch} DISTINFO_FILE=${DISTINFO_FILE}.${arch}
	${SED} 1d ${DISTINFO_FILE}.${arch} >> ${DISTINFO_FILE}.tmp
	${RM} ${DISTINFO_FILE}.${arch}
.endfor
	${AWK} '!seen[$$0]++' ${DISTINFO_FILE}.tmp > ${DISTINFO_FILE}
	${RM} ${DISTINFO_FILE}.tmp
.endif

.include <bsd.port.post.mk>
