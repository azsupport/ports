# devel/py-cffi of azsupport/ports: the official port (Mk/azbsd-official.mk), CFFI
# 2.1.1, the package py312-cffi of our lang/python312, which ftp/py-curl-cffi builds and
# runs with (aZ, 26.11.2026 13:09: «Делаем его самодостаточным — лишние зависимости
# убираем, нужные собираем у нас.»), on pycparser of devel/py-pycparser. Its
# _cffi_backend on the libffi of azbsd, as our Python, not the package of
# devel/libffi: Mk/azbsd-libs.mk (ffi.h alone, libffi.pc for its setup.py, the run
# path /usr/local/azbsd/lib). The official Makefile assigns BUILD_DEPENDS,
# LIB_DEPENDS and RUN_DEPENDS, so after it: libffi of azbsd to build and to run, no
# devel/libffi. post-stage checks what the extension links.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	devel/py-cffi

AZBSD_LIBS=	libffi:libffi.so
.include "${.CURDIR:H:H}/Mk/azbsd-libs.mk"

# _cffi_backend links libffi of azbsd with its run path (readelf -d)
post-stage:
	@f="$$(${FIND} ${STAGEDIR}${PYTHON_SITELIBDIR} -name '_cffi_backend*.so')"; \
	[ -n "$$f" ] || { ${ECHO_MSG} "===>  no _cffi_backend*.so in the stage"; exit 1; }; \
	d="$$(/usr/bin/readelf -d $$f)" || exit 1; \
	printf '%s\n' "$$d" | ${GREP} -q 'NEEDED.*\[libffi\.so' || { ${ECHO_MSG} "===>  $${f##*/} does not link libffi"; exit 1; }; \
	printf '%s\n' "$$d" | ${GREP} -Eq '(RPATH|RUNPATH).*${AZBSD_PREFIX}/lib' || \
		{ ${ECHO_MSG} "===>  $${f##*/} has no run path ${AZBSD_PREFIX}/lib"; exit 1; }

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"

BUILD_DEPENDS+=	${AZBSD_PREFIX}/lib/libffi.so:azbsd/libffi
RUN_DEPENDS+=	${AZBSD_PREFIX}/lib/libffi.so:azbsd/libffi
LIB_DEPENDS:=	${LIB_DEPENDS:Nlibffi.so\:devel/libffi}
