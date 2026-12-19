# From the FreeBSD ports (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
From the official FreeBSD port databases/clickhouse (freebsd-ports a88ed00142f3), as it is: no sbrk(2) in
jemalloc (files/patch-contrib_jemalloc-cmake_include_jemalloc_internal_jemalloc__preamble.h). Checked with
patch -F0 on the jemalloc of v26.8.69.10-lts and v26.8.70.13-lts (ClickHouse/jemalloc 9e5a679b18b9): applies,
no offset.

--- contrib/jemalloc/src/extent_dss.c.orig	2026-11-10 11:00:25 UTC
+++ contrib/jemalloc/src/extent_dss.c
@@ -37,7 +37,7 @@ extent_dss_sbrk(intptr_t increment) {

 static void *
 extent_dss_sbrk(intptr_t increment) {
-#ifdef JEMALLOC_DSS
+#if 0
	return sbrk(increment);
 #else
	not_implemented();
