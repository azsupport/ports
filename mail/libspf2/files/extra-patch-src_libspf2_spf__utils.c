# From NetBSD pkgsrc. Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
Description: spf_utils.c calls memset() with <string.h> only through <memory.h> under
 HAVE_MEMORY_H, which a configure of autoconf 2.70 and later no longer defines; with
 USES=autoreconf the call is an implicit declaration, an error of clang 16 and later
 (the check of azsupport/ports 49851811406, 16.12.2026: spf_utils.c:207 with clang23).
 The other files of libspf2 take <string.h> under HAVE_STRING_H already.
Origin: NetBSD pkgsrc, https://github.com/NetBSD/pkgsrc/blob/d3bd89ac6c2efad8449f12fc5d83f83cb81ad12d/mail/libspf2/patches/patch-src_libspf2_spf__utils.c
 (rev. 1.1, 02.06.2023); Alpine carries the same (main/libspf2 implicit.patch).
Upstream: not in shevek/libspf2 (d14abff, its last commit).

--- src/libspf2/spf_utils.c.orig
+++ src/libspf2/spf_utils.c
@@ -25,6 +25,10 @@
 #include <memory.h>
 #endif
 
+#ifdef HAVE_STRING_H
+#include <string.h>
+#endif
+
 
 
 #include "spf.h"
