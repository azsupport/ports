# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
The log files of nginx 0640: NGX_FILE_LOG_ACCESS of patch-src_os_unix_ngx__files.h.

--- src/core/ngx_open_file_cache.c.orig
+++ src/core/ngx_open_file_cache.c
@@ -879,7 +879,7 @@
     } else {
         fd = ngx_open_file_wrapper(name, of, NGX_FILE_APPEND,
                                    NGX_FILE_CREATE_OR_OPEN,
-                                   NGX_FILE_DEFAULT_ACCESS, log);
+                                   NGX_FILE_LOG_ACCESS, log);
     }
 
     if (fd == NGX_INVALID_FILE) {
