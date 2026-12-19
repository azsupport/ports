# From the FreeBSD ports (net/uriparser, freebsd-ports a88ed001). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
reallocarray(3) visible to src/UriMemory.c: when CMake has found it (HAVE_REALLOCARRAY, a check
that compiles without the macros below), UriMemory.c asks for POSIX 2024 (_XOPEN_SOURCE 800,
_POSIX_C_SOURCE 202405L) for glibc and Illumos, and the stdlib.h of FreeBSD 15.1 declares
reallocarray() only when __BSD_VISIBLE, which sys/_visible.h leaves undefined (0) under
_POSIX_C_SOURCE: an implicit declaration, an error of clang 16 and later and of GCC 14 and
later. __BSD_VISIBLE 1 before stdlib.h, as the official port has it (its patch of
27.04.2026, made on an earlier release: an offset of 7 lines on 1.0.3, made again here on
1.0.3 with the same lines). Upstream master f52d237 (06.12.2026) has not changed this.

--- src/UriMemory.c.orig
+++ src/UriMemory.c
@@ -73,6 +73,10 @@
 #  endif
 #endif
 
+/* Ensure BSD extensions like reallocarray are visible */
+#define __BSD_VISIBLE 1
+#define _DEFAULT_SOURCE 1
+
 #include <errno.h>
 #include <stdlib.h>
 
