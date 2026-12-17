# From the FreeBSD ports (net-mgmt/nagios-plugins/files at f8c5246e, made for 2.4.4), as it is: patch --dry-run -F0 on 2.5 at its lines (no fuzz, no offset). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
--- plugins/check_pgsql.c.orig	2019-12-04 21:53:08 UTC
+++ plugins/check_pgsql.c
@@ -36,6 +36,7 @@ const char *email = "devel@nagios-plugins.org";
 #include "utils.h"
 
 #include "netutils.h"
+#include "pg_config_manual.h"
 #include <libpq-fe.h>
 #include <pg_config_manual.h>
 
@@ -162,7 +163,7 @@ main (int argc, char **argv)
 	pgoptions = NULL;  /* special options to start up the backend server */
 	pgtty = NULL;      /* debugging tty for the backend server */
 
-	setlocale (LC_ALL, "");
+	setlocale (LC_ALL, ""); setlocale(LC_NUMERIC, "C");
 	bindtextdomain (PACKAGE, LOCALEDIR);
 	textdomain (PACKAGE);
 
