# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
The AVX2 code of SIMD_avx2.cpp by the x86-64 level of the build, as SupportsAVX2() of
SIMD.cpp (files/extrapatch-src_third__party_mozjs_extract_mozglue_misc_SIMD.cpp): with
-march=x86-64-v3 (__AVX2__) the AVX2 memchr8, memchr16, memchr32 and memchr64 as before;
on x86-64-v2, which has no -mavx2 for SpiderMonkey any more
(files/patch-src_third__party_mozjs_BUILD.bazel), the stubs of the #else part, which
nothing calls (SupportsAVX2() is false), as the AVX2 intrinsics need -mavx2. Made on
r8.0.40 (patch -F0 --dry-run: clean, no offset).

--- src/third_party/mozjs/extract/mozglue/misc/SIMD_avx2.cpp.orig
+++ src/third_party/mozjs/extract/mozglue/misc/SIMD_avx2.cpp
@@ -11,7 +11,7 @@
 // Restricting to x86_64 simplifies things, and we're not particularly
 // worried about slightly degraded performance on 32 bit processors which
 // support AVX2, as this should be quite a minority.
-#if defined(MOZILLA_MAY_SUPPORT_AVX2) && defined(__x86_64__)
+#if defined(MOZILLA_MAY_SUPPORT_AVX2) && defined(__x86_64__) && defined(__AVX2__)
 
 #  include <cstring>
 #  include <immintrin.h>
