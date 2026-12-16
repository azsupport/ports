# From upstream nagios-plugins 1cd36cf77c23 and 532838ca81c9 (17.04.2023, in 2.4.5 and later releases). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
check_dns -q puts "-querytype=" and the type into query_type[16]: a type of five letters, CNAME,
is 17 bytes with its NUL, one past the array (strcpy and strcat of process_arguments); with
_FORTIFY_SOURCE=2 of our builds the plugin aborts ("buffer overflow detected"), without it the NUL
falls on the variable after it. Upstream made the array 17, then 32 bytes.

--- plugins/check_dns.c.orig
+++ plugins/check_dns.c
@@ -60,7 +60,7 @@
 char dns_server[ADDRESS_LENGTH] = "";
 char tmp_dns_server[ADDRESS_LENGTH] = "";
 char ptr_server[ADDRESS_LENGTH] = "";
-char query_type[16] = "";
+char query_type[32] = "";
 int query_set = FALSE;
 int verbose = FALSE;
 char **expected_address = NULL;
