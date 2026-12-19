# From the FreeBSD ports (net-mgmt/nagios-check_postgres/files at f8c5246e, made in 2015), written again for 2.26.0 at its lines (it applied with an offset of 3 lines; patch --dry-run -F0 on 2.26.0: no fuzz, no offset). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
The psql of the client of PostgreSQL in ${LOCALBASE}/bin (%%LOCALBASE%%: post-patch of the Makefile), whatever the PATH.

--- check_postgres.pl.orig	2023-04-03 17:24:14 UTC
+++ check_postgres.pl
@@ -50,7 +50,7 @@ our $DEFAULT_OUTPUT = 'nagios';
 
 ## If psql binaries are not in your path, it is recommended to hardcode it here,
 ## as an alternative to the --PGBINDIR option
-$PGBINDIR = '';
+$PGBINDIR = '%%LOCALBASE%%/bin';
 
 ## If this is true, $opt{PSQL} and $opt{PGBINDIR} are disabled for security reasons
 our $NO_PSQL_OPTION = 1;
