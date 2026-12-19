# From the FreeBSD ports (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
# Made again on the source of php-8.6.1-fbsd-261219-0d720c4c (the line numbers of 8.6; the same change), so that patch -F0 applies it with no offset.
--- zlib.c.orig	2023-06-06 15:54:29 UTC
+++ zlib.c
@@ -1459,6 +1459,7 @@
 /* {{{ PHP_RINIT_FUNCTION */
 static PHP_RINIT_FUNCTION(zlib)
 {
+	ZLIBG(output_compression) = 0;
 	ZLIBG(compression_coding) = 0;
 	if (!ZLIBG(handler_registered)) {
 		ZLIBG(output_compression) = ZLIBG(output_compression_default);
