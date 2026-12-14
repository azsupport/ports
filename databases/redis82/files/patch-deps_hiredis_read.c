# From upstream hiredis 1.2.1. Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
The two fixes of the reader of hiredis of 2026 in the hiredis that Redis compiles into
redis-cli, redis-benchmark and redis-server (Sentinel): deps/hiredis of Redis 8.2.13 is
hiredis 1.2.0 with changes of Redis, and neither the branch 8.2 of Redis nor its unstable
has taken these fixes into it (14.12.2026).
- A reply of aggregates (arrays, maps, sets, pushes) nested deeper than 1024 is a protocol
  error, "Max nesting depth exceeded". The reader grew its stack of tasks without a limit,
  and the functions that walk and free a reply are recursive (freeReplyObject(), the
  output of redis-cli): a reply nested deep enough, of a server or of whatever stands in
  between, overflowed the stack of the client (redis-cli of 8.2.13: SIGSEGV at 1000000
  levels with a stack of 8 MB, at 10000000 with the 512 MB of the main thread of FreeBSD).
  Upstream 724bb0f (hiredis 1.4.1; master has the limit configurable, maxdepth, 1024 by
  default: 932f3a5), here as the release line 1.2 takes it, 064722e:
  https://github.com/redis/hiredis/commit/064722e2c37dc77a56b1b8eea54d0cc370c0a55e
- The count of the elements of a map of RESP3 is checked before it is doubled for the
  keys and the values, "Multi-bulk length out of range": with no limit of elements
  (maxelements 0, which Redis does not set) the doubling overflowed a long long. Upstream
  af083b4 (issue 1322), here as the release line 1.2 takes it, adeee7f:
  https://github.com/redis/hiredis/commit/adeee7fe889264a6c3dd1841b694d3e794b3bbe2
Both by michael-grunder <michael.grunder@gmail.com> (03.08.2026 and 10.03.2026), in hiredis
1.2.1 of 06.08.2026; the hunks of read.c, the same lines as in 1.2.0. Nothing else of
hiredis needs to come with them.

--- deps/hiredis/read.c.orig
+++ deps/hiredis/read.c
@@ -50,6 +50,9 @@
 /* Initial size of our nested reply stack and how much we grow it when needd */
 #define REDIS_READER_STACK_SIZE 9
 
+/* Maximum depth of nested aggregate replies. */
+#define REDIS_READER_MAX_REPLY_DEPTH 1024
+
 static void __redisReaderSetError(redisReader *r, int type, const char *str) {
     size_t len;
 
@@ -499,6 +502,12 @@
     long long elements;
     int root = 0, len;
 
+    if (r->ridx >= REDIS_READER_MAX_REPLY_DEPTH) {
+        __redisReaderSetError(r,REDIS_ERR_PROTOCOL,
+                "Max nesting depth exceeded");
+        return REDIS_ERR;
+    }
+
     if (r->ridx == r->tasks - 1) {
         if (redisReaderGrow(r) == REDIS_ERR)
             return REDIS_ERR;
@@ -534,7 +543,21 @@
 
             moveToNextTask(r);
         } else {
-            if (cur->type == REDIS_REPLY_MAP) elements *= 2;
+            if (cur->type == REDIS_REPLY_MAP) {
+                long long maxelements = LLONG_MAX / 2;
+                if (LLONG_MAX > SIZE_MAX &&
+                    maxelements > (long long)(SIZE_MAX / 2)) {
+                    maxelements = (long long)(SIZE_MAX / 2);
+                }
+
+                if (elements > maxelements) {
+                    __redisReaderSetError(r,REDIS_ERR_PROTOCOL,
+                            "Multi-bulk length out of range");
+                    return REDIS_ERR;
+                }
+
+                elements *= 2;
+            }
 
             if (r->fn && r->fn->createArray)
                 obj = r->fn->createArray(cur,elements);
