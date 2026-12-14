/* SPDX-License-Identifier: BSD-2-Clause */
/* Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD) */
/*
 * tools/prog-bench/hiredis.c, the driver of the group hiredis of tools/prog-bench.sh
 * (tools/prog-bench/hiredis.sh builds it against the libhiredis of each compiler):
 * d-hiredis [<scale>]: hiredis (databases/hiredis: the client library of Redis), the work of
 * the library itself with no network, what a client pays for besides the system calls:
 * - the commands put in the protocol as redisCommandArgv and redisAppendCommandArgv do
 *   (redisFormatSdsCommandArgv, redisFreeSdsCommand: the clients of PHP and redis-cli), and as
 *   redisCommand with a format does (redisFormatCommand: Sentinel, the examples of hiredis);
 * - the replies read as redisGetReply reads them (the reader of read.c, the reply objects of
 *   hiredis.c, freeReplyObject): pipelined replies fed in chunks of 16 KB, the buffer of
 *   redisBufferRead - status (SET), integers (INCR), bulk strings of 100 bytes (GET) and of
 *   64 KB (a large value), arrays of 100 bulk strings (MGET, LRANGE), maps of RESP3 with 50
 *   pairs (HGETALL with HELLO 3) with RESP3 doubles, booleans and nulls, and nested arrays of
 *   three levels (XRANGE with its entries).
 * Each result "<benchmark> <seconds>" on a line; the counts of the replies are checked, a
 * wrong one ends the program with status 1.
 */
#include <hiredis/hiredis.h>
#include <hiredis/read.h>
#include <hiredis/sds.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

static double
lb_now(void)
{
	struct timespec t;

	clock_gettime(CLOCK_MONOTONIC, &t);
	return (double)t.tv_sec + (double)t.tv_nsec * 1e-9;
}

/* a result: its name and the seconds since t0 */
static void
lb_out(const char *name, double t0)
{
	printf("%s %.6f\n", name, lb_now() - t0);
	fflush(stdout);
}

/* a sink the compiler cannot drop */
static volatile uint64_t lb_sink;
#define LB_KEEP(x) (lb_sink += (uint64_t)(x))

/* a fixed pseudo-random sequence (xorshift64*) */
static uint64_t lb_seed = 88172645463325252ULL;
static uint64_t
lb_rand(void)
{
	lb_seed ^= lb_seed >> 12;
	lb_seed ^= lb_seed << 25;
	lb_seed ^= lb_seed >> 27;
	return lb_seed * 2685821657736338717ULL;
}

#define CHUNK (16 * 1024)

static int scale = 1;

/* a buffer of replies, grown as it is written */
struct buf {
	char *p;
	size_t len, cap;
};

static void
put(struct buf *b, const char *s, size_t n)
{
	if (b->len + n + 1 > b->cap) {
		while (b->len + n + 1 > b->cap)
			b->cap = b->cap ? b->cap * 2 : 1 << 20;
		b->p = realloc(b->p, b->cap);
		if (b->p == NULL) {
			fprintf(stderr, "out of memory\n");
			exit(2);
		}
	}
	memcpy(b->p + b->len, s, n);
	b->len += n;
	b->p[b->len] = '\0';
}

static void
putf(struct buf *b, const char *fmt, long long v)
{
	char t[64];
	int n = snprintf(t, sizeof(t), fmt, v);

	put(b, t, (size_t)n);
}

/* a bulk string of <n> bytes of fixed pseudo-random letters */
static void
put_bulk(struct buf *b, size_t n)
{
	char *v = malloc(n);
	size_t i;

	for (i = 0; i < n; i++)
		v[i] = (char)('a' + lb_rand() % 26);
	putf(b, "$%lld\r\n", (long long)n);
	put(b, v, n);
	put(b, "\r\n", 2);
	free(v);
}

