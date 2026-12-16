# From the FreeBSD ports (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
--- src/gdtest.c.orig	2026-10-07 00:18:15 UTC
+++ src/gdtest.c
@@ -29,6 +29,8 @@ int main(int argc, char **argv)
     gdSink imgsnk;
     int foreground;
     int i;
+    gdIOCtx *ctx;
+
     if (argc != 2) {
         fprintf(stderr, "Usage: gdtest filename.png\n");
         exit(1);
@@ -58,6 +60,36 @@ int main(int argc, char **argv)
     CompareImages("Initial Versions", ref, im);
 
     /* */
+    /* Send to GIF File then Ptr */
+    /* */
+    sprintf(of, "%s.gif", argv[1]);
+    out = fopen(of, "wb");
+    gdImageGif(im, out);
+    fclose(out);
+
+    in = fopen(of, "rb");
+    if (!in) {
+        fprintf(stderr, "GIF Output file does not exist!\n");
+        exit(1);
+    }
+    im2 = gdImageCreateFromGif(in);
+    fclose(in);
+
+    CompareImages("GD->GIF File->GD", ref, im2);
+
+    unlink(of);
+    gdImageDestroy(im2);
+
+    iptr = gdImageGifPtr(im, &sz);
+    ctx = gdNewDynamicCtx(sz, iptr);
+    im2 = gdImageCreateFromGifCtx(ctx);
+
+    CompareImages("GD->GIF ptr->GD", ref, im2);
+
+    gdImageDestroy(im2);
+    ctx->gd_free(ctx);
+
+    /* */
     /* Send to PNG File then Ptr */
     /* */
     sprintf(of, "%s.png", argv[1]);
@@ -306,6 +338,10 @@ int main(int argc, char **argv)
     printf("[Merged Image has %d colours]\n", im2->colorsTotal);
     CompareImages("Merged (gdtest.png, gdtest_merge.png)", im2, im3);
 
+    out = fopen("test/gdtest_merge_out.png", "wb");
+    gdImagePng(im2, out);
+    fclose(out);
+
     gdImageDestroy(im2);
     gdImageDestroy(im3);
 
