# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
lzma-sys 0.1.20, the liblzma of the build of Rust: clock_gettime(),
CLOCK_MONOTONIC and pthread_condattr_setclock() on FreeBSD too, as the
configure of xz finds them there. Its config.h sets _POSIX_C_SOURCE
199506L, with which <sys/time.h> of FreeBSD does not declare
gettimeofday(), the fallback of xz-5.2/src/common/mythread.h without
HAVE_CLOCK_GETTIME: clang 23 refuses the call to an undeclared function
(an error by default since clang 16; the clang of the base system keeps
it a warning, and the call went to an implicit declaration). All three
are visible with that _POSIX_C_SOURCE on FreeBSD: clock_gettime() and
CLOCK_MONOTONIC from 199309, pthread_condattr_setclock() always.

--- vendor/lzma-sys-0.1.20/config.h.orig
+++ vendor/lzma-sys-0.1.20/config.h
@@ -39,7 +39,11 @@
     #define MYTHREAD_POSIX 1
 #endif
 
-#if defined(__sun)
+#if defined(__sun) || defined(__FreeBSD__)
     #define HAVE_CLOCK_GETTIME 1
     #define HAVE_DECL_CLOCK_MONOTONIC 1
 #endif
+
+#if defined(__FreeBSD__)
+    #define HAVE_PTHREAD_CONDATTR_SETCLOCK 1
+#endif
