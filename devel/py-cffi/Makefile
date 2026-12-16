# devel/py-cffi of azsupport/ports: the official port (Mk/azbsd-official.mk), CFFI
# 2.1.1, the package py312-cffi of our lang/python312, which ftp/py-curl-cffi builds and
# runs with (aZ, 26.11.2026 13:09: «Делаем его самодостаточным — лишние зависимости
# убираем, нужные собираем у нас.»), on pycparser of devel/py-pycparser. Its
# _cffi_backend on the libffi of azbsd, as our Python: devel/libffi of this tree under the
# official name of its package, the LIB_DEPENDS of the official Makefile as it is (aZ,
# 14.12.2026; until then the libffi of the shared tree /usr/local/azbsd with its run path,
# Mk/azbsd-libs.mk, instead of devel/libffi). post-stage checks what the extension links.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	devel/py-cffi

# _cffi_backend links libffi (readelf -d), and no run path of the shared tree of azbsd of
# before 14.12.2026 (/usr/local/azbsd/lib)
post-stage:
	@f="$$(${FIND} ${STAGEDIR}${PYTHON_SITELIBDIR} -name '_cffi_backend*.so')"; \
	[ -n "$$f" ] || { ${ECHO_MSG} "===>  no _cffi_backend*.so in the stage"; exit 1; }; \
	d="$$(/usr/bin/readelf -d $$f)" || exit 1; \
	printf '%s\n' "$$d" | ${GREP} -q 'NEEDED.*\[libffi\.so' || { ${ECHO_MSG} "===>  $${f##*/} does not link libffi"; exit 1; }; \
	! printf '%s\n' "$$d" | ${GREP} -Eq '(RPATH|RUNPATH).*/azbsd' || \
		{ ${ECHO_MSG} "===>  $${f##*/} has a run path of /usr/local/azbsd"; exit 1; }

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
