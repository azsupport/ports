# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
ClickStack, the interface of HyperDX that ClickHouse serves at /clickstack (contrib/clickstack, HyperDX 2.28.0),
off the interserver HTTP port: it bundles handlebars 4.7.9 (GHSA-p8wg-vrv2-v86f, GHSA-8r5x-fm3f-whwj,
GHSA-xw65-4hp5-5hc7) and zod 3.25.76 (GHSA-mrhx-c7xc-m3w5), and no release of ClickStack or of ClickHouse 26.8
fixes them. The user-facing HTTP and HTTPS ports keep it, closed there by the rule of the sample config.xml
(files/patch-programs_server_config.xml); the interserver port (interserver_http_port, for the replicas) has the
default handlers of addCommonDefaultHandlersFactory() whatever http_handlers says, and no setting turns
ClickStack off. Its registration moves to addDefaultHandlersFactory(), the handlers of the user-facing ports
alone, as upstream does with /webterminal; the other handlers of the interserver port (/, /ping, /play,
/dashboard and the rest, the interserver endpoints of the replication) stay as upstream has them. Made on
v26.8.70.13-lts: patch -F0 applies, no offset.

--- src/Server/HTTPHandlerFactory.cpp.orig
+++ src/Server/HTTPHandlerFactory.cpp
@@ -551,12 +551,6 @@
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
@@ -577,6 +571,14 @@
 {
     addCommonDefaultHandlersFactory(factory, server, config);
 
+    /// ClickStack (the HyperDX interface) on the user-facing HTTP and HTTPS ports only, as
+    /// `/webterminal` below: not on the interserver port, which is for the replicas.
+    auto clickstack_handler = std::make_shared<HandlingRuleHTTPHandlerFactory<ClickStackUIRequestHandler>>(server);
+    clickstack_handler->attachNonStrictPath("/clickstack");
+    clickstack_handler->allowGetAndHeadRequest();
+    factory.addPathToHints("/clickstack");
+    factory.addHandler(clickstack_handler);
+
     /// `/webterminal` is intentionally registered only on the user-facing HTTP
     /// port, never on the interserver port (which `createInterserverHTTPHandlerFactory`
     /// builds via `addCommonDefaultHandlersFactory`). The interserver port has a
