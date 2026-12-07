# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
ensurepip: pip 26.3 in the place of the bundled pip 25.0.1, which has CVE-2026-1703
(fixed in pip 26.0), CVE-2026-3219 (26.1), CVE-2026-8643 (26.1.2) and CVE-2026-13346
(26.2). Ours (azsupport/ports), not upstream's: CPython 3.12 takes security fixes
only, and its last bundled pip is 25.0.1 (gh-129583); 3.14 and main bundle pip 26.3
(gh-161212). The wheel of PyPI, the same file as that of CPython 3.14, is a distfile
of the port, which puts it into Lib/ensurepip/_bundled in the place of
pip-25.0.1-py3-none-any.whl (post-patch); this patch gives _PIP_VERSION its version,
by which ensurepip names the wheel. python3.12 -m ensurepip, and python3.12 -m venv
in every new venv, install pip 26.3.

--- Lib/ensurepip/__init__.py.orig	2026-12-07 06:20:00 UTC
+++ Lib/ensurepip/__init__.py
@@ -10,7 +10,7 @@ from importlib import resources
 
 __all__ = ["version", "bootstrap"]
 _PACKAGE_NAMES = ('pip',)
-_PIP_VERSION = "25.0.1"
+_PIP_VERSION = "26.3"
 _PROJECTS = [
     ("pip", _PIP_VERSION, "py3"),
 ]
