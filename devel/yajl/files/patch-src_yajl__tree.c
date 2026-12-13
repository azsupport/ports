# From Alpine Linux and Gentoo. Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
Both fixes of the leaks of yajl_tree_parse(), CVE-2023-33460, as Alpine (main/yajl
CVE-2023-33460.patch) and Gentoo (yajl-2.1.0-memory-leak.patch) take them: the keys of the
stack freed with it, and what was parsed freed when yajl_tree_parse() fails (3d65cb0 of
wujing, 14.02.2019, and 23a122e of zhang.jiujiu, 07.12.2021, of the pull requests of
lloyd/yajl), made one patch of src/yajl_tree.c of 2.1.0.
Origin: vendor, Alpine (main/yajl), Gentoo (dev-libs/yajl)

--- src/yajl_tree.c
+++ src/yajl_tree.c
@@ -143,7 +143,7 @@
     ctx->stack = stack->next;
 
     v = stack->value;
-
+    free (stack->key);
     free (stack);
 
     return (v);
@@ -444,7 +444,14 @@
              snprintf(error_buffer, error_buffer_size, "%s", internal_err_str);
              YA_FREE(&(handle->alloc), internal_err_str);
         }
+        while(ctx.stack != NULL) {
+             yajl_val v = context_pop(&ctx);
+             yajl_tree_free(v);
+        }
         yajl_free (handle);
+	//If the requested memory is not released in time, it will cause memory leakage
+	if(ctx.root)
+	     yajl_tree_free(ctx.root);
         return NULL;
     }
 
