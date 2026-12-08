/* SPDX-License-Identifier: BSD-2-Clause */
/* Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD) */
/*
 * d-vnc: LibVNCServer (net/libvncserver: the VNC server of VirtualBox) encoding the updates of a
 * desktop of 1280x800 (32 bits) for a viewer in each encoding viewers ask for: Tight with JPEG
 * (quality 6) and without, ZRLE, Hextile, Zlib, Ultra (LZO); whole frames (a text area rewritten
 * between them), and small rectangles as typing changes them. The viewer is a socket pair: its
 * messages (SetEncodings, FramebufferUpdateRequest) written into it are read by the server
 * (rfbProcessClientMessage), which encodes and sends the update (rfbUpdateClient); a thread
 * reads and drops what it sends. The handshake is skipped (the state normal, the pixel format of
 * the server). JPEG and zlib are those of the packages and of the base system, the same for
 * every build: what differs is the code of LibVNCServer.
 */
#include <sys/socket.h>
#include <pthread.h>
#include <signal.h>
#include <unistd.h>
#include <rfb/rfb.h>
#include "lb.h"

#define W 1280
#define H 800

static unsigned char *fb;
static int viewer;
static volatile unsigned long long received;

static void *
drain(void *a)
{
	static char b[1 << 20];
	ssize_t n;

	(void)a;
	while ((n = read(viewer, b, sizeof(b))) > 0)
		received += (unsigned long long)n;
	return NULL;
}

/* the desktop: a gradient, a window of text with a title bar, a photo */
static void
paint(void)
{
	int x, y;

	for (y = 0; y < H; y++)
		for (x = 0; x < W; x++) {
			unsigned char *p = fb + (y * W + x) * 4;

			p[0] = (unsigned char)(40 + x * 60 / W);
			p[1] = (unsigned char)(70 + y * 80 / H);
			p[2] = (unsigned char)(120 + (x + y) * 60 / (W + H));
			p[3] = 0;
		}
	for (y = 60; y < 700; y++)
		for (x = 40; x < 760; x++) {
			unsigned char *p = fb + (y * W + x) * 4;

			if (y < 84) {
				p[0] = 200; p[1] = 120; p[2] = 40;
			} else if (x == 40 || x == 759 || y == 699) {
				p[0] = p[1] = p[2] = 90;
			} else {
				p[0] = p[1] = p[2] = 250;
			}
		}
	for (y = 120; y < 620; y++)
		for (x = 800; x < 1240; x++) {
			unsigned char *p = fb + (y * W + x) * 4;
			int n = (int)(lb_rand() % 24);

			p[0] = (unsigned char)(128 + 100 * ((x * 7 + y * 3) % 256 - 128) / 256 + n);
			p[1] = (unsigned char)(110 + ((x - 800) * (y - 120) / 900) % 90 + n);
			p[2] = (unsigned char)(90 + ((x ^ y) & 63) + n);
		}
}

/* glyphs: cells of 8x16 in the text window, dark on white, from the sequence */
static void
text(int x0, int y0, int cols, int rows)
{
	int r, c, gy, gx;

	for (r = 0; r < rows; r++)
		for (c = 0; c < cols; c++) {
			uint64_t g = lb_rand();
			int blank = (g & 7) == 0;

			for (gy = 0; gy < 16; gy++)
				for (gx = 0; gx < 8; gx++) {
					unsigned char *p = fb + ((y0 + r * 16 + gy) * W + x0 + c * 8 + gx) * 4;
					int on = !blank && gy > 2 && gy < 13 && gx < 7 && ((g >> ((gy * 7 + gx) % 60)) & 1);

					p[0] = p[1] = p[2] = on ? 20 : 250;
				}
		}
}

static void
put32(unsigned char *p, uint32_t v)
{
	p[0] = (unsigned char)(v >> 24); p[1] = (unsigned char)(v >> 16); p[2] = (unsigned char)(v >> 8); p[3] = (unsigned char)v;
}

/* the viewer sends a message, the server reads it */
static void
send_msg(rfbClientPtr cl, const unsigned char *m, size_t n)
{
	if (write(viewer, m, n) != (ssize_t)n) {
		fprintf(stderr, "write to the server failed\n");
		exit(1);
	}
	rfbProcessClientMessage(cl);
	if (cl->sock == RFB_INVALID_SOCKET) {
		fprintf(stderr, "the server closed the client\n");
		exit(1);
	}
}

