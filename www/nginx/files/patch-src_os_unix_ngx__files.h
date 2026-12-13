# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
The log files of nginx 0640, not 0644 (aZ: «давай 640 и дефолтная дира
/var/log/nginx c 750»): the rc.d script starts nginx with umask 027, but ngx_daemon()
sets umask 0 when nginx detaches, so the files nginx creates after that came 0644: the
logs reopened on USR1 (a rotation that does not make the new file beforehand: mv,
newsyslog with N or without a file, logrotate with nocreate), the logs of a server
added on HUP, the logs with variables in their names that the workers open.
NGX_FILE_LOG_ACCESS (0640) is used for the log files only (with
patch-src_core_ngx__cycle.c, patch-src_core_ngx__log.c and
patch-src_core_ngx__open__file__cache.c); the pid file, the temporary and the cache
files keep their modes. A file that is there keeps its mode (open with O_CREAT).

--- src/os/unix/ngx_files.h.orig
+++ src/os/unix/ngx_files.h
@@ -104,6 +104,7 @@
 
 #define NGX_FILE_DEFAULT_ACCESS  0644
 #define NGX_FILE_OWNER_ACCESS    0600
+#define NGX_FILE_LOG_ACCESS      0640
 
 
 #define ngx_close_file           close
