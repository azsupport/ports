# lang/python3 of azsupport/ports: the official port (Mk/azbsd-official.mk), the meta
# port of the default Python (aZ, 11.11.2026): bin/python3 and its other links to
# the files of python3.12, and the dependency on python312, our lang/python3XX of
# PYTHON_DEFAULT. A build that needs only python3 to run its tools (azbsd/azbsd,
# ftp/curl) takes the official package (tools/build.sh).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	lang/python3

# The official port names no licence; that of the Python its links are of (the package
# python312 of lang/python312 has its own files of licences): so the package has its
# directory of licences too (share/licenses/<package>-<version>/, Mk/bsd.licenses.mk)
LICENSE=	PSFL

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
