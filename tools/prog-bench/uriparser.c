/*
 * SPDX-License-Identifier: BSD-2-Clause
 * Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
 *
 * tools/prog-bench/uriparser.c: the driver of the group uriparser of tools/prog-bench.sh
 * (tools/prog-bench/uriparser.sh), built against liburiparser of each compiler. The work of
 * the library as ext/uri of PHP 8.5 asks it (Uri\Rfc3986\Uri: uri_parser_rfc3986.c), with no
 * input or output: parse (uriParseSingleUriExMmA of 16 URIs: schemes, user info, IPv4, IPv6
 * and IPvFuture hosts, ports, percent-encoding, queries, fragments, relative references);
 * normalize (a copy of the parsed URI, uriNormalizeSyntaxExMmA of every component, its
 * string: what equals() and toString() of a normalized URI do); resolve (the 23 references
 * of RFC 3986 5.4.1 and 5.4.2 against its base, uriAddBaseUriExMmA strictly, and the string);
 * query (uriDissectQueryMallocA and uriComposeQueryMallocA of 24 pairs); escape (uriEscapeA
 * of 2 KB of mixed text, uriUnescapeInPlaceA of it). A line each: <benchmark> <seconds>; the
 * sum of the lengths of the strings it made on stderr (the same for every build).
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <uriparser/Uri.h>

static const char *uris[] = {
    "https://user:pass@www.example.com:8443/a/b/../c/./d.php?x=1&y=%41%42&z#frag",
    "http://example.org/path%20with%20spaces/index.html",
    "HTTP://WWW.EXAMPLE.COM/%7Euser/a/./b/../c?Q=%3d#Top",
    "ftp://ftp.is.co.za/rfc/rfc1808.txt",
    "http://[2001:db8::7]:80/c=GB?objectClass?one",
    "http://[v7.fe80::1-en0]/x",
    "mailto:John.Doe@example.com",
    "news:comp.infosystems.www.servers.unix",
    "tel:+1-816-555-1212",
    "telnet://192.0.2.16:80/",
    "urn:oasis:names:specification:docbook:dtd:xml:4.1.2",
    "https://example.com/search?q=uri+parser&lang=en&page=2&sort=desc&filter=a%2Cb%2Cc",
    "//cdn.example.net/static/js/app.min.js?v=20261219",
    "../../relative/path/./to/../file.txt?k=v",
    "https://example.com:/empty-port/%e2%82%ac?%F0%9F%98%80",
    "file:///usr/local/etc/php85/php.ini",
};
#define NURIS (sizeof(uris) / sizeof(uris[0]))

static const char *refs[] = {
    "g:h", "g", "./g", "g/", "/g", "//g", "?y", "g?y", "#s", "g#s", "g?y#s", ";x", "g;x",
    "g;x?y#s", "", ".", "./", "..", "../", "../g", "../..", "../../", "../../g",
};
#define NREFS (sizeof(refs) / sizeof(refs[0]))

static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec / 1e9;
}

static unsigned long total;

static void tostr(const UriUriA *u) {
    int need = 0, wrote = 0;
    char buf[1024];
    if (uriToStringCharsRequiredA(u, &need) != URI_SUCCESS || need + 1 > (int)sizeof(buf)) {
        fprintf(stderr, "ToStringCharsRequired failed\n");
        exit(1);
    }
    if (uriToStringA(buf, u, need + 1, &wrote) != URI_SUCCESS) {
        fprintf(stderr, "ToString failed\n");
        exit(1);
    }
    total += (unsigned long)wrote;
}

static void parse(UriUriA *u, const char *s) {
    const char *err = NULL;
    if (uriParseSingleUriExMmA(u, s, s + strlen(s), &err, NULL) != URI_SUCCESS) {
        fprintf(stderr, "parse failed: %s\n", s);
        exit(1);
    }
}

int main(int argc, char **argv) {
    long n = argc > 1 ? atol(argv[1]) : 1;
    long i;
    size_t k;
    double t;

    /* parse */
    t = now();
    for (i = 0; i < 320000 * n; i++) {
        for (k = 0; k < NURIS; k++) {
            UriUriA u;
            parse(&u, uris[k]);
            total += (unsigned long)(u.hostText.afterLast - u.hostText.first);
            uriFreeUriMembersMmA(&u, NULL);
        }
    }
    printf("parse %.4f\n", now() - t);

    /* normalize: copy, normalize every component, the string */
    t = now();
    for (i = 0; i < 120000 * n; i++) {
        for (k = 0; k < NURIS; k++) {
            UriUriA u, c;
            parse(&u, uris[k]);
            if (uriCopyUriMmA(&c, &u, NULL) != URI_SUCCESS ||
                uriNormalizeSyntaxExMmA(&c, (unsigned int)-1, NULL) != URI_SUCCESS) {
                fprintf(stderr, "normalize failed: %s\n", uris[k]);
                return 1;
            }
            tostr(&c);
            uriFreeUriMembersMmA(&c, NULL);
            uriFreeUriMembersMmA(&u, NULL);
        }
    }
    printf("normalize %.4f\n", now() - t);

    /* resolve: RFC 3986 5.4 against its base */
    {
        UriUriA base;
        parse(&base, "http://a/b/c/d;p?q");
        t = now();
        for (i = 0; i < 200000 * n; i++) {
            for (k = 0; k < NREFS; k++) {
                UriUriA r, a;
                parse(&r, refs[k]);
                if (uriAddBaseUriExMmA(&a, &r, &base, URI_RESOLVE_STRICTLY, NULL) != URI_SUCCESS) {
                    fprintf(stderr, "resolve failed: %s\n", refs[k]);
                    return 1;
                }
                tostr(&a);
                uriFreeUriMembersMmA(&a, NULL);
                uriFreeUriMembersMmA(&r, NULL);
            }
        }
        printf("resolve %.4f\n", now() - t);
        uriFreeUriMembersMmA(&base, NULL);
    }

    /* query: dissect and compose */
    {
        static const char q[] = "a=1&b=two&c=%41%42%43&d=&e&f=x+y+z&g=%E2%82%AC&h=1&i=2&j=3&k=4&l=5"
            "&m=a%2Fb&n=c%3Dd&o=e%26f&p=long+value+with+several+words&q=q&r=r&s=s&t=t&u=u&v=v&w=w&x=x";
        t = now();
        for (i = 0; i < 400000 * n; i++) {
            UriQueryListA *list = NULL;
            int count = 0;
            char *back = NULL;
            if (uriDissectQueryMallocA(&list, &count, q, q + sizeof(q) - 1) != URI_SUCCESS ||
                uriComposeQueryMallocA(&back, list) != URI_SUCCESS) {
                fprintf(stderr, "query failed\n");
                return 1;
            }
            total += strlen(back) + (unsigned long)count;
            free(back);
            uriFreeQueryListA(list);
        }
        printf("query %.4f\n", now() - t);
    }

    /* escape: 2 KB of mixed text and back */
    {
        static const char mix[] = "abc DEF/?#[]@!$&'()*+,;=%-._~\xe2\x82\xac\n019";
        char in[2049], out[6 * 2048 + 1];
        for (k = 0; k < 2048; k++)
            in[k] = mix[k % (sizeof(mix) - 1)];
        in[2048] = 0;
        t = now();
        for (i = 0; i < 40000 * n; i++) {
            char *end = uriEscapeA(in, out, URI_TRUE, URI_TRUE);
            total += (unsigned long)(end - out);
            uriUnescapeInPlaceA(out);
            total += strlen(out);
        }
        printf("escape %.4f\n", now() - t);
    }
    fprintf(stderr, "sum %lu\n", total);
    return 0;
}
