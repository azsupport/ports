# sysutils/grub2-bhyve of azsupport/ports: the official port (Mk/azbsd-official.mk), the
# grub loader of bhyve for the guests booted by grub (Linux and others), for
# sysutils/vm-bhyve (aZ, 19.11.2026), a PIE. Built with the GCC of the official packages (a
# build tool only).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	sysutils/grub2-bhyve
# no _FORTIFY_SOURCE (WITH_FORTIFY of tools/make.conf.in): grub declares memset, memcpy and
# the others of its own (grub/misc.h, EXPORT_FUNC), which the macros of the fortified
# string.h of libc turn into errors ("expected identifier or '(' before '__extension__'",
# run 45702768445)
FORTIFY_UNSAFE=	grub declares memset and the others of its own
# PIE (tests/ports/hardening of azsupport/azsupport, 12.12.2026: sbin/grub-bhyve EXEC; the
# official port has PIE_UNSAFE, which keeps Mk/Features/pie.mk away): grub-emu is a program
# of the host (kern/emu/full.c, gnulib: the CFLAGS of the port) linked of the grub core
# (kernel.img) and its modules, compiled with TARGET_CFLAGS ("-O0 -g" by default) and linked
# with -Wl,-r first, to which configure adds -fno-PIE and -fno-PIC (grub_CHECK_PIE and
# grub_CHECK_PIC: for the compilers that make a PIE by default, which a boot loader cannot
# be; grub-emu runs as a program). Here: those two lines out of configure (pre-configure, as
# the official post-patch is there), the default TARGET_CFLAGS with -fPIE, the CFLAGS of the
# programs with -fPIE -fPIC, and -pie in LDFLAGS_PROGRAM (conf/Makefile.common, empty: the
# LDFLAGS of the programs alone, not of kernel.img and the modules; -pie in LDFLAGS failed
# their links with -Wl,-r: "collect2: error: ld returned 1 exit status" at trig.module,
# jail.yml 49044721546 of azsupport/ports). The modules compiled so name
# _GLOBAL_OFFSET_TABLE_, which the final link of grub-emu defines: grub-core/genmoddep.awk
# takes it as it takes __gnu_local_gp of MIPS, not as a symbol no module defines (else
# "_GLOBAL_OFFSET_TABLE_ in <module> is not defined" stops moddep.lst, jail.yml 49061716864).
CONFIGURE_ENV+=	TARGET_CFLAGS="-O0 -g -fPIE"
CFLAGS+=	-fPIE -fPIC
MAKE_ARGS+=	LDFLAGS_PROGRAM=-pie

pre-configure:
	@${REINPLACE_CMD} -E -e '/^[[:space:]]*TARGET_CFLAGS="\$$TARGET_CFLAGS -fno-PI[CE]"$$/d' ${WRKSRC}/configure
	@if ${GREP} -n -e '-fno-PIE' -e '-fno-PIC' ${WRKSRC}/configure; then \
		${ECHO_MSG} "configure: -fno-PIE or -fno-PIC still there (above)"; ${FALSE}; fi
	@${REINPLACE_CMD} -e 's|else if (\$$3 != "__gnu_local_gp") {|else if ($$3 != "__gnu_local_gp" \&\& $$3 != "_GLOBAL_OFFSET_TABLE_") {|' \
		${WRKSRC}/grub-core/genmoddep.awk
	@${GREP} -q '"_GLOBAL_OFFSET_TABLE_")' ${WRKSRC}/grub-core/genmoddep.awk || \
		{ ${ECHO_MSG} "grub-core/genmoddep.awk: _GLOBAL_OFFSET_TABLE_ not taken"; ${FALSE}; }

post-install:
	@${SH} ${.CURDIR:H:H}/tools/hardening-check.sh ${STAGEDIR}${PREFIX}/sbin

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
