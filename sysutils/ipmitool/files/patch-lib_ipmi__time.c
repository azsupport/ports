# From the FreeBSD ports (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
--- lib/ipmi_time.c.orig	2024-09-19 15:25:36 UTC
+++ lib/ipmi_time.c
@@ -105,7 +105,6 @@ ipmi_strftime(char *s, size_t max, const char *format,
 		 * the timezone offset.
 		 */
 		gmtime_r(&stamp, &tm);
-		daylight = -1;
 	} else {
 		/*
 		 * The user wants the time reported in local time zone.
