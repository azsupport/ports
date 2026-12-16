# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
gyp, its make generator: an action of several outputs ran at every make. Its
rule runs for an intermediate file the outputs depend on, and do_cmd, which
decides whether to run the command, keeps the command line in the depfile of
$@, here the intermediate file, which all_deps does not name: make never read
it back, and the command line counted as new at every make. The intermediate
file was .INTERMEDIATE besides, which make deletes at its end, so the next make
found none and counted every input as newer. A forced rule (WriteDoCmd:
FORCE_DO_CMD and do_cmd) now keeps its intermediate file (.SECONDARY), names it
in all_deps, touches it by the same test as do_cmd (a do_cmd of its own wrote
over the depfile) and counts a missing output as a change; a rule that is not
forced is as before. Node.js: make install, whose target all makes the build
again, ran the torque of V8 and the generators of the inspector protocols
again, and what includes their outputs was compiled again (www/node24 of the
branch llvm23, 30.11.2026). Checked on FreeBSD 15.1 amd64 with the gyp of the
tarball of Node.js 24.22.3 and GNU make 4.4.1 (gmake), on a project of gyp
with a tool, an action of one output and one of two (jail.yml run
46475175504): before, every make ran the action again and compiled and
linked the program again; with this, a second make does nothing, -j4 too,
and a newer input or a missing output runs the action again. gyp-next
0.22.4 (nodejs/gyp-next, main) has the same code.

--- tools/gyp/pylib/gyp/generator/make.py.orig
+++ tools/gyp/pylib/gyp/generator/make.py
@@ -2175,11 +2175,35 @@
             intermediate = "%s.intermediate" % cmddigest
             self.WriteLn("{}: {}".format(" ".join(outputs), intermediate))
             self.WriteLn("\t%s" % "@:")
-            self.WriteLn("{}: {}".format(".INTERMEDIATE", intermediate))
+            if force:
+                # A forced rule (WriteDoCmd) runs its recipe at every make, and
+                # do_cmd runs the command only when the command line it keeps in
+                # the depfile of $@ changed, an input is newer than $@ or $@ is
+                # missing. Here $@ is the intermediate file: it stays (.SECONDARY;
+                # make deletes an .INTERMEDIATE one at its end), its depfile is
+                # read back (all_deps), only the command writes that depfile (the
+                # touch goes by the same test, not by a do_cmd of its own), and a
+                # missing output counts as a change. Else the command ran at every
+                # make, and what includes its outputs was compiled again.
+                self.WriteLn("{}: {}".format(".SECONDARY", intermediate))
+                self.WriteLn("all_deps += %s" % intermediate)
+                self.WriteLn(
+                    "%s: private prereq_changed = $(strip "
+                    "$(filter-out FORCE_DO_CMD,$(filter-out $|,$?)) "
+                    "$(filter-out $(wildcard %s),%s))"
+                    % (intermediate, " ".join(outputs), " ".join(outputs))
+                )
+                actions.insert(
+                    0,
+                    "$(if $(or $(call command_changed,%s),$(prereq_changed)),"
+                    "@touch $@)" % command,
+                )
+            else:
+                self.WriteLn("{}: {}".format(".INTERMEDIATE", intermediate))
+                actions.insert(0, "$(call do_cmd,touch)")
             self.WriteLn(
                 "{}: {}{}".format(intermediate, " ".join(inputs), force_append)
             )
-            actions.insert(0, "$(call do_cmd,touch)")
 
         if actions:
             for action in actions:
