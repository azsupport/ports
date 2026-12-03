--- lib/resty/http_connect.lua.orig
+++ lib/resty/http_connect.lua
@@ -18,7 +18,7 @@
 end, debug.traceback)
 
 if not openssl_available then
-  ngx_log(ngx_WARN, "failed to load module `resty.openssl.*`, \z
+  ngx_log(ngx_DEBUG, "failed to load module `resty.openssl.*`, \z
                      mTLS isn't supported without lua-resty-openssl:\n", res)
 end
 
