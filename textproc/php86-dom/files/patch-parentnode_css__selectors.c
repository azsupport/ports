# From the FreeBSD ports (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
# Made again on the source of php-8.6.1-fbsd-261219-0d720c4c (the line numbers of 8.6; the same change), so that patch -F0 applies it with no offset.
--- parentnode/css_selectors.c.orig	2025-07-02 12:24:35 UTC
+++ parentnode/css_selectors.c
@@ -21,7 +21,7 @@
 #include "../php_dom.h"
 #include "../obj_map.h"
 
-#include "ext/lexbor/lexbor/css/parser.h"
+#include "lexbor/css/parser.h"
 #include "../lexbor/selectors-adapted/selectors.h"
 
 // TODO: optimization idea: cache the parsed selectors in an LRU fashion?
