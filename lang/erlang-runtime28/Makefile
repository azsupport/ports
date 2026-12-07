# lang/erlang-runtime28 of azsupport/ports: the official port (Mk/azsupport-official.mk), the
# Erlang/OTP 28 runtime of net/rabbitmq (aZ, 20.11.2026), with KQUEUE,
# OPENSSL (the crypto of the base system, which RabbitMQ needs) and SHARING of the
# official default; CHUNKS (the documentation in the console), CORBA and SCTP off,
# DTRACE off (tools/make.conf.in), JAVA, ODBC and WX off as in the official default.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZSUPPORT_OFFICIAL=	lang/erlang-runtime28
OPTIONS_EXCLUDE=	CHUNKS CORBA SCTP
# the message of the official port, with the line of aZsupport.com: files/ here
# (identical but for that line); the patches stay those of the official port
# (PATCHDIR)
FILESDIR=	${.CURDIR}/files

.include "${.CURDIR:H:H}/Mk/azsupport-official.mk"