/* the sum of the leaves of a reply (their lengths and integers), and how many there are */
static uint64_t leaves;
static uint64_t
walk(const redisReply *r)
{
	uint64_t s = 0;
	size_t i;

	switch (r->type) {
	case REDIS_REPLY_ARRAY:
	case REDIS_REPLY_MAP:
	case REDIS_REPLY_SET:
	case REDIS_REPLY_PUSH:
		for (i = 0; i < r->elements; i++)
			s += walk(r->element[i]);
		return s;
	case REDIS_REPLY_INTEGER:
		leaves++;
		return (uint64_t)r->integer;
	case REDIS_REPLY_DOUBLE:
		leaves++;
		return (uint64_t)(r->dval * 100.0) + r->len;
	case REDIS_REPLY_BOOL:
		leaves++;
		return (uint64_t)r->integer;
	case REDIS_REPLY_NIL:
		leaves++;
		return 0;
	default:
		leaves++;
		return r->len;
	}
}

/*
 * parse <name> <buffer> <replies> <rounds>: the buffer read <rounds> times by a new reader
 * each, fed in chunks of 16 KB, every reply taken, walked and freed; the number of replies of
 * each round must be <replies>
 */
static void
parse(const char *name, const struct buf *b, size_t replies, int rounds)
{
	double t = lb_now();
	uint64_t sum = 0;
	int k;

	for (k = 0; k < rounds * scale; k++) {
		redisReader *rd = redisReaderCreate();
		size_t off = 0, got = 0;
		void *reply;

		while (off < b->len) {
			size_t n = b->len - off < CHUNK ? b->len - off : CHUNK;

			if (redisReaderFeed(rd, b->p + off, n) != REDIS_OK) {
				fprintf(stderr, "%s: redisReaderFeed: %s\n", name, rd->errstr);
				exit(1);
			}
			off += n;
			for (;;) {
				if (redisReaderGetReply(rd, &reply) != REDIS_OK) {
					fprintf(stderr, "%s: redisReaderGetReply: %s\n", name, rd->errstr);
					exit(1);
				}
				if (reply == NULL)
					break;
				sum += walk(reply);
				freeReplyObject(reply);
				got++;
			}
		}
		redisReaderFree(rd);
		if (got != replies) {
			fprintf(stderr, "%s: %zu replies, not %zu\n", name, got, replies);
			exit(1);
		}
	}
	LB_KEEP(sum);
	lb_out(name, t);
}

