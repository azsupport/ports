# From upstream hiredis 1.1.1. Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
The two fixes of the reader of hiredis of 2026 in the hiredis that swoole 4.8.13 and
openswoole 4.12.1 compile into the module for Swoole\Coroutine\Redis: their
thirdparty/hiredis/read.c is the same file, hiredis of 2021 (1.0.1-dev), the copy made to
read on the sockets of the coroutines (swoole_socket_hook.h), so that no release of
hiredis takes its place, and swoole 4.8 and openswoole 4.12 have had no release since 2022
and 2023 (openswoole took hiredis 1.5.1 into its master on 20.11.2026).
- A reply of aggregates (arrays, maps, sets, pushes) nested deeper than 1024 is a protocol
  error, "Max nesting depth exceeded" (false of the call, errMsg). The reader grew its
  stack of tasks without a limit, and the functions that walk and free a reply are
  recursive (freeReplyObject(), swoole_redis_coro_parse_result()): a reply nested deep
  enough, of a server or of whatever stands in between, overflowed the stack of the
  coroutine, 2 MB (openswoole 4.12.1 on PHP 7.4 to 8.5 and swoole 4.8.13, the packages of
  14.12.2026: the process killed at 100000 levels, SIGSEGV, on PHP 8.4 SIGABRT).
  Upstream 724bb0f (hiredis 1.4.1; master has the limit configurable, maxdepth, 1024 by
  default: 932f3a5), here as the release line 1.1 takes it, a6acd93:
  https://github.com/redis/hiredis/commit/a6acd932c4d346ce0dbbf2f8c804d49387266860
- The count of the elements of a map of RESP3 is checked before it is doubled for the
  keys and the values, "Multi-bulk length out of range": with no limit of elements
  (maxelements 0, which swoole does not set) the doubling overflowed a long long.
  Upstream af083b4 (issue 1322), here as the release line 1.1 takes it, 8d29ed9:
  https://github.com/redis/hiredis/commit/8d29ed92afe5b43e48591106aa08adf783abaf54
Both by michael-grunder <michael.grunder@gmail.com> (03.08.2026 and 10.03.2026), in hiredis
1.1.1 of 06.08.2026; the hunks of read.c, one line before those of 1.1.0 here. Nothing
else of hiredis needs to come with them. devel/php74-swoole and devel/php74-openswoole to
devel/php85-openswoole carry the same file.

--- thirdparty/hiredis/read.c.orig
+++ thirdparty/hiredis/read.c
@@ -49,6 +49,9 @@
 /* Initial size of our nested reply stack and how much we grow it when needd */
 #define REDIS_READER_STACK_SIZE 9
 
+/* Maximum depth of nested aggregate replies. */
+#define REDIS_READER_MAX_REPLY_DEPTH 1024
+
 static void __redisReaderSetError(redisReader *r, int type, const char *str) {
     size_t len;
 
@@ -497,6 +500,12 @@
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
@@ -532,7 +541,21 @@
 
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
