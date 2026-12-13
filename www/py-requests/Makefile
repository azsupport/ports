# www/py-requests of azsupport/ports: the official port as it is (Mk/azbsd-official.mk),
# Requests 2.34.2, the package py312-requests of our lang/python312, which www/yt-dlp
# runs with (aZ, 26.11.2026 13:09: «Делаем его самодостаточным — лишние зависимости
# убираем, нужные собираем у нас.»): with SOCKS (the default: py-pysocks), on certifi,
# charset-normalizer, idna, urllib3 and PySocks of security/py-certifi,
# textproc/py-charset-normalizer, dns/py-idna, net/py-urllib3 and net/py-pysocks. The
# builds of this tree take the official package as their build tool
# (AZBSD_TOOLS_OFFICIAL of tools/build.sh: databases/mongodb80), so this port builds
# again only www/yt-dlp, which runs with it.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	www/py-requests

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
