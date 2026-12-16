# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
--- cmpRead.c.orig	2021-04-12 00:00:00 UTC
+++ cmpRead.c
@@ -14,6 +14,7 @@
  * RCS: @(#) $Id: cmpRead.c,v 1.11 2002/11/28 16:53:10 andreas_kupries Exp $
  */
 
+#include <stddef.h>
 #include "cmpInt.h"
 #include "proTbcLoad.h"
 
@@ -2900,8 +2901,7 @@
     }
     envPtr->curImagePtr = curImagePtr;
 
-    localPtr = (CompiledLocal *) ckalloc(sizeof(CompiledLocal)
-	    - sizeof(localPtr->name)
+    localPtr = (CompiledLocal *) ckalloc(offsetof(CompiledLocal, name)
 	    + nameLength + 1);
     localPtr->nextPtr = NULL;
     localPtr->nameLength = nameLength;