int
main(int argc, char **argv)
{
	struct buf b = { NULL, 0, 0 };
	char key[64], val[101], *fields[64];
	const char *av[64];
	size_t avl[64];
	double t;
	uint64_t sum = 0;
	long long n, i, j;

	if (argc > 1)
		scale = atoi(argv[1]) > 0 ? atoi(argv[1]) : 1;
	for (i = 0; i < 100; i++)
		val[i] = (char)('a' + lb_rand() % 26);
	val[100] = '\0';

	/* the commands: as redisAppendCommandArgv (an sds of the protocol, then freed) */
	t = lb_now();
	n = 3000000LL * scale;
	for (i = 0; i < n; i++) {
		sds cmd;
		long long len;

		snprintf(key, sizeof(key), "session:%lld", i & 0xffff);
		av[0] = "SET"; avl[0] = 3;
		av[1] = key; avl[1] = strlen(key);
		av[2] = val; avl[2] = 100;
		len = redisFormatSdsCommandArgv(&cmd, 3, av, avl);
		if (len <= 0) {
			fprintf(stderr, "redisFormatSdsCommandArgv failed\n");
			return 1;
		}
		sum += (uint64_t)len + (unsigned char)cmd[len - 3];
		redisFreeSdsCommand(cmd);
	}
	LB_KEEP(sum);
	lb_out("format argv SET 100 B x3M", t);

	for (i = 0; i < 20; i++) {
		fields[i] = malloc(32);
		snprintf(fields[i], 32, "field:%lld", i);
	}
	t = lb_now();
	n = 400000LL * scale;
	for (i = 0; i < n; i++) {
		sds cmd;
		long long len;

		snprintf(key, sizeof(key), "user:%lld", i & 0xffff);
		av[0] = "HSET"; avl[0] = 4;
		av[1] = key; avl[1] = strlen(key);
		for (j = 0; j < 20; j++) {
			av[2 + 2 * j] = fields[j]; avl[2 + 2 * j] = strlen(fields[j]);
			av[3 + 2 * j] = val; avl[3 + 2 * j] = 20 + (size_t)j * 4;
		}
		len = redisFormatSdsCommandArgv(&cmd, 42, av, avl);
		if (len <= 0)
			return 1;
		sum += (uint64_t)len;
		redisFreeSdsCommand(cmd);
	}
	LB_KEEP(sum);
	lb_out("format argv HSET 20 fields x400k", t);

	/* the commands: as redisCommand with a format */
	t = lb_now();
	n = 1200000LL * scale;
	for (i = 0; i < n; i++) {
		char *cmd;
		int len;

		snprintf(key, sizeof(key), "session:%lld", i & 0xffff);
		len = redisFormatCommand(&cmd, "SET %s %b EX %d", key, val, (size_t)100, 1440);
		if (len <= 0) {
			fprintf(stderr, "redisFormatCommand failed\n");
			return 1;
		}
		sum += (uint64_t)len;
		redisFreeCommand(cmd);
	}
	LB_KEEP(sum);
	lb_out("format redisFormatCommand SET EX x1.2M", t);

	/* the replies */
	b.len = 0;
	for (i = 0; i < 100000; i++)
		put(&b, "+OK\r\n", 5);
	parse("parse status +OK 100k x240", &b, 100000, 240);

	b.len = 0;
	for (i = 0; i < 100000; i++)
		putf(&b, ":%lld\r\n", 1000000 + i * 7919);
	parse("parse integer 100k x200", &b, 100000, 200);

	b.len = 0;
	for (i = 0; i < 100000; i++)
		put_bulk(&b, 100);
	parse("parse bulk 100 B 100k x150", &b, 100000, 150);

	b.len = 0;
	for (i = 0; i < 160; i++)
		put_bulk(&b, 65536);
	parse("parse bulk 64 KB 160 x750", &b, 160, 750);

	b.len = 0;
	for (i = 0; i < 2000; i++) {
		put(&b, "*100\r\n", 6);
		for (j = 0; j < 100; j++)
			put_bulk(&b, 20 + (size_t)((i + j) % 60));
	}
	parse("parse array of 100 bulk 2000 x75", &b, 2000, 75);

	b.len = 0;
	for (i = 0; i < 2000; i++) {
		put(&b, "%50\r\n", 5);
		for (j = 0; j < 50; j++) {
			put_bulk(&b, 8 + (size_t)(j % 8));
			switch ((i + j) % 4) {
			case 0: put_bulk(&b, 40); break;
			case 1: putf(&b, ",%lld.25\r\n", (i * 31 + j) % 100000); break;
			case 2: put(&b, (j & 1) ? "#t\r\n" : "#f\r\n", 4); break;
			default: put(&b, "_\r\n", 3); break;
			}
		}
	}
	parse("parse RESP3 map of 50 2000 x75", &b, 2000, 75);

	b.len = 0;
	for (i = 0; i < 2000; i++) {
		put(&b, "*10\r\n", 5);
		for (j = 0; j < 10; j++) {
			put(&b, "*2\r\n", 4);
			putf(&b, "$15\r\n17%013lld\r\n", i * 10 + j);
			put(&b, "*6\r\n", 4);
			put_bulk(&b, 6); put_bulk(&b, 30);
			put_bulk(&b, 4); put_bulk(&b, 12);
			put_bulk(&b, 5); put_bulk(&b, 64);
		}
	}
	parse("parse nested arrays XRANGE 2000 x80", &b, 2000, 80);
	LB_KEEP(leaves);
	free(b.p);
	return 0;
}
