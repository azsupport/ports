# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
ClickStack, the interface of HyperDX that ClickHouse serves at /clickstack (contrib/clickstack, HyperDX 2.28.0),
and the binary viewer at /binary off the interserver HTTP port: ClickStack bundles handlebars 4.7.9 (GHSA-p8wg-vrv2-v86f, GHSA-8r5x-fm3f-whwj, GHSA-xw65-4hp5-5hc7) and zod 3.25.76 (GHSA-mrhx-c7xc-m3w5), and no release of ClickStack or of ClickHouse 26.8 fixes them; the binary viewer loads Leaflet
from cdnjs.cloudflare.com into the browser. The user-facing HTTP and HTTPS ports keep both, closed there by the
rule of the sample config.xml (files/patch-programs_server_config.xml); the interserver port
(interserver_http_port, for the replicas) has the default handlers of addCommonDefaultHandlersFactory() whatever
http_handlers says, and no setting turns them off. Their registration moves to addDefaultHandlersFactory(), the
handlers of the user-facing ports alone, as upstream does with /webterminal; the other handlers of the
interserver port (/, /ping, /play, /dashboard and the rest, the interserver endpoints of the replication) stay
as upstream has them. Made on v26.8.70.13-lts: patch -F0 applies, no offset.

--- src/Server/HTTPHandlerFactory.cpp.orig
+++ src/Server/HTTPHandlerFactory.cpp
@@ -510,12 +510,6 @@
     factory.addPathToHints("/dashboard");
     factory.addHandler(dashboard_handler);
 
-    auto binary_handler = std::make_shared<HandlingRuleHTTPHandlerFactory<BinaryWebUIRequestHandler>>(server);
-    binary_handler->attachNonStrictPath("/binary");
-    binary_handler->allowGetAndHeadRequest();
-    factory.addPathToHints("/binary");
-    factory.addHandler(binary_handler);
-
     auto merges_handler = std::make_shared<HandlingRuleHTTPHandlerFactory<MergesWebUIRequestHandler>>(server);
     merges_handler->attachNonStrictPath("/merges");
     merges_handler->allowGetAndHeadRequest();
@@ -551,12 +545,6 @@
     js_handler->allowGetAndHeadRequest();
     factory.addHandler(js_handler);
 
-    auto clickstack_handler = std::make_shared<HandlingRuleHTTPHandlerFactory<ClickStackUIRequestHandler>>(server);
-    clickstack_handler->attachNonStrictPath("/clickstack");
-    clickstack_handler->allowGetAndHeadRequest();
-    factory.addPathToHints("/clickstack");
-    factory.addHandler(clickstack_handler);
-
 #if USE_SSL
     if (server.config().has("acme"))
     {
@@ -577,6 +565,21 @@
 {
     addCommonDefaultHandlersFactory(factory, server, config);
 
+    /// The binary viewer (it loads Leaflet from a CDN) and ClickStack (the HyperDX interface) on the
+    /// user-facing HTTP and HTTPS ports only, as `/webterminal` below: not on the interserver port,
+    /// which is for the replicas.
+    auto binary_handler = std::make_shared<HandlingRuleHTTPHandlerFactory<BinaryWebUIRequestHandler>>(server);
+    binary_handler->attachNonStrictPath("/binary");
+    binary_handler->allowGetAndHeadRequest();
+    factory.addPathToHints("/binary");
+    factory.addHandler(binary_handler);
+
+    auto clickstack_handler = std::make_shared<HandlingRuleHTTPHandlerFactory<ClickStackUIRequestHandler>>(server);
+    clickstack_handler->attachNonStrictPath("/clickstack");
+    clickstack_handler->allowGetAndHeadRequest();
+    factory.addPathToHints("/clickstack");
+    factory.addHandler(clickstack_handler);
+
     /// `/webterminal` is intentionally registered only on the user-facing HTTP
     /// port, never on the interserver port (which `createInterserverHTTPHandlerFactory`
     /// builds via `addCommonDefaultHandlersFactory`). The interserver port has a
