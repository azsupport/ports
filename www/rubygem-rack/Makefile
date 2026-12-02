# www/rubygem-rack of azsupport/ports in the place of the official one (its Makefile at
# freebsd-ports 8214a9433c19, pkg-descr and distinfo): Rack, which www/rubygem-passenger
# needs (aZ, 20.11.2026). 3.2.9 ahead of the pin of tools/build.sh, which has 3.2.8: a
# release of the major version we have that fixes vulnerabilities (the rule of aZ of
# 04.11.2026), its five advisories of 20.11.2026: the boundary of a multipart body taken
# by a match of a substring, not by the parameter (GHSA-r243-pfwh-7rpx: what a proxy or
# WAF reads and what Rack reads differ), the load path searched for every unknown
# charset of a part (GHSA-58mf-c3jj-277p: CPU), Rack::Directory listing what is outside
# its root after .. past a symbolic link (GHSA-mhj6-xc86-54m8), a folded Content-ID that
# kept its CRLF in the name of a parameter (GHSA-frgv-948x-h96g), the memory of
# Rack::QueryParser for the spaces after & and nested names (GHSA-f7cc-57h7-qrcg).
# Back to the official port (Mk/azsupport-official.mk) when the pin has 8214a9433c19.

PORTNAME=	rack
PORTVERSION=	3.2.9
PORTREVISION=	${AZSUPPORT_STAMP:U0}
PORTEPOCH=	3
CATEGORIES=	www rubygems
MASTER_SITES=	RG

MAINTAINER=	github@azsupport.com
COMMENT=	Rack, a modular Ruby web server interface (of azsupport/ports)
WWW=		https://github.com/rack/rack

LICENSE=	MIT
LICENSE_FILE=	${WRKSRC}/MIT-LICENSE

USES=		cpe gem

NO_ARCH=	yes

CPE_VENDOR=	rack_project

# The package ruby34-rack (aZ, 21.11.2026: the name with the version first, as php84):
# PKGNAMEPREFIX of Ruby, which USES=gem sets to rubygem- only when it is not set; it
# conflicts with the official rubygem-rack (the same files).
PKGNAMEPREFIX=	${RUBY_PKGNAMEPREFIX}
CONFLICTS_INSTALL=	rubygem-rack

.include <bsd.port.mk>