/* SetEncodings: the encoding, a quality level (-1: none) and the compression level 6 */
static void
encodings(rfbClientPtr cl, int32_t enc, int quality)
{
	unsigned char m[4 + 3 * 4];
	int n = 0;

	m[0] = rfbSetEncodings;
	m[1] = 0;
	put32(m + 4 + 4 * n++, (uint32_t)enc);
	if (quality >= 0)
		put32(m + 4 + 4 * n++, (uint32_t)(rfbEncodingQualityLevel0 + quality));
	put32(m + 4 + 4 * n++, (uint32_t)(rfbEncodingCompressLevel0 + 6));
	m[2] = 0;
	m[3] = (unsigned char)n;
	send_msg(cl, m, 4 + 4 * (size_t)n);
}

/* FramebufferUpdateRequest of the whole screen, incremental or not, and the update sent */
static void
update(rfbClientPtr cl, int incremental)
{
	unsigned char m[10] = { rfbFramebufferUpdateRequest, (unsigned char)incremental, 0, 0, 0, 0,
		W >> 8, W & 255, H >> 8, H & 255 };

	send_msg(cl, m, sizeof(m));
	if (!rfbUpdateClient(cl)) {
		fprintf(stderr, "no update was sent\n");
		exit(1);
	}
}

static void
fullframes(rfbClientPtr cl, const char *name, int32_t enc, int quality, int frames)
{
	double t;
	int i;

	encodings(cl, enc, quality);
	t = lb_now();
	for (i = 0; i < frames; i++) {
		text(48, 92, 88, 36);
		update(cl, 0);
	}
	lb_out(name, t);
}

static void
typing(rfbClientPtr cl, const char *name, int32_t enc, int n)
{
	double t;
	int i;

	encodings(cl, enc, -1);
	update(cl, 0);
	t = lb_now();
	for (i = 0; i < n; i++) {
		int x = 48 + (i % 80) * 8, y = 92 + ((i / 80) % 36) * 16;

		text(x, y, 4, 1);
		rfbMarkRectAsModified(cl->screen, x, y, x + 32, y + 16);
		update(cl, 1);
	}
	lb_out(name, t);
}

int
main(int argc, char **argv)
{
	rfbScreenInfoPtr s;
	rfbClientPtr cl;
	pthread_t th;
	int sv[2], big = 1 << 20;

	signal(SIGPIPE, SIG_IGN);
	rfbLogEnable(0);
	s = rfbGetScreen(&argc, argv, W, H, 8, 3, 4);
	if (s == NULL || (fb = malloc(W * H * 4)) == NULL)
		return 1;
	s->frameBuffer = (char *)fb;
	s->deferUpdateTime = 0;
	paint();
	text(48, 92, 88, 36);
	if (socketpair(AF_UNIX, SOCK_STREAM, 0, sv) != 0)
		return 1;
	setsockopt(sv[0], SOL_SOCKET, SO_SNDBUF, &big, sizeof(big));
	setsockopt(sv[1], SOL_SOCKET, SO_RCVBUF, &big, sizeof(big));
	viewer = sv[1];
	if (pthread_create(&th, NULL, drain, NULL) != 0)
		return 1;
	if ((cl = rfbNewClient(s, sv[0])) == NULL) {
		fprintf(stderr, "no client\n");
		return 1;
	}
	cl->state = RFB_NORMAL;

	fullframes(cl, "tight, JPEG quality 6: 40 frames", rfbEncodingTight, 6, 40);
	fullframes(cl, "tight, lossless: 30 frames", rfbEncodingTight, -1, 30);
	fullframes(cl, "zrle: 20 frames", rfbEncodingZRLE, -1, 20);
	fullframes(cl, "hextile: 60 frames", rfbEncodingHextile, -1, 60);
	fullframes(cl, "zlib: 12 frames", rfbEncodingZlib, -1, 12);
	fullframes(cl, "ultra (LZO): 120 frames", rfbEncodingUltra, -1, 120);
	typing(cl, "typing, tight: 20000 rectangles of 32x16", rfbEncodingTight, 20000);
	typing(cl, "typing, zrle: 20000 rectangles of 32x16", rfbEncodingZRLE, 20000);
	shutdown(sv[0], SHUT_RDWR);
	pthread_join(th, NULL);
	fprintf(stderr, "bytes received by the viewer: %llu\n", (unsigned long long)received);
	return 0;
}
