# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
--- lib/resty/http_connect.lua.orig
+++ lib/resty/http_connect.lua
@@ -18,7 +18,7 @@
 end, debug.traceback)
 
 if not openssl_available then
-  ngx_log(ngx_WARN, "failed to load module `resty.openssl.*`, \z
+  ngx_log(ngx_DEBUG, "failed to load module `resty.openssl.*`, \z
                      mTLS isn't supported without lua-resty-openssl:\n", res)
 end
 
@@ -202,7 +202,9 @@
             return nil, "failed to dup the ssl_client_cert: " .. err
         end
 
-        if #cert_chain < 1 then
+        -- count(), not #: the # of a table takes __len only in a LuaJIT built with
+        -- LUAJIT_ENABLE_LUA52COMPAT (the README of lua-resty-openssl), which ours is not
+        if cert_chain:count() < 1 then
             return nil, "no cert in ssl_client_cert"
         end
 
