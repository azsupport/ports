# From the FreeBSD ports (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
--- src/gd_png.c.orig	2026-10-07 00:18:15 UTC
+++ src/gd_png.c
@@ -457,6 +457,14 @@ BGD_DECLARE(gdImagePtr) gdImageCreateFro
 
     png_get_IHDR(png_ptr, info_ptr, &width, &height, &bit_depth, &color_type, &interlace_type, NULL,
                  NULL);
+
+    if (overflow2(sizeof(int), width)) {
+        goto error;
+    }
+    if (overflow2(sizeof(int) * width, height)) {
+        goto error;
+    }
+
     if ((color_type == PNG_COLOR_TYPE_RGB) || (color_type == PNG_COLOR_TYPE_RGB_ALPHA) ||
         color_type == PNG_COLOR_TYPE_GRAY_ALPHA) {
         im = gdImageCreateTrueColor((int)width, (int)height);
