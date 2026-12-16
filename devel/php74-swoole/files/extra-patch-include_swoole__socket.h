# From the FreeBSD ports (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
--- include/swoole_socket.h.orig
+++ include/swoole_socket.h
@@ -17,6 +17,7 @@
 
 #pragma once
 
+#include <sys/types.h>
 #include <sys/socket.h>
 #include <sys/un.h>
 #include <sys/uio.h>
