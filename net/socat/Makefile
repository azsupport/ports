# net/socat of azsupport/ports: the official port (Mk/azbsd-official.mk), socat 1.8.1.3, the
# last release of upstream (its download directory, 08.12.2026: 2.0.0-b9 a beta; the tarball the
# same as the distinfo of the official port), for the standalone mode of security/acme.sh (aZ,
# 08.12.2026 20:10: «добавляй в дерево портов socat»), with the options of the official default:
# no READLINE, no IPV6DEFAULT, DOCS off in the make.conf of the builds; the OpenSSL of
# security/openssl of this tree (USES=ssl and ssl=openssl of the make.conf of the builds: the
# official Makefile then configures with --enable-openssl-base=${LOCALBASE}); built by clang23, the default
# (tests/ports/compiler/ports.tsv of azsupport/azsupport: measured, jail.yml 49936101745, every
# compiler within the spread, its time the kernel's and that of the OpenSSL of the base system). Its rc.d script socat and its
# socat-instances.conf.sample are those of the official port: the instances under daemon(8) as
# nobody by default, the configuration read by the rc.d script as root, root:wheel; the line of
# aZBSD.com and aZsupport.com goes into both at the stage (Mk/azbsd-copyright.sh).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	net/socat

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
