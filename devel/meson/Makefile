# devel/meson of azsupport/ports: the official port as it is (Mk/azbsd-official.mk), Meson
# 1.12.1 for the servers and for Python (aZ, 16.12.2026 08:14: «ну meson как вариант к нам
# в порты добавить можешь, он не большой порт и питону может пригодиться»): on our
# python312, with ninja of our devel/ninja, which it runs. Its distfile goes into the
# distfiles of the builds as that of every port, and so to https://src.azbsd.com, from where
# the builds of tools/ubuntu take the same file (tools/ubuntu/sources.conf). The builds of
# this tree take the official package as their build tool (AZBSD_TOOLS_OFFICIAL of
# tools/build.sh: USES=meson), so this port builds nothing else again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	devel/meson

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
