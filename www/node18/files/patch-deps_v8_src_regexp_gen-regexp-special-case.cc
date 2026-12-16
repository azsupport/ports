# From upstream V8. Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
The generator of src/regexp/special-case.cc on ICU 79 (Unicode 18): U+1DF95 LATIN
SMALL LIGATURE LONG S WITH DESCENDER S simple-folds to U+00DF, the first case class
of Unicode that spans the BMP and a supplementary plane ({U+00DF, U+1E9E, U+1DF95}).
UnicodeSet::closeOver() of U+00DF and of U+1E9E returns U+1DF95 with them, and
RegExpCaseFolding::Canonicalize(), which takes UTF-16 code units only
(CHECK_LE(ch, 0xffff) in src/regexp/special-case.h), stops gen-regexp-special-case
with "Check failed: ch <= 0xffff (122773 vs. 65535)" and SIGABRT ("Return code is
-6") before V8 is built. The closures of the generator drop the supplementary code
points: non-unicode matching compares UTF-16 code units, so a supplementary code
point never matches a BMP character.
Upstream: https://github.com/v8/v8/commit/f607706154eabc4a949628a88b38dbe95cd2274c
([regexp] Handle supplementary case equivalents of BMP characters, V8 main of
09.10.2026; in Node.js 26.x as nodejs/node 899d01304c9a; not in 24.x nor 22.x,
which bundle ICU 78).
Backport (azsupport/ports, 12.12.2026), the same file for Node.js 18.20.8 (V8 10.2)
and 24.23.0 and 24.24.0 (V8 13.6): RemoveSupplementary() and its two calls in the
generator as upstream has them. Not taken: its SupplementaryEquivalentsSet, by which
the parser of V8 14 desugars /ß/iu into a class that matches U+1DF95 too (a
new match, not the build), and its filter of the non-unicode closure of the runtime
(U+00DF and U+1E9E, the only BMP characters with a supplementary equivalent, are in
IgnoreSet, which the runtime takes out of a set before it closes it over). With it
the special-case.cc generated on ICU 79.1 is that of ICU 76.1 byte for byte: the
same IgnoreSet and SpecialAddSet, so /i and /iu match as they did on ICU 76.1.

--- deps/v8/src/regexp/gen-regexp-special-case.cc.orig	2026-12-09 00:00:00 UTC
+++ deps/v8/src/regexp/gen-regexp-special-case.cc
@@ -9,6 +9,7 @@
 
 #include "src/base/strings.h"
 #include "src/regexp/special-case.h"
+#include "unicode/uchar.h"
 
 namespace v8 {
 namespace internal {
@@ -17,6 +18,19 @@
 static const base::uc32 kSurrogateEnd = 0xdfff;
 static const base::uc32 kNonBmpStart = 0x10000;
 
+// Removes supplementary code points from |set| and returns whether any were
+// present. Since Unicode 18, the case closure of a BMP character can contain
+// supplementary code points (U+1DF95 LATIN SMALL LIGATURE LONG S WITH
+// DESCENDER S case-folds to U+00DF LATIN SMALL LETTER SHARP S). Non-unicode
+// ignoreCase matching compares UTF-16 code units, so a supplementary code
+// point never matches a BMP character and does not take part in Canonicalize.
+bool RemoveSupplementary(icu::UnicodeSet& set) {
+  constexpr UChar32 kFirstSupplementary = static_cast<UChar32>(kNonBmpStart);
+  if (!set.containsSome(kFirstSupplementary, UCHAR_MAX_VALUE)) return false;
+  set.remove(kFirstSupplementary, UCHAR_MAX_VALUE);
+  return true;
+}
+
 // The following code generates "src/regexp/special-case.cc".
 void PrintSet(std::ofstream& out, const char* name,
               const icu::UnicodeSet& set) {
@@ -63,6 +77,7 @@
     }
     current.set(i, i);
     current.closeOver(USET_CASE_INSENSITIVE);
+    RemoveSupplementary(current);
 
     // Check to see if all characters in the case-folding equivalence
     // class as defined by UnicodeSet::closeOver all map to the same
@@ -112,6 +127,7 @@
       UChar32 canonical = RegExpCaseFolding::Canonicalize(c);
       current.set(c, c);
       current.closeOver(USET_CASE_INSENSITIVE);
+      RemoveSupplementary(current);
       current.removeAll(ignore);
       for (int32_t j = 0; j < current.getRangeCount(); j++) {
         for (UChar32 c2 = current.getRangeStart(j);
