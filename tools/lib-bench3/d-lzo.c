/* SPDX-License-Identifier: BSD-2-Clause */
/* Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD) */
/*
 * d-lzo <file>: LZO 2 (archivers/lzo2: the Ultra encoding of LibVNCServer, lzo1x_1): LZO1X-1
 * and LZO1X-999 compression, the decompression, safe and not, of the file.
 */
#include <lzo/lzo1x.h>
#include "lb.h"

int
main(int argc, char **argv)
{
	size_t len;
	unsigned char *in = (unsigned char *)lb_read(argc > 1 ? argv[1] : "corpus", &len);
	size_t cap = len + len / 16 + 64 + 3, small = len < (6u << 20) ? len : (6u << 20);
	unsigned char *c = malloc(cap), *d = malloc(len + 16), *c999 = malloc(cap);
	unsigned char *wrk = malloc(LZO1X_999_MEM_COMPRESS > LZO1X_1_MEM_COMPRESS ? LZO1X_999_MEM_COMPRESS : LZO1X_1_MEM_COMPRESS);
	lzo_uint clen = 0, c999len = 0, dlen;
	double t;
	int i;

	if (lzo_init() != LZO_E_OK || c == NULL || d == NULL || c999 == NULL || wrk == NULL)
		return 1;
	t = lb_now();
	for (i = 0; i < 6; i++) {
		clen = cap;
		if (lzo1x_1_compress(in, len, c, &clen, wrk) != LZO_E_OK)
			return 1;
	}
	lb_out("lzo1x_1 compress x6", t);
	t = lb_now();
	if (lzo1x_999_compress(in, small, c999, &c999len, wrk) != LZO_E_OK)
		return 1;
	lb_out("lzo1x_999 compress of 6 MB x1", t);
	t = lb_now();
	for (i = 0; i < 10; i++) {
		dlen = len;
		if (lzo1x_decompress_safe(c, clen, d, &dlen, NULL) != LZO_E_OK || dlen != len)
			return 1;
	}
	lb_out("lzo1x_decompress_safe x10", t);
	t = lb_now();
	for (i = 0; i < 10; i++) {
		dlen = len;
		if (lzo1x_decompress(c, clen, d, &dlen, NULL) != LZO_E_OK || dlen != len)
			return 1;
	}
	lb_out("lzo1x_decompress x10", t);
	t = lb_now();
	for (i = 0; i < 30; i++) {
		dlen = small;
		if (lzo1x_decompress_safe(c999, c999len, d, &dlen, NULL) != LZO_E_OK || dlen != small)
			return 1;
	}
	lb_out("lzo1x_decompress_safe of the 999 stream x30", t);
	LB_KEEP(memcmp(d, in, small));
	fprintf(stderr, "%zu bytes: lzo1x_1 %lu, lzo1x_999 (6 MB) %lu\n", len, (unsigned long)clen, (unsigned long)c999len);
	return 0;
}
