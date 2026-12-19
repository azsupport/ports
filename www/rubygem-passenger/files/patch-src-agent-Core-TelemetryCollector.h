# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
The anonymous telemetry of Passenger off unless the configuration turns it on, for
every way the agent of this package runs: under the nginx module (www/nginx-passenger),
under Passenger Standalone (its nginx and builtin engines) and alone. Ours
(azsupport/ports, 14.12.2026), not upstream's.
The Core of the agent sends Phusion (anontelemetry.phusionpassenger.com) the number of
requests it handled and its version 2 to 4 hours after its start, then every 6 to 8
hours (or when that server says), and once more at its stop, unless its option
telemetry_collector_disabled is true; that option was false by default (6.2.2 too).
patch-disable-anonymous-telemetry-nginx of the official port (kept here) changes only
the default the configuration manifest reports for nginx.conf: the nginx module hands
the agent telemetry_collector_disabled only when passenger_disable_anonymous_telemetry
is in nginx.conf (ngx_http_passenger_module.c, psg_json_value_set_ngx_flag()), and
Standalone only when asked to (--disable-anonymous-telemetry), so without them the
data went out.
This sets the default at the one place every way takes it from: the schema of the
collector, which the schemas of the Core and of the Watchdog include under the prefix
telemetry_collector_ (Core/Config.h, Watchdog/Config.h). The Watchdog hands the Core
its effective values (CoreWatcher.h, sendStartupArguments()), the Core builds the
collector from its own (CoreMain.cpp, initializeTelemetryCollector()), and the
collector sends nothing while the option is true (runOneCycle(); the run at the stop
is skipped too). A value given still wins: passenger_disable_anonymous_telemetry off;
in nginx.conf turns the telemetry on ("disable_anonymous_telemetry": false in
Passengerfile.json for the nginx engine of Standalone, --ctl
telemetry_collector_disabled=false for its builtin one).

--- src/agent/Core/TelemetryCollector.h.orig	2026-12-08 18:53:00 UTC
+++ src/agent/Core/TelemetryCollector.h
@@ -99,7 +99,7 @@ public:
 		Schema() {
 			using namespace ConfigKit;
 
-			add("disabled", BOOL_TYPE, OPTIONAL, false);
+			add("disabled", BOOL_TYPE, OPTIONAL, true);
 			add("url", STRING_TYPE, OPTIONAL, "https://anontelemetry.phusionpassenger.com/v1/collect.json");
 			// Should be in the form: scheme://user:password@proxy_host:proxy_port
 			add("proxy_url", STRING_TYPE, OPTIONAL);
