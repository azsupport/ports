# From upstream timlegge/perl-Crypt-DES 19dd1d0018e7 (08.08.2026; in Crypt-DES 2.08). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
The prototypes of the functions _des.c defines and DES.xs calls, perl_des_crypt and
perl_des_expand_key, in the place of _des_crypt and _des_expand_key, which no file defines:
clang 23 and GCC 16 refuse the calls without them (C99 and later: no implicit declaration of a
function). The fix of RT#133363 and RT#133412 by the maintainer of Crypt-DES since 2026, the only
change of the code from 2.07 to 2.09 (the rest documents and tests). Checked on 2.07 by
patch --dry-run -F0 (17.12.2026). Fedora and Gentoo carry another fix of the same
(perl-Crypt-DES-fedora-c99.patch: the prototypes added, casts in DES.xs).

--- _des.h.orig
+++ _des.h
@@ -2,6 +2,6 @@ typedef unsigned char des_user_key[8];
 typedef unsigned char des_cblock[8];
 typedef unsigned long des_ks[32];
 
-void _des_crypt( des_cblock in, des_cblock out, des_ks key, int encrypt );
-void _des_expand_key( des_user_key userKey, des_ks key );
+void perl_des_crypt( des_cblock in, des_cblock out, des_ks key, int encrypt );
+void perl_des_expand_key( des_user_key userKey, des_ks key );
