# From the FreeBSD ports (net-mgmt/nagios-plugins/files at f8c5246e, made for 2.4.4), as it is: patch --dry-run -F0 on 2.5 at its lines (no fuzz, no offset). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
--- lib/utils_base.c.orig	2023-01-13 16:19:35 UTC
+++ lib/utils_base.c
@@ -88,7 +88,9 @@ die (int result, const char *fmt, ...)
 {
 	va_list ap;
 	va_start (ap, fmt);
-	vprintf (fmt, ap);
+	if (fmt != NULL) {
+		vprintf (fmt, ap);
+	}
 	va_end (ap);
 	if(this_nagios_plugin) {
 		np_cleanup();
