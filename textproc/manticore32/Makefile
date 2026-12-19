# textproc/manticore32 of azsupport/ports (aZ, 16.11.2026: Manticore Search 14 and the
# current line, one of the two installed; 20.11.2026: «manticore32 уже вышла, так что на
# неё переходи, а manticore31 удаляем (нигде ещё не ставил)»): Manticore Search 32.2.25 of
# 18.12.2026, the current line (upstream fixes no older line: a release is a tag of its
# master; after 32.1.6: the permissions of the tables in the HTTP API compatible with
# Elasticsearch, the NULLs of a JOIN, the terms aggregation of mixed numeric JSON arrays;
# 32.1.11: the crashes of indexer on the field lengths of an SQL source and of searchd
# after ATTACH, the real field lengths in the secondary index of a plain table; 32.1.12:
# the version of Buddy alone, not built here (aZ, 26.11.2026: «бери сейчас»); 32.1.13 to
# 32.1.15 (aZ, 30.11.2026: taken at once): a cutoff, explicit or that of a LIMIT without
# ORDER BY, applied after full-text, KNN, a join and the deleted rows, no more before
# them (queries over a secondary index returned fewer rows than matched, or none;
# #5138), the chunks of bulk_import with the settings, schema and KNN of the table
# (#5145), a connection both VIP and of Buddy counted once (#5136); 32.1.16: the version of
# Buddy alone; 32.1.17 (aZ, 01.12.2026: «занимайся мантикорой», after «подождём ещё пару
# дней» of 30.11.2026): no more deadlock of searchd between an UPDATE that needs a full
# search (its second read lock of the table) and a waiting UPDATE of an MVA, string or JSON
# attribute: a read lock of the same client session goes before the waiting writers
# (#5132); 32.2.4 (aZ, 07.12.2026: «Manticore 32.2.4 — бери»): a table received from a
# cluster no longer loads the .ram of the table it replaces, the field filter applied to
# batched queries to plain tables, non-ASCII names kept in the name and tag lists, CJK: the field
# names of full-text queries (SQL and JSON) kept and the length of the result of
# regexp_filter given to the segmentation, @field selectors out of regexp_filter, no crash
# of queries to tables with UUID ids and columnar storage (#5152) and of SHOW THREADS on
# the information of an ended task; SELECT ... SQL_NO_CACHE and LOCK ... READ LOCAL;
# cmake/ and the dependencies as in 32.1.6, mcl as in 32.1.15); 32.2.5 (07.12.2026): no crash
# of searchd on an HTTP request whose target has no path or does not parse (8548a8d: an
# absolute URL without a path is /, a target that does not parse answers 400, a missing
# endpoint handled), the rest as 32.2.4; 32.2.6 to 32.2.8 (07.12.2026; aZ, 08.12.2026: «обновляй
# все»): no crash of searchd on a JSON match_phrase with a multi-word wordform (981e2e3, #4206:
# an AND node of plain words took the query position 0), highlighting marks phrases, field
# ends and multi-word wordforms at the positions of the index (e3159fa), the overshort words
# and stars of a phrase at the same positions in JSON and SQL (dbd4519); src/ alone, cmake/
# and mcl as in 32.2.5; 32.2.9 to 32.2.16 (11.12.2026): the permissions of
# SHOW THREADS and @@system.sessions need the global SCHEMA (c08b02e: READ on '?' no longer
# gives a full BACKUP), a highlight of phrases on bigram_index tables (9f911cd), no crash on
# merging an empty keyword of the remotes (16bb3d8), an empty csvpipe or tsvpipe source builds
# an empty table (b19b539), a transaction on an RT table whose definition ATTACH replaced is
# refused (8e659d2), the columnar string attributes no longer return the value of another
# document (268cd82, #5201: the submodule mcl moved to columnar 2cb6761, the tag 14.5.10);
# cmake/ and CMakeLists.txt as in 32.2.8; 32.2.17 to 32.2.19 (frozen at 32.2.16 by aZ on 14.12.2026
# 21:56, «пока не надо»; 15.12.2026 23:40: «размораживай мантикору 32 и пересобирай её со словарями
# (и на новую версию если есть в апстриме)»): no crash of searchd when a session that ran SET
# profiling=1 ends while others search (c73ad72, #5162: its profile was kept in the readers of the
# doclists and hitlists of a disk chunk, which every session shares; each search now has its own),
# OPENSSL_USE_STATIC_LIBS of the command line kept (80c26a1: the change of
# textproc/manticore14/files/extra-patch-CMakeLists.txt, which the line 14 alone takes now), ALTER
# TABLE REBUILD SECONDARY (and KNN) stops a merge of the disk chunks first (f10c4b3, #5205: both wrote
# the temporary files of the chunk the merge makes, and the .spidx saved gave wrong rows or crashed
# searchd); src/ and CMakeLists.txt alone, cmake/, the dependencies and mcl as in 32.2.16; 32.2.20 to
# 32.2.22 (aZ, 17.12.2026 18:42: «размораживаем мантикору 32 и чтобы попусту лимит не терять сразу
# обновляй на последний релиз»): the word_count of overlapping wildcards no longer depends on the
# layout of the chunks or the payload thresholds (1cd948d), the field length totals of RT tables and
# the avgdl of BM25 right across a restart, a merge, ATTACH and local_df (828e64c), the version of
# Buddy (not built here); cmake/GetxxHash.cmake takes the header of its pin of xxHash with no
# find_package (90e85e1: FETCHCONTENT_SOURCE_DIR_XXHASH below); the rest of cmake/, the
# dependencies and mcl as in 32.2.19; 32.2.23 to 32.2.25 (19.12.2026, as aZ 17.12.2026 18:42): the
# date math of DATE_ADD and DATE_SUB by a year, a quarter or a month (the 29th of February, the day
# clamped to the month, the time kept) and of date_range, the ms unit (c0997bc, 8fed217, 44d3390),
# the key of the query cache with the arguments of DATE_ADD, DATE_SUB, DATE_FORMAT, LEVENSHTEIN,
# REGEX, SUBSTRING_INDEX, IN() of strings and of JSON, CONTAINS over POLY2D or GEOPOLY2D (b9389a2,
# faa000a, e051530, 0e39e51, 4c3772d, ae6dfb4: queries with other arguments got the cached result
# of another), DROP TABLE no longer crashes searchd when another session releases the table, and
# an optimize job no longer notifies a destroyed RT table (69ebc4d, bc89fe8); src/ alone, cmake/, the
# dependencies and mcl (columnar 2cb6761d, 14.5.10) as in 32.2.22.
# The lemmatizer dictionaries (de, en, ru, uk .pak): textproc/manticore-lemmatizer, a package of its
# own (aZ, 15.12.2026 23:43: «не надо чтобы подтягивал сам»), as textproc/manticore32-columnar (23:44: a
# dependency «не обязательная»).
# The build (Galera, the libraries, the patches, the rc.d script with profiles, the sample,
# the user): textproc/manticore/Makefile.common, which textproc/manticore14 reads too (a
# slave of textproc/manticore14 until 07.12.2026, when every change of that port built this
# one again; aZ, 19:43: «конечно!» on what is common in a file of its own); here what the
# line 32 has of its own: cctz 8ca8e32, nlohmann/json 3.12.0 (cmake/ of 32.2.25
# is that of 31.0.24 but GetxxHash.cmake), and the API of columnar from its submodule mcl (columnar 2cb6761
# of 11.12.2026, the tag 14.5.10; the fix of the string reads after a block change; 28b95bc
# of 27.11.2026, the tag 14.5.9: the cutoff of the secondary index lost the rows of an
# IN list of more than eight values or of a range, and let excluded rows pass;
# MCL_LOCAL_RUNTIME=OFF: the libraries are textproc/manticore32-columnar).
# The C++ by clang 23 of devel/llvm23 (Mk/bsd.overlay.mk), as the line 14, not by GCC 16 (aZ
# 27.11.2026 08:41: «manticore32 — C++, gcc16 не нужен»): prog-bench run 45923096945 against
# the base clang 19: clang 23 -2.3%, GCC 16 -2.5% by the median (0.2% apart, within the
# spread), and searchd of GCC 16 (libstdc++) does not link with the C++ libraries of the
# packages, which are of clang and libc++ (Boost.Context and Boost.Filesystem, 45919701720).
# CRoaring of both lines with the fix for clang 23 (textproc/manticore/files).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

