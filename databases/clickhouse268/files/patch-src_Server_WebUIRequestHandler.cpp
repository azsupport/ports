# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
The pages /play and /jemalloc take uPlot from the file the server embeds (/js/uplot.js), not from
cdn.jsdelivr.net, as upstream does for /dashboard and /docs: so the browser that opens a page of the server
loads nothing from other hosts. /js/uplot.js is uPlot 1.6.21, the same bytes as the uPlot.iife.min.js of the
CDN (sha384 TwdJPnTsKP6pnvFZZKda0WJCXpjcHCa7MYHmjrYDu6rsEsb/UnFdoL0phS5ODqTA, the integrity play.html gives
for it, which so holds). The HTML files keep the links of the CDN, for a page opened as a local file against
a server. With files/patch-programs_server_jemalloc.html. Made on v26.8.70.13-lts: patch -F0 applies, no offset.

--- src/Server/WebUIRequestHandler.cpp.orig
+++ src/Server/WebUIRequestHandler.cpp
@@ -111,7 +111,15 @@
 
 void PlayWebUIRequestHandler::handleRequest(HTTPServerRequest & request, HTTPServerResponse & response, const ProfileEvents::Event &)
 {
-    handle(request, response, {reinterpret_cast<const char *>(resource_play_html), std::size(resource_play_html)}, http_response_headers_override);
+    std::string html(reinterpret_cast<const char *>(resource_play_html), std::size(resource_play_html));
+
+    /// uPlot from the embedded file, as the dashboard has it, not from the CDN: the browser loads
+    /// nothing from other hosts. /js/uplot.js is the same uPlot 1.6.21 file, so the integrity
+    /// the page gives for it holds.
+    static re2::RE2 uplot_url = R"(https://[^\s"'`]+u[Pp]lot[^\s"'`]*\.js)";
+    RE2::Replace(&html, uplot_url, "/js/uplot.js");
+
+    handle(request, response, html, http_response_headers_override);
 }
 
 void DashboardWebUIRequestHandler::handleRequest(HTTPServerRequest & request, HTTPServerResponse & response, const ProfileEvents::Event &)
@@ -176,7 +184,13 @@
 
 void JemallocWebUIRequestHandler::handleRequest(HTTPServerRequest & request, HTTPServerResponse & response, const ProfileEvents::Event &)
 {
-    handle(request, response, {reinterpret_cast<const char *>(resource_jemalloc_html), std::size(resource_jemalloc_html)}, http_response_headers_override);
+    std::string html(reinterpret_cast<const char *>(resource_jemalloc_html), std::size(resource_jemalloc_html));
+
+    /// uPlot from the embedded file, as the dashboard has it (its CSS is inline in the page).
+    static re2::RE2 uplot_url = R"(https://[^\s"'`]+u[Pp]lot[^\s"'`]*\.js)";
+    RE2::Replace(&html, uplot_url, "/js/uplot.js");
+
+    handle(request, response, html, http_response_headers_override);
 }
 
 void SchemaWebUIRequestHandler::handleRequest(HTTPServerRequest & request, HTTPServerResponse & response, const ProfileEvents::Event &)
