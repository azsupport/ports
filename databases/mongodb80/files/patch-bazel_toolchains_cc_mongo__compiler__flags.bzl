# From the FreeBSD ports (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
Made again on r8.0.40 here: the patch of the official port (8.0.38) applied to r8.0.40 only with
fuzz (hunk 1 at line 77); the same changes with the context of r8.0.40 (patch -F0 --dry-run on
r8.0.40: clean, no offset).
--- bazel/toolchains/cc/mongo_compiler_flags.bzl.orig
+++ bazel/toolchains/cc/mongo_compiler_flags.bzl
@@ -78,8 +78,17 @@ def package_specific_linkflag(package_na
 
 MONGO_GLOBAL_COPTS = MONGO_LINUX_CC_COPTS + MONGO_WIN_CC_COPTS
 
+def freebsd_cxx_standard_copt(package_name):
+    if package_name.startswith("src/mongo"):
+        return select({
+            "@platforms//os:freebsd": ["-std=c++20"],
+            "//conditions:default": [],
+        })
+    return []
+
 def get_copts(name, package_name, copts = [], skip_windows_crt_flags = False):
     copts = MONGO_GLOBAL_COPTS + \
+            freebsd_cxx_standard_copt(package_name) + \
             package_specific_copt(package_name) + \
             copts + \
             force_includes_copt(package_name, name)
