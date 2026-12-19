# From the FreeBSD ports (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
Made again on r8.0.40 here: the hunks of the official port (8.0.38) at the lines of r8.0.40, where
they applied with an offset; the changes as they were (patch -F0 --dry-run on r8.0.40: clean, no
offset).
--- bazel/platforms/normalize.bzl.orig	2026-08-11 19:14:56 UTC
+++ bazel/platforms/normalize.bzl
@@ -20,4 +20,5 @@ OS_TO_PLATFORM_MAP = {
     "macos": "@platforms//os:osx",
     "linux": "@platforms//os:linux",
     "windows": "@platforms//os:windows",
+    "freebsd": "@platforms//os:freebsd",
 }
