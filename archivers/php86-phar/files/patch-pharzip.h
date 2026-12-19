# From the FreeBSD ports (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
# Made again on the source of php-8.6.1-fbsd-261219-0d720c4c (the line numbers of 8.6; the same change), so that patch -F0 applies it with no offset.
--- pharzip.h.orig	2025-08-19 05:41:37 UTC
+++ pharzip.h
@@ -15,6 +15,10 @@
   +----------------------------------------------------------------------+
 */
 
+/* Add missing include guard to avoid multiple inclusion */
+#ifndef PHAR_PHARZIP_H
+#define PHAR_PHARZIP_H
+
 typedef struct _phar_zip_file_header {
 	char signature[4];       /* local file header signature     4 bytes  (0x04034b50) */
 	char zipversion[2];      /* version needed to extract       2 bytes */
@@ -236,3 +240,5 @@
 	char comment_len[2];      /* .ZIP file comment length        2 bytes */
 /* .ZIP file comment       (variable size) */
 } phar_zip_dir_end;
+
+#endif /* PHAR_PHARZIP_H */
