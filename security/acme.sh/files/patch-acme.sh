# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
ACME_PACKAGED on: the script of the package is the one pkg installs and updates. Ours
(azsupport/ports, 08.12.2026), by the variable upstream made for the packages of the
distributions (acme.sh 7fa30182 of 17.07.2026, issue 7135): acme.sh --upgrade,
--install-online and the AUTO_UPGRADE of --cron refuse (they would fetch acme.sh from
GitHub and copy it into the home of the user), --install copies neither the script nor
the hooks into the home, and the cron line and the alias it writes call this script.
An environment that sets ACME_PACKAGED, empty included, keeps its value.

--- acme.sh.orig
+++ acme.sh
@@ -2,6 +2,10 @@
 
 VER=3.1.8
 
+#the script of a package: acme.sh --upgrade, --install-online and the AUTO_UPGRADE
+#of --cron refuse, --install copies nothing into the home (ACME_PACKAGED, 7fa30182)
+ACME_PACKAGED="${ACME_PACKAGED-1}"
+
 PROJECT_NAME="acme.sh"
 
 PROJECT_ENTRY="acme.sh"
