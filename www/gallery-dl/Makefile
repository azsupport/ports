# www/gallery-dl: the gallery-dl of azsupport/ports in the place of the official one:
# the official port at the latest release of gallery-dl, ahead of the official tree
# (aZ, 04.12.2026: the version of upstream, as www/yt-dlp), since the extractors of the
# sites change with every release. The rest is the official port as it is: its
# dependencies, the build by PEP 517 with the plist of what it installs (autoplist),
# its post-patch (the configuration file of the system ${PREFIX}/etc/gallery-dl.conf
# in the place of /etc/gallery-dl.conf, outside the prefix of a package; in the manual
# pages too, which our packages leave out: Mk/bsd.overlay.mk) and pkg-descr. Its
# dependencies to run are ports of this tree: www/py-requests and databases/py-sqlite3
# on our lang/python312; to build it, devel/py-wheel of this tree and the official
# py-setuptools (and py-build and py-installer of USE_PYTHON=pep517). The source is the
# sdist of PyPI alone: the releases of github.com/mikf/gallery-dl, which mirror those of
# its home codeberg.org/mikf/gallery-dl, have had no sdist since 1.32.0, whose URL the
# official port names still.
# A new release: DISTVERSION and distinfo by tools/gallerydl-update.sh, which the
# workflow gallery-dl-update.yml runs every 6 hours (the latest release of GitHub; the
# SHA-256 of the sdist that of the JSON of PyPI for the version), with a commit to main
# and a build of this port.
#
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	gallery-dl
DISTVERSION=	1.32.22
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	www
MASTER_SITES=	PYPI
DISTNAME=	${PORTNAME:S/-/_/}-${DISTVERSION}

MAINTAINER=	github@azsupport.com
COMMENT=	Command-line program to download image galleries and collections (of azsupport/ports)
WWW=		https://github.com/mikf/gallery-dl \
		https://github.com/azsupport/ports

LICENSE=	GPLv2
LICENSE_FILE=	${WRKSRC}/LICENSE

BUILD_DEPENDS=	${PYTHON_PKGNAMEPREFIX}setuptools>=0:devel/py-setuptools@${PY_FLAVOR} \
		${PYTHON_PKGNAMEPREFIX}wheel>=0:devel/py-wheel@${PY_FLAVOR}
RUN_DEPENDS=	${PYTHON_PKGNAMEPREFIX}sqlite3>0:databases/py-sqlite3@${PY_FLAVOR} \
		${PYTHON_PKGNAMEPREFIX}requests>=2.11.0:www/py-requests@${PY_FLAVOR}

USES=		python
USE_PYTHON=	autoplist noflavors pep517 unittest
NO_ARCH=	yes
TEST_ARGS=	discover -s test

post-patch:
	@${REINPLACE_CMD} 's,/etc,${PREFIX}&,' \
		${WRKSRC}/gallery_dl/config.py \
		${WRKSRC}/data/man/gallery-dl.*

.include <bsd.port.mk>
