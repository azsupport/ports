# net-p2p/rtorrent of azsupport/ports: the official port as it is (Mk/azbsd-official.mk),
# the BitTorrent client in the console, its XML-RPC on the tinyxml2 inside it (aZ,
# 19.11.2026), on net-p2p/libtorrent of this tree.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	net-p2p/rtorrent
# the rc.d script rtorrent and the message of the official port, with the line of
# aZsupport.com: files/ here (identical but for that line)
FILESDIR=	${.CURDIR}/files

# the configuration root's, read by the group rtorrent (aZ, 08.12.2026 15:41:
# «почему бы не делать рута владельцем, а группой юзера программы давать только
# чтение?», as textproc/manticore): the rc script runs rtorrent as rtorrent_user,
# which reads it, so ETCDIR root:rtorrent 0750 and rtorrent.conf.sample, and so
# the rtorrent.conf pkg makes of it, root:rtorrent 0640 (root:wheel 0755 and
# 0644 in the official port): the plist of the official port changed after
# generate-plist, as security/stunnel does; pkg changes no configuration
# installed before: the rc script warns, with the commands
post-stage:
	@${SED} -i '' -e 's|^@sample ${ETCDIR}/rtorrent\.conf\.sample$$|@sample(root,${GROUPS},640) ${ETCDIR}/rtorrent.conf.sample|' ${TMPPLIST}
	@${GREP} -q -x '@sample(root,${GROUPS},640) ${ETCDIR}/rtorrent.conf.sample' ${TMPPLIST} || \
		{ ${ECHO_MSG} "the plist of the official port: no @sample ${ETCDIR}/rtorrent.conf.sample"; ${FALSE}; }
	@${ECHO} "@dir(root,${GROUPS},0750) ${ETCDIR}" >> ${TMPPLIST}
.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
