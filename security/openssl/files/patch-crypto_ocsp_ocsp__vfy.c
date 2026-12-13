# From openSUSE (openssl-3 of Tumbleweed 3.5.3-11.2, openssl-NULL-pointer-dereference-in-ocsp_find_signer_sk.patch). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
ocsp_find_signer_sk(): no key hash in a ResponderID of the kind byKey is no signer found,
not a NULL pointer read (CVE-2026-31791 in the head of their patch, a report of CERT Polska;
no record of it in the CVE List on 12.12.2026). Upstream has no such check (openssl-3.5.10,
the openssl-3.5 branch at 7b2ec2d, 4.1.1 and master of 12.12.2026); the decoder allocates the
key hash of every ResponderID byKey it parses, so this guards a path it does not hand over: a
check that costs nothing. The same two lines as theirs, for 3.5.10.

--- crypto/ocsp/ocsp_vfy.c.orig
+++ crypto/ocsp/ocsp_vfy.c
@@ -199,6 +199,8 @@
     /* Lookup by key hash */
 
     /* If key hash isn't SHA1 length then forget it */
+    if (id->value.byKey == NULL)
+        return NULL;
     if (id->value.byKey->length != SHA_DIGEST_LENGTH)
         return NULL;
     keyhash = id->value.byKey->data;
