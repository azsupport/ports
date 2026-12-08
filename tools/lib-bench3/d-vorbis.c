/* SPDX-License-Identifier: BSD-2-Clause */
/* Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD) */
/*
 * d-vorbis: libvorbis (audio/libvorbis: the audio of the recording of VirtualBox): 40 s of
 * stereo at 44.1 kHz (chords, a melody with its envelopes and a little noise, the same on
 * every run) encoded by vorbisenc (VBR, the qualities 0.1, 0.4 and 0.8), into Ogg pages in
 * memory (libogg of the packages); the stream of 0.4 decoded (vorbis_synthesis) four times.
 */
#include <math.h>
#include <vorbis/codec.h>
#include <vorbis/vorbisenc.h>
#include "lb.h"

#define RATE 44100
#define SECS 40
#define NS (RATE * SECS)

static float *pcm[2];
static unsigned char *strm;
static size_t slen;

static void
put(ogg_page *og)
{
	memcpy(strm + slen, og->header, (size_t)og->header_len);
	slen += (size_t)og->header_len;
	memcpy(strm + slen, og->body, (size_t)og->body_len);
	slen += (size_t)og->body_len;
}

static void
encode(float q)
{
	vorbis_info vi;
	vorbis_comment vc;
	vorbis_dsp_state vd;
	vorbis_block vb;
	ogg_stream_state os;
	ogg_packet h0, h1, h2, op;
	ogg_page og;
	long o = 0;
	int c;

	slen = 0;
	vorbis_info_init(&vi);
	if (vorbis_encode_init_vbr(&vi, 2, RATE, q) != 0)
		exit(1);
	vorbis_comment_init(&vc);
	vorbis_comment_add_tag(&vc, "ENCODER", "d-vorbis");
	vorbis_analysis_init(&vd, &vi);
	vorbis_block_init(&vd, &vb);
	ogg_stream_init(&os, 77);
	vorbis_analysis_headerout(&vd, &vc, &h0, &h1, &h2);
	ogg_stream_packetin(&os, &h0);
	ogg_stream_packetin(&os, &h1);
	ogg_stream_packetin(&os, &h2);
	while (ogg_stream_flush(&os, &og) > 0)
		put(&og);
	for (;;) {
		long n = NS - o < 1024 ? NS - o : 1024;

		if (n > 0) {
			float **b = vorbis_analysis_buffer(&vd, (int)n);

			for (c = 0; c < 2; c++)
				memcpy(b[c], pcm[c] + o, (size_t)n * sizeof(float));
			vorbis_analysis_wrote(&vd, (int)n);
			o += n;
		} else
			vorbis_analysis_wrote(&vd, 0);
		while (vorbis_analysis_blockout(&vd, &vb) == 1) {
			vorbis_analysis(&vb, NULL);
			vorbis_bitrate_addblock(&vb);
			while (vorbis_bitrate_flushpacket(&vd, &op)) {
				ogg_stream_packetin(&os, &op);
				while (ogg_stream_pageout(&os, &og) > 0)
					put(&og);
			}
		}
		if (n == 0)
			break;
	}
	while (ogg_stream_flush(&os, &og) > 0)
		put(&og);
	ogg_stream_clear(&os);
	vorbis_block_clear(&vb);
	vorbis_dsp_clear(&vd);
	vorbis_comment_clear(&vc);
	vorbis_info_clear(&vi);
}

static long
decode(void)
{
	ogg_sync_state oy;
	ogg_stream_state os;
	ogg_page og;
	ogg_packet op;
	vorbis_info vi;
	vorbis_comment vc;
	vorbis_dsp_state vd;
	vorbis_block vb;
	float **out;
	long samples = 0;
	size_t o = 0;
	int heads = 0, n, started = 0;
	double acc = 0;

	ogg_sync_init(&oy);
	vorbis_info_init(&vi);
	vorbis_comment_init(&vc);
	while (o < slen) {
		size_t k = slen - o < 65536 ? slen - o : 65536;
		char *b = ogg_sync_buffer(&oy, (long)k);

		memcpy(b, strm + o, k);
		ogg_sync_wrote(&oy, (long)k);
		o += k;
		while (ogg_sync_pageout(&oy, &og) == 1) {
			if (!started) {
				ogg_stream_init(&os, ogg_page_serialno(&og));
				started = 1;
			}
			ogg_stream_pagein(&os, &og);
			while (ogg_stream_packetout(&os, &op) == 1) {
				if (heads < 3) {
					if (vorbis_synthesis_headerin(&vi, &vc, &op) != 0)
						exit(1);
					if (++heads == 3) {
						vorbis_synthesis_init(&vd, &vi);
						vorbis_block_init(&vd, &vb);
					}
					continue;
				}
				if (vorbis_synthesis(&vb, &op) == 0)
					vorbis_synthesis_blockin(&vd, &vb);
				while ((n = vorbis_synthesis_pcmout(&vd, &out)) > 0) {
					acc += out[0][n / 2] + out[1][n - 1];
					samples += n;
					vorbis_synthesis_read(&vd, n);
				}
			}
		}
	}
	LB_KEEP(acc != 0);
	vorbis_block_clear(&vb);
	vorbis_dsp_clear(&vd);
	ogg_stream_clear(&os);
	vorbis_comment_clear(&vc);
	vorbis_info_clear(&vi);
	ogg_sync_clear(&oy);
	return samples;
}

int
main(void)
{
	static const double notes[] = { 261.63, 293.66, 329.63, 349.23, 392.00, 440.00, 493.88, 523.25 };
	double t;
	long i, s = 0;
	int c, k;

	pcm[0] = malloc(NS * sizeof(float));
	pcm[1] = malloc(NS * sizeof(float));
	strm = malloc(32u << 20);
	if (pcm[0] == NULL || pcm[1] == NULL || strm == NULL)
		return 1;
	for (i = 0; i < NS; i++) {
		double x = (double)i / RATE, beat = fmod(x, 0.25) / 0.25, env = exp(-4.0 * beat);
		double mel = notes[((i / (RATE / 4)) * 5 + 3) % 8] * 2;
		double ch = 0.18 * sin(2 * M_PI * 130.81 * x) + 0.15 * sin(2 * M_PI * 196.0 * x) + 0.12 * sin(2 * M_PI * 164.81 * x);
		double noise = ((double)(lb_rand() % 2001) - 1000.0) / 1000.0 * 0.02;

		for (c = 0; c < 2; c++)
			pcm[c][i] = (float)(ch * (c ? 0.8 : 1.0) + env * 0.3 * sin(2 * M_PI * mel * x + c * 0.3) + noise);
	}
	t = lb_now();
	encode(0.1f);
	lb_out("vorbisenc VBR q0.1, 40 s stereo 44.1 kHz", t);
	t = lb_now();
	encode(0.8f);
	lb_out("vorbisenc VBR q0.8, 40 s stereo 44.1 kHz", t);
	t = lb_now();
	encode(0.4f);
	lb_out("vorbisenc VBR q0.4, 40 s stereo 44.1 kHz", t);
	t = lb_now();
	for (k = 0; k < 4; k++)
		s += decode();
	lb_out("vorbis_synthesis of the q0.4 stream x4", t);
	if (s != 4L * NS) {
		fprintf(stderr, "decoded %ld samples, not %ld\n", s, 4L * NS);
		return 1;
	}
	fprintf(stderr, "the stream of q0.4: %zu bytes\n", slen);
	return 0;
}
