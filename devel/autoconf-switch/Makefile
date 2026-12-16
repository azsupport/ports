# devel/autoconf-switch of azsupport/ports: the official port as it is
# (Mk/azbsd-official.mk), the scripts autoconf, autoheader, autom4te, autoreconf ...
# that run the autoconf of DEFAULT_AUTOCONF (aZ, 26.11.2026 13:09: «Делаем его
# самодостаточным — лишние зависимости убираем, нужные собираем у нас.»): the autoconf of
# devel/autoconf runs with it. The builds of this tree take the official package as
# their build tool (AZBSD_TOOLS_OFFICIAL of tools/build.sh), so this port builds
# nothing else again; devel/autoconf, which runs with it, gets this one.
# The version of the package: the official one with its date as YYMMDD, 20220527 is 220527
# (AZBSD_DATE_VERSION, Mk/azbsd-official.mk; aZ, 07.12.2026: a lower version for
# pkg, so pkg install -f once where it is installed).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	devel/autoconf-switch
AZBSD_DATE_VERSION=	yes

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
