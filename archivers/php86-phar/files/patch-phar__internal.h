# From the FreeBSD ports (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
# Made again on the source of php-8.6.1-fbsd-261219-0d720c4c (the line numbers of 8.6; the same change), so that patch -F0 applies it with no offset.
--- phar_internal.h.orig	2025-08-19 05:47:26 UTC
+++ phar_internal.h
@@ -15,6 +15,9 @@
   +----------------------------------------------------------------------+
 */
 
+#ifndef PHAR_PHAR_INTERNAL_H
+#define PHAR_PHAR_INTERNAL_H
+
 #ifdef HAVE_CONFIG_H
 #include <config.h>
 #endif
@@ -518,3 +521,5 @@
 ZEND_ATTRIBUTE_NONNULL phar_path_check_result phar_path_check(char **p, size_t *len, const char **error);
 
 END_EXTERN_C()
+
+#endif /* PHAR_PHAR_INTERNAL_H */
