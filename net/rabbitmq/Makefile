# net/rabbitmq of azsupport/ports: the official port (Mk/azbsd-official.mk), RabbitMQ 4.4.1
# (aZ, 20.11.2026), its first flavor er28 (the package rabbitmq, on
# lang/erlang-runtime28 of this tree), the generic Unix release of upstream with the
# rc.d script rabbitmq of the official port.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	net/rabbitmq
# the rc.d script rabbitmq and the message of the official port, with the line of
# aZsupport.com: files/ and pkg-message here (identical but for that line); the patch
# stays that of the official port (PATCHDIR)
FILESDIR=	${.CURDIR}/files
PKGMESSAGE=	${.CURDIR}/pkg-message

# the configuration root's, read by the group rabbitmq (aZ, 08.12.2026 15:41:
# «почему бы не делать рута владельцем, а группой юзера программы давать только
# чтение?», as textproc/manticore): the node reads it as rabbitmq
# (the rc script runs it with su), and etc/rabbitmq, rabbitmq's (0750) in the
# official port, is also where enabled_plugins is written, a new file moved
# over it (rabbit_file:write_term_file of RabbitMQ 4.4.1), by rabbitmq-plugins
# run as rabbitmq (sudo -u rabbitmq of the message of the official port) and by
# the node itself with RABBITMQ_ENABLED_PLUGINS: so root:rabbitmq 1770, the group
# writes it and, with the sticky bit, removes or replaces only its own files
# (as dns/unbound): the plist of the official port changed after generate-plist,
# as security/stunnel does; pkg changes no directory there before: the rc script
# warns, with the commands
post-stage:
	@${SED} -i '' -e 's|^@dir(rabbitmq,rabbitmq,750) etc/rabbitmq$$|@dir(root,rabbitmq,1770) etc/rabbitmq|' ${TMPPLIST}
	@${GREP} -q -x '@dir(root,rabbitmq,1770) etc/rabbitmq' ${TMPPLIST} || \
		{ ${ECHO_MSG} "the plist of the official port: no @dir(rabbitmq,rabbitmq,750) etc/rabbitmq"; ${FALSE}; }
.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
