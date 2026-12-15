# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)
The wddx serializer of ext/session registered and shown by phpinfo() also when session
is a shared module (COMPILE_DL_SESSION: the session of this tree is a port of its own).
The patch of the official port (2006), regenerated on PHP 5.6.40 of azsupport/php-src
(php-5.6.40-fbsd-261214-4b327540, 15.12.2026) without its first hunk: it added
#ifdef HAVE_CONFIG_H, #include "config.h" and #endif, which wddx.c has had since
(lines 21-23), and put a second copy of them after the first with fuzz 2.

--- wddx.c.orig
+++ wddx.c
@@ -257,7 +257,7 @@
 
 #include "ext/session/php_session.h"
 
-#if HAVE_PHP_SESSION && !defined(COMPILE_DL_SESSION)
+#if HAVE_PHP_SESSION
 /* {{{ PS_SERIALIZER_ENCODE_FUNC
  */
 PS_SERIALIZER_ENCODE_FUNC(wddx)
@@ -341,7 +341,7 @@
 {
 	le_wddx = zend_register_list_destructors_ex(release_wddx_packet_rsrc, NULL, "wddx", module_number);
 
-#if HAVE_PHP_SESSION && !defined(COMPILE_DL_SESSION)
+#if HAVE_PHP_SESSION
 	php_session_register_serializer("wddx",
 									PS_SERIALIZER_ENCODE_NAME(wddx),
 									PS_SERIALIZER_DECODE_NAME(wddx));
@@ -356,7 +356,7 @@
 PHP_MINFO_FUNCTION(wddx)
 {
 	php_info_print_table_start();
-#if HAVE_PHP_SESSION && !defined(COMPILE_DL_SESSION)
+#if HAVE_PHP_SESSION
 	php_info_print_table_header(2, "WDDX Support", "enabled" );
 	php_info_print_table_row(2, "WDDX Session Serializer", "enabled" );
 #else
