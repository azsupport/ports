# From the FreeBSD ports (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
Made again on r8.0.40 here: the patch of the official port (8.0.38) applied to r8.0.40 only with
fuzz (hunk 1 at line 103, hunk 5 at line 410); the same changes with the context of r8.0.40
(patch -F0 --dry-run on r8.0.40: clean, no offset).
--- bazel/install_rules/install_rules.bzl.orig
+++ bazel/install_rules/install_rules.bzl
@@ -104,7 +104,8 @@ def get_constraints(ctx):
     linux_constraint = ctx.attr._linux_constraint[platform_common.ConstraintValueInfo]
     macos_constraint = ctx.attr._macos_constraint[platform_common.ConstraintValueInfo]
     windows_constraint = ctx.attr._windows_constraint[platform_common.ConstraintValueInfo]
-    return linux_constraint, macos_constraint, windows_constraint
+    freebsd_constraint = ctx.attr._freebsd_constraint[platform_common.ConstraintValueInfo]
+    return linux_constraint, macos_constraint, windows_constraint, freebsd_constraint
 
 def is_binary_file(ctx, basename):
     """Check if file looks like a binary
@@ -116,8 +117,8 @@ def is_binary_file(ctx, basename):
     Returns:
         True if it looks like a binary, False otherwise
     """
-    linux_constraint, macos_constraint, windows_constraint = get_constraints(ctx)
-    if ctx.target_platform_has_constraint(linux_constraint):
+    linux_constraint, macos_constraint, windows_constraint, freebsd_constraint = get_constraints(ctx)
+    if ctx.target_platform_has_constraint(linux_constraint) or ctx.target_platform_has_constraint(freebsd_constraint):
         return not (basename.startswith("lib") or basename.startswith("mongo_crypt_v") or basename.startswith("stitch_support.so"))
     elif ctx.target_platform_has_constraint(macos_constraint):
         return not (basename.startswith("lib") or basename.startswith("mongo_crypt_v") or basename.startswith("stitch_support.dylib"))
@@ -137,8 +138,8 @@ def is_debug_file(ctx, basename):
     Returns:
         True if it looks like a debug file, False otherwise
     """
-    linux_constraint, macos_constraint, windows_constraint = get_constraints(ctx)
-    if ctx.target_platform_has_constraint(linux_constraint):
+    linux_constraint, macos_constraint, windows_constraint, freebsd_constraint = get_constraints(ctx)
+    if ctx.target_platform_has_constraint(linux_constraint) or ctx.target_platform_has_constraint(freebsd_constraint):
         return basename.endswith(".debug") or basename.endswith(".dwp")
     elif ctx.target_platform_has_constraint(macos_constraint):
         return basename.endswith(".dSYM")
@@ -175,7 +176,7 @@ def sort_file(ctx, file, install_dir, fi
         is_directory: determines if the file is a directory
 
     """
-    _, macos_constraint, _ = get_constraints(ctx)
+    _, macos_constraint, _, _ = get_constraints(ctx)
     basename = paths.basename(file)
     bin_install = install_dir + "/bin/" + basename
     if bin_install.endswith(".dwp"):
@@ -410,6 +411,7 @@ mongo_install_rule = rule(
         "_linux_constraint": attr.label(default = "@platforms//os:linux"),
         "_macos_constraint": attr.label(default = "@platforms//os:macos"),
         "_windows_constraint": attr.label(default = "@platforms//os:windows"),
+        "_freebsd_constraint": attr.label(default = "@platforms//os:freebsd"),
     },
     doc = "Install targets",
     toolchains = ["@bazel_tools//tools/python:toolchain_type"],
