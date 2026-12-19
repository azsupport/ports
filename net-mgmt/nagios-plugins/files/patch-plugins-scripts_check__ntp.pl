# From the FreeBSD ports (net-mgmt/nagios-plugins/files at f8c5246e, made for 2.4.4); its second hunk redone for 2.5, whose line before it changed in 2.4.7 (the thresholds of the offset in the perfdata); patch --dry-run -F0 on 2.5: no fuzz, no offset. Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
--- plugins-scripts/check_ntp.pl.orig	2026-03-30 21:44:53 UTC
+++ plugins-scripts/check_ntp.pl
@@ -314,7 +314,6 @@ if ($have_ntpq) {
 				}
 			} else {
 				print "No match!\n" if $verbose;
-				$jitter = '(not parsed)';
 			}
 			
 		}
@@ -430,7 +429,7 @@ foreach my $key (keys %ERRORS) {
  		$offset =~ s/\+//;
 		print ("NTP $key: $answer|offset=".$offset."s;$owarn;$ocrit;;");
 		if ($have_ntpq) {
-			print (", jitter=" . $jitter/1000 .	",peer_stratum=$stratum");
+			print (", jitter=" . ($jitter || 0)/1000 .	",peer_stratum=$stratum");
 		}
 		print ("\n");
 		last;
