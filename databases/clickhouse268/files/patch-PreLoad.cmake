# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)
From the official FreeBSD port databases/clickhouse (freebsd-ports a88ed00142f3, files/patch-PreLoad.cmake), made
again on v26.8.69.10-lts, where its second hunk no longer applies: the check of CFLAGS, CXXFLAGS and LDFLAGS
on Linux only, so that the flags of the ports tree (USES=cmake) reach the build; uname before it. Checked with
patch -F0 on v26.8.70.13-lts: applies, no offset.

--- PreLoad.cmake.orig
+++ PreLoad.cmake
@@ -15,12 +15,22 @@
     endif ()
 endif()
 
+# Default toolchain - this is needed to avoid dependency on OS files.
+execute_process(COMMAND uname -s
+    OUTPUT_VARIABLE OS
+    COMMAND_ERROR_IS_FATAL ANY
+)
+execute_process(COMMAND uname -m
+    OUTPUT_VARIABLE ARCH
+    COMMAND_ERROR_IS_FATAL ANY
+)
+
 # Check if environment is polluted.
-if (NOT "$ENV{CFLAGS}" STREQUAL ""
+if ((OS MATCHES "Linux") AND (NOT "$ENV{CFLAGS}" STREQUAL ""
     OR NOT "$ENV{CXXFLAGS}" STREQUAL ""
     OR NOT "$ENV{LDFLAGS}" STREQUAL ""
     OR CMAKE_C_FLAGS OR CMAKE_CXX_FLAGS OR CMAKE_EXE_LINKER_FLAGS OR CMAKE_MODULE_LINKER_FLAGS
-    OR CMAKE_C_FLAGS_INIT OR CMAKE_CXX_FLAGS_INIT OR CMAKE_EXE_LINKER_FLAGS_INIT OR CMAKE_MODULE_LINKER_FLAGS_INIT)
+    OR CMAKE_C_FLAGS_INIT OR CMAKE_CXX_FLAGS_INIT OR CMAKE_EXE_LINKER_FLAGS_INIT OR CMAKE_MODULE_LINKER_FLAGS_INIT))
 
     # if $ENV
     message("CFLAGS: $ENV{CFLAGS}")
@@ -50,16 +60,6 @@
         Note: if you don't like this behavior, you can manually edit the cmake files, but please don't complain to developers.")
 endif()
 
-# Default toolchain - this is needed to avoid dependency on OS files.
-execute_process(COMMAND uname -s
-    OUTPUT_VARIABLE OS
-    COMMAND_ERROR_IS_FATAL ANY
-)
-execute_process(COMMAND uname -m
-    OUTPUT_VARIABLE ARCH
-    COMMAND_ERROR_IS_FATAL ANY
-)
-
 # We already prefer clang
 # But note, that you still may change the compiler with -DCMAKE_C_COMPILER/-DCMAKE_CXX_COMPILER.
 if ("$ENV{CC}" STREQUAL ""
