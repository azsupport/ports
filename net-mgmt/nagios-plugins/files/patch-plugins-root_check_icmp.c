# From the FreeBSD ports (net-mgmt/nagios-plugins/files at f8c5246e, made for 2.4.4), written again for 2.5 at its lines (patch --dry-run -F0 on 2.5: no fuzz, no offset). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
--- plugins-root/check_icmp.c.orig	2026-03-30 21:44:53 UTC
+++ plugins-root/check_icmp.c
@@ -795,7 +795,12 @@ int main(int argc, char **argv) {
   }
 
   if (icmp_sock) {
-    result = setsockopt(icmp_sock, SOL_IP, IP_TTL, &ttl, sizeof(ttl));
+    if (address_family == AF_INET) {
+      result = setsockopt(icmp_sock, SOL_IP, IP_TTL, &ttl, sizeof(ttl));
+    } else if (address_family == AF_INET6) {
+      int hoplimit = ttl;
+      result = setsockopt(icmp_sock, IPPROTO_IPV6, IPV6_UNICAST_HOPS, &hoplimit, sizeof(hoplimit));
+    }
     if (debug) {
       if (result == -1) {
         printf("setsockopt failed\n");
