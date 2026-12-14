# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
The daily check of Passenger for security updates off unless the configuration turns
it on, for every way the agent of this package runs: under the nginx module
(www/nginx-passenger), under Passenger Standalone (its nginx and builtin engines) and
alone. Ours (azsupport/ports, 14.12.2026), not upstream's; the official port leaves the
check on.
The Core of the agent starts a thread that 2 seconds after its start, then every 24
hours (that server may move the next check to between 12 hours and 7 days), sends
Phusion (securitycheck.phusionpassenger.com) the versions of Passenger and of the web
server, the integration (nginx, or Standalone and its engine) and whether its libcurl
is static, and logs the answer, unless its option security_update_checker_disabled is
true; that option was false by default. The nginx module hands the agent
security_update_checker_disabled only when passenger_disable_security_update_check is
in nginx.conf (ngx_http_passenger_module.c, psg_json_value_set_ngx_flag()), and
Standalone only when asked to (--disable-security-update-check), so without them the
check ran.
This sets the default at the one place every way takes it from, as
patch-src-agent-Core-TelemetryCollector.h does for the telemetry: the schema of the
checker, which the schemas of the Core and of the Watchdog include under the prefix
security_update_checker_ (Core/Config.h, Watchdog/Config.h). The Watchdog hands the
Core its effective values (CoreWatcher.h, sendStartupArguments()), the Core builds the
checker from its own (CoreMain.cpp, initializeSecurityUpdateChecker()), and each check
returns before it sends anything while the option is true (checkAndLogSecurityUpdate()).
A value given still wins: passenger_disable_security_update_check off; in nginx.conf
turns the check on ("disable_security_update_check": false in Passengerfile.json for
the nginx engine of Standalone, --ctl security_update_checker_disabled=false for its
builtin one and for the agent alone). The Apache module, which this port does not
build, hands the agent its own value always.

--- src/agent/Core/SecurityUpdateChecker.h.orig	2026-12-08 18:53:31 UTC
+++ src/agent/Core/SecurityUpdateChecker.h
@@ -128,7 +128,7 @@ public:
 		Schema() {
 			using namespace ConfigKit;
 
-			add("disabled", BOOL_TYPE, OPTIONAL, false);
+			add("disabled", BOOL_TYPE, OPTIONAL, true);
 			add("url", STRING_TYPE, OPTIONAL, "https://securitycheck.phusionpassenger.com/v1/check.json");
 			// Should be in the form: scheme://user:password@proxy_host:proxy_port
 			add("proxy_url", STRING_TYPE, OPTIONAL);
