# Mk/azbsd-pkg-config.mk: the pkg-config of the shared libraries of azbsd for the
# configure of a port, a script in its work (aZ, 26.11.2026: no package of its own; until
# then bin/pkg-config of the package azbsd): ${AZBSD_PKG_CONFIG} runs pkgconf with the
# .pc files of ${AZBSD_PREFIX}/lib/pkgconfig (those of the libraries of azbsd the port
# depends on, installed) and of the base system, nothing of /usr/local. A port includes this
# file and gives it to its configure:
#
#   .include "${.CURDIR:H:H}/Mk/azbsd-pkg-config.mk"
#   CONFIGURE_ENV+=	PKG_CONFIG=${AZBSD_PKG_CONFIG}
#
# (Mk/Uses/php.mk does so for the modules of PHP). The script is written before do-phpize of
# Mk/Uses/php.mk and before the pre-configure of the port (azbsd-pkg-config, 240 of the
# configure sequence). Only the ports that include it read this file: a change of it builds
# them again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

.if !defined(_AZBSD_PKG_CONFIG_MK)
_AZBSD_PKG_CONFIG_MK=	yes

AZBSD_PKG_CONFIG=	${WRKDIR}/azbsd-pkg-config
BUILD_DEPENDS+=	pkgconf:devel/pkgconf
_USES_configure+=	240:azbsd-pkg-config

azbsd-pkg-config:
	@${PRINTF} '%s\n' '#!/bin/sh' "# pkg-config of ${AZBSD_PREFIX}: its shared libraries and the base system." \
		"PKG_CONFIG_LIBDIR='${AZBSD_PREFIX}/lib/pkgconfig:/usr/libdata/pkgconfig'" \
		'export PKG_CONFIG_LIBDIR' 'unset PKG_CONFIG_PATH' 'exec ${LOCALBASE}/bin/pkgconf "$$@"' > ${AZBSD_PKG_CONFIG}
	@${CHMOD} 755 ${AZBSD_PKG_CONFIG}
.endif
