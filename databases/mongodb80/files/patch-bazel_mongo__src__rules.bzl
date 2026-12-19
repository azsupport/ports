# From the FreeBSD ports (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
Made again on r8.0.40 here: the hunks of the official port (8.0.38) at the lines of r8.0.40, where
they applied with an offset; the changes as they were (patch -F0 --dry-run on r8.0.40: clean, no
offset).
--- bazel/mongo_src_rules.bzl.orig	2026-08-11 19:14:56 UTC
+++ bazel/mongo_src_rules.bzl
@@ -268,6 +268,9 @@ def force_includes_hdr(package_name, name):
             "//bazel/config:linux_ppc64le": ["//src/third_party/mozjs:platform/ppc64le/linux/build/js-config.h"],
             "//bazel/config:linux_s390x": ["//src/third_party/mozjs:platform/s390x/linux/build/js-config.h"],
             "//bazel/config:linux_x86_64": ["//src/third_party/mozjs:platform/x86_64/linux/build/js-config.h"],
+            "//bazel/config:freebsd_aarch64": ["//src/third_party/mozjs:platform/aarch64/freebsd/build/js-config.h"],
+            "//bazel/config:freebsd_ppc64le": ["//src/third_party/mozjs:platform/ppc64le/freebsd/build/js-config.h"],
+            "//bazel/config:freebsd_x86_64": ["//src/third_party/mozjs:platform/x86_64/freebsd/build/js-config.h"],
             "//bazel/config:macos_aarch64": ["//src/third_party/mozjs:platform/aarch64/macOS/build/js-config.h"],
             "//bazel/config:macos_x86_64": ["//src/third_party/mozjs:platform/x86_64/macOS/build/js-config.h"],
             "//bazel/config:windows_x86_64": ["//src/third_party/mozjs:/platform/x86_64/windows/build/js-config.h"],
@@ -473,6 +476,9 @@ def mongo_cc_shared_library(
         "//bazel/config:linux_ppc64le": linux_rpath_flags,
         "//bazel/config:linux_s390x": linux_rpath_flags,
         "//bazel/config:linux_x86_64": linux_rpath_flags,
+        "//bazel/config:freebsd_aarch64": linux_rpath_flags,
+        "//bazel/config:freebsd_ppc64le": linux_rpath_flags,
+        "//bazel/config:freebsd_x86_64": linux_rpath_flags,
         "//bazel/config:macos_aarch64": macos_rpath_flags,
         "//bazel/config:macos_x86_64": macos_rpath_flags,
         "//bazel/config:windows_x86_64": [],
@@ -716,6 +722,9 @@ def mongo_cc_binary(
         "//bazel/config:linux_ppc64le": linux_rpath_flags,
         "//bazel/config:linux_s390x": linux_rpath_flags,
         "//bazel/config:linux_x86_64": linux_rpath_flags,
+        "//bazel/config:freebsd_aarch64": linux_rpath_flags,
+        "//bazel/config:freebsd_ppc64le": linux_rpath_flags,
+        "//bazel/config:freebsd_x86_64": linux_rpath_flags,
         "//bazel/config:macos_aarch64": macos_rpath_flags,
         "//bazel/config:macos_x86_64": macos_rpath_flags,
         "//bazel/config:windows_x86_64": [],
