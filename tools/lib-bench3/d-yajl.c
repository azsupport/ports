/* SPDX-License-Identifier: BSD-2-Clause */
/* Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD) */
/*
 * d-yajl <file.json>: YAJL 2 (devel/yajl: the JSON of the request bodies that ModSecurity 3
 * reads): the parser with callbacks as ModSecurity has them (null, boolean, number as text,
 * string, map key, start and end of maps and arrays; UTF-8 checked), the body in chunks of
 * 64 KB; the tree (yajl_tree_parse, yajl_tree_free); a JSON generated from the tree
 * (yajl_gen); a parser that feeds a generator (json_reformat).
 */
#include <yajl/yajl_gen.h>
#include <yajl/yajl_parse.h>
#include <yajl/yajl_tree.h>
#include "lb.h"

static size_t ev;

static int cb_null(void *c) { (void)c; ev++; return 1; }
static int cb_bool(void *c, int b) { (void)c; ev += 1 + (size_t)b; return 1; }
static int cb_num(void *c, const char *s, size_t l) { (void)c; ev += l + (size_t)(unsigned char)s[0]; return 1; }
static int cb_str(void *c, const unsigned char *s, size_t l) { (void)c; ev += l + (l ? s[0] : 0); return 1; }
static int cb_smap(void *c) { (void)c; ev++; return 1; }
static int cb_key(void *c, const unsigned char *s, size_t l) { (void)c; ev += l + (l ? s[0] : 0); return 1; }
static int cb_emap(void *c) { (void)c; ev++; return 1; }
static int cb_sarr(void *c) { (void)c; ev++; return 1; }
static int cb_earr(void *c) { (void)c; ev++; return 1; }

static const yajl_callbacks count_cb = { cb_null, cb_bool, NULL, NULL, cb_num, cb_str, cb_smap, cb_key, cb_emap,
	cb_sarr, cb_earr };

/* the callbacks of json_reformat: each event into the generator */
static int r_null(void *c) { return yajl_gen_null((yajl_gen)c) == yajl_gen_status_ok; }
static int r_bool(void *c, int b) { return yajl_gen_bool((yajl_gen)c, b) == yajl_gen_status_ok; }
static int r_num(void *c, const char *s, size_t l) { return yajl_gen_number((yajl_gen)c, s, l) == yajl_gen_status_ok; }
static int r_str(void *c, const unsigned char *s, size_t l) { return yajl_gen_string((yajl_gen)c, s, l) == yajl_gen_status_ok; }
static int r_smap(void *c) { return yajl_gen_map_open((yajl_gen)c) == yajl_gen_status_ok; }
static int r_emap(void *c) { return yajl_gen_map_close((yajl_gen)c) == yajl_gen_status_ok; }
static int r_sarr(void *c) { return yajl_gen_array_open((yajl_gen)c) == yajl_gen_status_ok; }
static int r_earr(void *c) { return yajl_gen_array_close((yajl_gen)c) == yajl_gen_status_ok; }

static const yajl_callbacks gen_cb = { r_null, r_bool, NULL, NULL, r_num, r_str, r_smap, r_str, r_emap, r_sarr,
	r_earr };

static void
fail(const char *what, yajl_handle h, const unsigned char *t, size_t l)
{
	unsigned char *e = yajl_get_error(h, 1, t, l);

	fprintf(stderr, "%s: %s\n", what, (const char *)e);
	yajl_free_error(h, e);
	exit(1);
}

/* parse <text> <len> <callbacks> <context>: the text in chunks of 64 KB */
static void
parse(const unsigned char *t, size_t len, const yajl_callbacks *cb, void *ctx)
{
	yajl_handle h = yajl_alloc(cb, NULL, ctx);
	size_t o, n;

	yajl_config(h, yajl_allow_partial_values, 0);
	for (o = 0; o < len; o += n) {
		n = len - o < 65536 ? len - o : 65536;
		if (yajl_parse(h, t + o, n) != yajl_status_ok)
			fail("parse", h, t + o, n);
	}
	if (yajl_complete_parse(h) != yajl_status_ok)
		fail("complete", h, t, 0);
	yajl_free(h);
}

/* gen_value <generator> <value>: the tree into the generator */
static void
gen_value(yajl_gen g, yajl_val v)
{
	size_t i;

	switch (v->type) {
	case yajl_t_string:
		yajl_gen_string(g, (const unsigned char *)v->u.string, strlen(v->u.string));
		break;
	case yajl_t_number:
		yajl_gen_number(g, v->u.number.r, strlen(v->u.number.r));
		break;
	case yajl_t_object:
		yajl_gen_map_open(g);
		for (i = 0; i < v->u.object.len; i++) {
			yajl_gen_string(g, (const unsigned char *)v->u.object.keys[i], strlen(v->u.object.keys[i]));
			gen_value(g, v->u.object.values[i]);
		}
		yajl_gen_map_close(g);
		break;
	case yajl_t_array:
		yajl_gen_array_open(g);
		for (i = 0; i < v->u.array.len; i++)
			gen_value(g, v->u.array.values[i]);
		yajl_gen_array_close(g);
		break;
	case yajl_t_true:
		yajl_gen_bool(g, 1);
		break;
	case yajl_t_false:
		yajl_gen_bool(g, 0);
		break;
	default:
		yajl_gen_null(g);
		break;
	}
}

int
main(int argc, char **argv)
{
	size_t len, outlen = 0;
	char *t = lb_read(argc > 1 ? argv[1] : "in.json", &len), err[256];
	const unsigned char *buf;
	yajl_val tree = NULL;
	yajl_gen g;
	double t0;
	int i;

	t0 = lb_now();
	for (i = 0; i < 10; i++)
		parse((const unsigned char *)t, len, &count_cb, NULL);
	LB_KEEP(ev);
	lb_out("parse, callbacks of ModSecurity, chunks of 64 KB x10", t0);

	t0 = lb_now();
	for (i = 0; i < 4; i++) {
		if (tree != NULL)
			yajl_tree_free(tree);
		if ((tree = yajl_tree_parse(t, err, sizeof(err))) == NULL) {
			fprintf(stderr, "tree: %s\n", err);
			return 1;
		}
	}
	lb_out("yajl_tree_parse and yajl_tree_free x4", t0);

	t0 = lb_now();
	for (i = 0; i < 6; i++) {
		g = yajl_gen_alloc(NULL);
		gen_value(g, tree);
		yajl_gen_get_buf(g, &buf, &outlen);
		LB_KEEP(outlen + buf[outlen / 2]);
		yajl_gen_free(g);
	}
	lb_out("yajl_gen of the tree x6", t0);
	yajl_tree_free(tree);

	t0 = lb_now();
	for (i = 0; i < 4; i++) {
		g = yajl_gen_alloc(NULL);
		yajl_gen_config(g, yajl_gen_validate_utf8, 1);
		parse((const unsigned char *)t, len, &gen_cb, g);
		yajl_gen_get_buf(g, &buf, &outlen);
		LB_KEEP(outlen);
		yajl_gen_free(g);
	}
	lb_out("parse into yajl_gen (json_reformat) x4", t0);
	fprintf(stderr, "input %zu bytes, generated %zu bytes\n", len, outlen);
	return 0;
}
