# From the FreeBSD ports (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
From the official FreeBSD port databases/clickhouse (freebsd-ports a88ed00142f3), as it is: jemalloc gets no
memory by sbrk(2) (the data segment, DSS), mmap(2) only, as in the official build of ClickHouse on FreeBSD; with
files/patch-contrib_jemalloc_src_extent__dss.c. Checked with patch -F0 on v26.8.69.10-lts and v26.8.70.13-lts:
applies, no offset.

--- contrib/jemalloc-cmake/include/jemalloc/internal/jemalloc_preamble.h.orig	2026-11-10 11:06:33 UTC
+++ contrib/jemalloc-cmake/include/jemalloc/internal/jemalloc_preamble.h
@@ -65,7 +65,7 @@ static const bool have_dss =
 #endif
     ;
 static const bool have_dss =
-#ifdef JEMALLOC_DSS
+#if 0
     true
 #else
     false
