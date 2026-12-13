# www/nginx-passenger: the Phusion Passenger module of www/nginx of
# azsupport/ports, a package of its own (aZ, 20.11.2026: «nginx-devel-passenger нужен
# обязательно»): Ruby and Rack applications under nginx, with the agent of
# www/rubygem-passenger; the design is in the head of www/nginx/Makefile.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
NGINX_AZ_MODULE=	passenger
COMMENT=	Phusion Passenger module for nginx (of azsupport/ports)
# no PIE of the framework (WITH_PIE of tools/make.conf.in): the rake of Passenger builds
# libev with CFLAGS of its own, without -fPIE, and the -pie of LDFLAGS failed its
# configure ("relocation R_X86_64_64 cannot be used against local symbol", run
# 45702768445); the module is a shared object, position independent anyway
PIE_UNSAFE=	the rake of Passenger builds libev without -fPIE
# The archive of the module (the distinfo here, www/nginx/Makefile): Phusion
# Passenger 6.2.2, the release of the version of www/rubygem-passenger, so that
# the module and the agent it starts are of one version (the official
# www/nginx-module-passenger, its sources for the official nginx, is 6.2.0)
NGINX_AZ_PASSENGER=	6.2.2
MASTERDIR=	${.CURDIR}/../nginx
.include "${MASTERDIR}/Makefile"
