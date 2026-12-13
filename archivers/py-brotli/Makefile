# archivers/py-brotli of azsupport/ports: the official port (Mk/azbsd-official.mk), the
# Brotli 1.2.1 of Python, the package py312-brotli of our lang/python312, which www/yt-dlp
# runs with (aZ, 26.11.2026 13:09: «Делаем его самодостаточным — лишние зависимости
# убираем, нужные собираем у нас.»). Its extension on the libraries of archivers/brotli of this
# tree (USE_SYSTEM_BROTLI: setup.py takes them by pkg-config), since 12.12.2026 in the place of
# those of azbsd (aZ 20:04: brotli and zstd ports of their own). The official Makefile asks
# archivers/brotli for brotli>=1.2.1,1<1.2.1_99,1, which the revision of our packages (the stamp
# of the build) is past: that BUILD_DEPENDS goes, the LIB_DEPENDS on libbrotlicommon stays.
# post-stage checks what the extension links.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	archivers/py-brotli

# _brotli links libbrotlienc and libbrotlidec (readelf -d)
post-stage:
	@f="$$(${FIND} ${STAGEDIR}${PYTHON_SITELIBDIR} -name '_brotli*.so')"; \
	[ -n "$$f" ] || { ${ECHO_MSG} "===>  no _brotli*.so in the stage"; exit 1; }; \
	d="$$(/usr/bin/readelf -d $$f)" || exit 1; \
	for l in libbrotlienc libbrotlidec; do \
		printf '%s\n' "$$d" | ${GREP} -q "NEEDED.*\[$$l\.so" || { ${ECHO_MSG} "===>  $${f##*/} does not link $$l"; exit 1; }; \
	done

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"

BUILD_DEPENDS:=	${BUILD_DEPENDS:N*\:archivers/brotli}