DISTVERSION=	32.2.25
PKGNAMESUFFIX=	32

MC_TUPLES=	manticoresoftware:cctz:8ca8e325cb3d8a0b768f7530d0e31a907982c6d4:cctz/freebsd-deps/cctz \
		nlohmann:json:v3.12.0:nljson/freebsd-deps/nljson \
		manticoresoftware:columnar:2cb6761d62f8825f4ad1285ee52784a59ff24176:mcl/mcl
MC_COLUMNAR_ENV=
MC_COLUMNAR_ARGS=	-DMCL_LOCAL_RUNTIME=OFF
# the other line, and Sphinx: bin/indexer, indextool, spelldump, wordbreaker
CONFLICTS_INSTALL=	manticore14 sphinxsearch

.include "${.CURDIR:H}/manticore/Makefile.common"
# xxHash: cmake/GetxxHash.cmake of 32.2.22 looks for no xxHash installed and takes the header of its
# pin (manticoresoftware/xxHash 72997b0) by FetchContent: the source given is the header of azbsd
# (devel/xxhash 0.8.4, linked into ${WRKDIR}/azbsd/include by Makefile.common, which the line 14
# still finds by its xxHashConfig.cmake), so nothing is downloaded
CMAKE_ARGS+=	-DFETCHCONTENT_SOURCE_DIR_XXHASH=${WRKDIR}/azbsd/include
.include <bsd.port.mk>
