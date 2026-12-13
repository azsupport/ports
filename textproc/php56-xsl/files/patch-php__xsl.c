# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)
--- php_xsl.c.orig
+++ php_xsl.c
@@ -274,8 +274,6 @@
 	xsltUnregisterExtModuleFunction ((const xmlChar *) "function",
 				   (const xmlChar *) "http://php.net/xsl");
 
-	xsltCleanupGlobals();
-
 	UNREGISTER_INI_ENTRIES();
 
 	return SUCCESS;
