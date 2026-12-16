# devel/ninja of azsupport/ports: the official port as it is (Mk/azbsd-official.mk), Ninja
# 1.13.2, which meson of our devel/meson runs (aZ, 26.11.2026 13:09: «Делаем его
# самодостаточным — лишние зависимости убираем, нужные собираем у нас.»: every run
# dependency of a package of the repository is a package of it), with the completions of
# bash and zsh (the official default), DOCS off (tools/make.conf.in). The builds of this
# tree take the official package as their build tool (AZBSD_TOOLS_OFFICIAL of
# tools/build.sh: USES=ninja, cmake), so this port builds nothing else again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	devel/ninja

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
