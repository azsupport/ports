# www/rubygem-rack of azsupport/ports: the official port (Mk/azbsd-official.mk), Rack
# 3.2.9, which www/rubygem-passenger needs (aZ, 20.11.2026); a port of our own with the
# official Makefile of freebsd-ports 8214a9433c19 from 02.12.2026 11:22 (3.2.9 ahead of
# the pin, its five advisories of 20.11.2026) until the pin of 02.12.2026 had it.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	www/rubygem-rack

# The package ruby34-rack (aZ, 21.11.2026: the name with the version first, as php84):
# PKGNAMEPREFIX of Ruby, which USES=gem sets to rubygem- only when it is not set; it
# conflicts with the official rubygem-rack (the same files).
PKGNAMEPREFIX=	${RUBY_PKGNAMEPREFIX}
CONFLICTS_INSTALL=	rubygem-rack

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
