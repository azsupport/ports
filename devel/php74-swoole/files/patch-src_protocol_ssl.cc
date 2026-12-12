# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
Description: Build with an OpenSSL without Next Protocol Negotiation (OPENSSL_NO_NEXTPROTONEG: no-nextprotoneg of security/openssl of this tree; aZ, 12.12.2026 20:16): the guard of NPN also held the protocol strings HTTP2_H2_ALPN and HTTP1_NPN and the ALPN callback ssl_alpn_advertised(), which SSLContext::create() takes outside of it, so swoole did not compile without NPN. The guard now holds the code of NPN alone (ssl_select_proto(), ssl_select_h2(), ssl_select_next_proto_cb()); with NPN the code is the same as before. Swoole 6.1 and later have no NPN (src/protocol/ssl.cc of v6.1.14).
Origin: azsupport

--- src/protocol/ssl.cc
+++ src/protocol/ssl.cc
@@ -218,13 +218,12 @@
 
 namespace swoole {
 
-#ifndef OPENSSL_NO_NEXTPROTONEG
-
 #define HTTP2_H2_ALPN "\x02h2"
 #define HTTP2_H2_16_ALPN "\x05h2-16"
 #define HTTP2_H2_14_ALPN "\x05h2-14"
 #define HTTP1_NPN "\x08http/1.1"
 
+#ifndef OPENSSL_NO_NEXTPROTONEG
 static bool ssl_select_proto(const uchar **out, uchar *outlen, const uchar *in, uint inlen, const std::string &key) {
     for (auto p = in, end = in + inlen; p + key.size() <= end; p += *p + 1) {
         if (std::equal(std::begin(key), std::end(key), p)) {
@@ -241,6 +240,7 @@
            ssl_select_proto(out, outlen, in, inlen, HTTP2_H2_16_ALPN) ||
            ssl_select_proto(out, outlen, in, inlen, HTTP2_H2_14_ALPN);
 }
+#endif
 
 #ifdef TLSEXT_TYPE_application_layer_protocol_negotiation
 static int ssl_alpn_advertised(SSL *ssl, const uchar **out, uchar *outlen, const uchar *in, uint32_t inlen, void *arg) {
@@ -264,6 +264,7 @@
 }
 #endif
 
+#ifndef OPENSSL_NO_NEXTPROTONEG
 static int ssl_select_next_proto_cb(SSL *ssl, uchar **out, uchar *outlen, const uchar *in, uint inlen, void *arg) {
 #ifdef SW_LOG_TRACE_OPEN
     std::string info("[NPN] server offers:\n");
