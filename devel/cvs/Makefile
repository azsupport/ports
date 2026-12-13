# devel/cvs of azsupport/ports: the official port (Mk/azbsd-official.mk), the CVS client
# of the workflows on our runners (openbsd-fetch of azsupport/php-src reads the -stable
# branches of the OpenBSD ports through anoncvs; aZ, 24.11.2026: a port of ours, built
# minimal). Without KERBEROS: the official package needs libgssapi_krb5.so.122,
# libkrb5.so.122, libkrb5support.so.122 and libcom_err.so.122 of the base system, which
# the worlds of our builds and of our servers have not (WITHOUT_KERBEROS), so that it
# did not start there ("Shared object "libgssapi_krb5.so.122" not found, required by
# "cvs""); anoncvs needs none of it (ssh). Without INFO and EXAMPLES; IPV6 excluded, as
# officially.
# The version of the package: the official one with its date as YYMMDD, 1.20120905 is 1.120905
# (AZBSD_DATE_VERSION, Mk/azbsd-official.mk; aZ, 07.12.2026: a lower version for
# pkg, so pkg install -f once where it is installed).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	devel/cvs
AZBSD_DATE_VERSION=	yes
OPTIONS_EXCLUDE=	EXAMPLES INFO IPV6 KERBEROS

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
