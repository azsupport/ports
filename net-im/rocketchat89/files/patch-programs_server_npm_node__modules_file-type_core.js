# From file-type 21.3.1 (its check of GHSA-5v7r-6r5c-r473). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com
--- programs/server/npm/node_modules/file-type/core.js.orig
+++ programs/server/npm/node_modules/file-type/core.js
@@ -1076,6 +1076,11 @@
 		while (tokenizer.position + 24 < tokenizer.fileInfo.size) {
 			const header = await readHeader();
 			let payload = header.size - 24;
+			// A header smaller than its own 24 bytes moved the tokenizer back, to the same header
+			// again, for ever (GHSA-5v7r-6r5c-r473; the check of file-type 21.3.1)
+			if (!Number.isFinite(payload) || payload < 0) {
+				break;
+			}
 			if (_check(header.id, [0x91, 0x07, 0xDC, 0xB7, 0xB7, 0xA9, 0xCF, 0x11, 0x8E, 0xE6, 0x00, 0xC0, 0x0C, 0x20, 0x53, 0x65])) {
 				// Sync on Stream-Properties-Object (B7DC0791-A9B7-11CF-8EE6-00C00C205365)
 				const typeId = Buffer.alloc(16);
