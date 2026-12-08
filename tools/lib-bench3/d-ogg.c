/* SPDX-License-Identifier: BSD-2-Clause */
/* Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD) */
/*
 * d-ogg: libogg (audio/libogg: the container of the Vorbis of the recording of VirtualBox):
 * its bit packer (oggpack, what Vorbis codes its packets with), writing and reading values of
 * 1 to 32 bits; and the framing: packets into an Ogg stream, its pages out (their CRC), the
 * pages synced and read back into packets.
 */
#include <ogg/ogg.h>
#include "lb.h"

#define NVAL (24u << 20)
#define NPKT 200000

int
main(void)
{
	static unsigned char pkt[4096];
	unsigned int *val = malloc(NVAL * sizeof(*val)), *bits = malloc(NVAL * sizeof(*bits));
	unsigned char *pages = malloc(160u << 20);
	size_t plen = 0, i, got;
	oggpack_buffer ob;
	ogg_stream_state os, is;
	ogg_sync_state oy;
	ogg_packet op;
	ogg_page og;
	unsigned long sum = 0;
	double t;
	int k, r;

	if (val == NULL || bits == NULL || pages == NULL)
		return 1;
	for (i = 0; i < NVAL; i++) {
		bits[i] = 1 + (unsigned int)(lb_rand() % 32);
		val[i] = (unsigned int)lb_rand() & (bits[i] == 32 ? 0xffffffffu : (1u << bits[i]) - 1);
	}
	for (i = 0; i < sizeof(pkt); i++)
		pkt[i] = (unsigned char)lb_rand();

	t = lb_now();
	oggpack_writeinit(&ob);
	for (i = 0; i < NVAL; i++)
		oggpack_write(&ob, val[i], (int)bits[i]);
	sum += (unsigned long)oggpack_bytes(&ob);
	lb_out("oggpack_write of 24M values of 1 to 32 bits", t);
	t = lb_now();
	for (k = 0; k < 2; k++) {
		oggpack_buffer rb;

		oggpack_readinit(&rb, oggpack_get_buffer(&ob), oggpack_bytes(&ob));
		for (i = 0; i < NVAL; i++)
			sum += (unsigned long)oggpack_read(&rb, (int)bits[i]);
	}
	lb_out("oggpack_read of 24M values x2", t);
	oggpack_writeclear(&ob);

	t = lb_now();
	ogg_stream_init(&os, 12345);
	for (i = 0; i < NPKT; i++) {
		op.packet = pkt + (lb_rand() % 2048);
		op.bytes = 1 + (long)(lb_rand() % 1000);
		op.b_o_s = i == 0;
		op.e_o_s = i == NPKT - 1;
		op.granulepos = (ogg_int64_t)i * 1024;
		op.packetno = (ogg_int64_t)i;
		ogg_stream_packetin(&os, &op);
		while (ogg_stream_pageout(&os, &og) > 0) {
			memcpy(pages + plen, og.header, (size_t)og.header_len);
			plen += (size_t)og.header_len;
			memcpy(pages + plen, og.body, (size_t)og.body_len);
			plen += (size_t)og.body_len;
		}
	}
	while (ogg_stream_flush(&os, &og) > 0) {
		memcpy(pages + plen, og.header, (size_t)og.header_len);
		plen += (size_t)og.header_len;
		memcpy(pages + plen, og.body, (size_t)og.body_len);
		plen += (size_t)og.body_len;
	}
	ogg_stream_clear(&os);
	lb_out("ogg_stream_packetin and pageout of 200000 packets", t);

	t = lb_now();
	for (k = 0; k < 4; k++) {
		size_t o = 0;

		got = 0;
		ogg_sync_init(&oy);
		ogg_stream_init(&is, 12345);
		while (o < plen) {
			size_t n = plen - o < 65536 ? plen - o : 65536;
			char *b = ogg_sync_buffer(&oy, (long)n);

			memcpy(b, pages + o, n);
			ogg_sync_wrote(&oy, (long)n);
			o += n;
			while ((r = ogg_sync_pageout(&oy, &og)) != 0) {
				if (r < 0)
					return 1;
				ogg_stream_pagein(&is, &og);
				while ((r = ogg_stream_packetout(&is, &op)) != 0) {
					if (r < 0)
						return 1;
					got++;
					sum += (unsigned long)op.bytes;
				}
			}
		}
		ogg_stream_clear(&is);
		ogg_sync_clear(&oy);
	}
	lb_out("ogg_sync_pageout and packetout of the stream x4", t);
	LB_KEEP(sum);
	if (got != NPKT) {
		fprintf(stderr, "packets: %zu, not %d\n", got, NPKT);
		return 1;
	}
	fprintf(stderr, "the stream: %zu bytes\n", plen);
	return 0;
}
