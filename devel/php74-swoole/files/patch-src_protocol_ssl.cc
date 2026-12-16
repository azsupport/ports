# From upstream swoole 6.1.0 (its commits 2d9c878f and d7d7abd9), their part for 4.8.13. Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
Description: Next Protocol Negotiation cut out (aZ, 12.12.2026 22:48: «а зачем обработчик если можно вырезать зависимость от npn?»). security/openssl of this tree is built without NPN (no-nextprotoneg), and swoole 4.8.13 did not compile with it: its guard of NPN also held the protocol strings HTTP2_H2_ALPN and HTTP1_NPN and the ALPN callback ssl_alpn_advertised(), which SSLContext::create() takes outside of it. Gone: the code of NPN (ssl_select_proto(), ssl_select_h2(), ssl_select_next_proto_cb() and its SSL_CTX_set_next_proto_select_cb(), which passed nullptr for the context the callback reads) and its guard; the strings and the ALPN callback stay, outside any guard, as in swoole 6.1: it builds with any OpenSSL, with NPN or without, and ALPN (HTTP/2 of the server) is as before. With it, from the next commit of upstream: the length of the ALPN list of a client of HTTP/1.1, sizeof(HTTP2_H2_ALPN HTTP1_NPN) - 1 (12 bytes) for "\x08http/1.1" (9): OpenSSL 3 refused that list (SSL_CTX_set_alpn_protos() returned 1, which the check < 0 missed), so such a client offered no ALPN.
Origin: upstream, the part of NPN of https://github.com/swoole/swoole-src/commit/2d9c878fc5c836645b31f99b03dbc40c054e5835 (17.05.2025, pull request 5774, in swoole 6.1.0; the whole commit, 33 files, does not apply to 4.8.13), and the length of the ALPN list of https://github.com/swoole/swoole-src/commit/d7d7abd9a1e64a92bd5291bc7bfa76032ece33ac (18.05.2025, pull request 5775)

--- src/protocol/ssl.cc
+++ src/protocol/ssl.cc
@@ -218,30 +218,11 @@
 
 namespace swoole {
 
-#ifndef OPENSSL_NO_NEXTPROTONEG
-
 #define HTTP2_H2_ALPN "\x02h2"
 #define HTTP2_H2_16_ALPN "\x05h2-16"
 #define HTTP2_H2_14_ALPN "\x05h2-14"
 #define HTTP1_NPN "\x08http/1.1"
 
-static bool ssl_select_proto(const uchar **out, uchar *outlen, const uchar *in, uint inlen, const std::string &key) {
-    for (auto p = in, end = in + inlen; p + key.size() <= end; p += *p + 1) {
-        if (std::equal(std::begin(key), std::end(key), p)) {
-            *out = p + 1;
-            *outlen = *p;
-            return true;
-        }
-    }
-    return false;
-}
-
-static bool ssl_select_h2(const uchar **out, uchar *outlen, const uchar *in, uint inlen) {
-    return ssl_select_proto(out, outlen, in, inlen, HTTP2_H2_ALPN) ||
-           ssl_select_proto(out, outlen, in, inlen, HTTP2_H2_16_ALPN) ||
-           ssl_select_proto(out, outlen, in, inlen, HTTP2_H2_14_ALPN);
-}
-
 #ifdef TLSEXT_TYPE_application_layer_protocol_negotiation
 static int ssl_alpn_advertised(SSL *ssl, const uchar **out, uchar *outlen, const uchar *in, uint32_t inlen, void *arg) {
     unsigned int protos_len;
@@ -264,26 +245,6 @@
 }
 #endif
 
-static int ssl_select_next_proto_cb(SSL *ssl, uchar **out, uchar *outlen, const uchar *in, uint inlen, void *arg) {
-#ifdef SW_LOG_TRACE_OPEN
-    std::string info("[NPN] server offers:\n");
-    for (unsigned int i = 0; i < inlen; i += in[i] + 1) {
-        info += "        * " + std::string(reinterpret_cast<const char *>(&in[i + 1]), in[i]);
-    }
-    swoole_trace_log(SW_TRACE_HTTP2, "[NPN] server offers: %s", info.c_str());
-#endif
-    SSLContext *ctx = (SSLContext *) arg;
-    if (ctx->http_v2 && !ssl_select_h2(const_cast<const unsigned char **>(out), outlen, in, inlen)) {
-        swoole_warning("HTTP/2 protocol was not selected, expects [h2]");
-        return SSL_TLSEXT_ERR_NOACK;
-    } else if (ctx->http) {
-        *out = (uchar *) HTTP1_NPN;
-        *outlen = sizeof(HTTP1_NPN) - 1;
-    }
-    return SSL_TLSEXT_ERR_OK;
-}
-#endif
-
 static int ssl_passwd_callback(char *buf, int num, int verify, void *data) {
     SSLContext *ctx = (SSLContext *) data;
     if (!ctx->passphrase.empty()) {
@@ -490,11 +451,8 @@
             protos_len = sizeof(HTTP2_H2_ALPN HTTP1_NPN) - 1;
         } else {
             protos = HTTP1_NPN;
-            protos_len = sizeof(HTTP2_H2_ALPN HTTP1_NPN) - 1;
+            protos_len = sizeof(HTTP1_NPN) - 1;
         }
-#ifndef OPENSSL_NO_NEXTPROTONEG
-        SSL_CTX_set_next_proto_select_cb(context, ssl_select_next_proto_cb, nullptr);
-#endif
         if (SSL_CTX_set_alpn_protos(context, (const uchar *) protos, protos_len) < 0) {
             return false;
         }
