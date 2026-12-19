# From the FreeBSD ports (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
# Made again on the source of php-8.6.1-fbsd-261219-0d720c4c (the line numbers of 8.6; the same change), so that patch -F0 applies it with no offset.
--- compat.c.orig	2023-06-06 15:54:29 UTC
+++ compat.c
@@ -12,6 +12,10 @@
    +----------------------------------------------------------------------+
  */
 
+#ifdef HAVE_CONFIG_H
+#include "config.h"
+#endif
+
 #include "php.h"
 #if defined(HAVE_LIBXML) && (defined(HAVE_XML) || defined(HAVE_XMLRPC)) && !defined(HAVE_LIBEXPAT)
 #include "expat_compat.h"
