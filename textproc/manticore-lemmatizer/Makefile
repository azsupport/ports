# textproc/manticore-lemmatizer of azsupport/ports (aZ, 15.12.2026 23:35, for a server moving to the packages of
# this tree: «Словари en.pak, ru.pak, de.pak в /usr/local/share/manticore/. Сейчас ошибка failed to open
# …/en.pak»; 23:43: «не надо чтобы подтягивал сам … и для 14ой версии тоже сделаешь?»; 23:56: «нет, бери все
# возможные и настраивай мониторинг их обновлений и пакуй в отдельный порт»): the dictionaries of the
# lemmatizers of Manticore Search, a package of its own that no package of Manticore pulls (as
# manticore<line>-columnar), one for both lines: 14.7.6 and 32.2.19 read the same files by the same names from
# the same place, so no line in its name (as www/youtrack has no version):
# - share/manticore/<language>.pak, where searchd, indexer and indextool look by default (lemmatizer_base:
#   FULL_SHARE_DIR, ${CMAKE_INSTALL_FULL_DATADIR}/manticore of CMakeLists.txt, :399 of 14.7.6 and :601 of
#   32.2.19, /usr/local/share/manticore in this tree; SetupLemmatizerBase() and "%s/%s.pak" of the base and
#   the language, src/dict/template_dict_traits.cpp:1307 and :218 of 14.7.6, :1307 and :259 of 32.2.19), in
#   the format both load (CLemmatizer::LoadPak of src/sphinxaot.cpp, the same 72 lines in both);
# - de.pak, en.pak, ru.pak: the AOT dictionaries (morphology lemmatize_de, lemmatize_en, lemmatize_ru and their
#   _all; lemmatize_de_v2 and _de_v2_all of the line 32 read de.pak too); uk.pak: the Ukrainian one of the
#   line 32 (lemmatize_uk and _uk_all: its own lemmatizer reads it, LoadLemmatizerUk of src/sphinxaot.cpp of
#   32.2.19; the line 14 loads a plugin of Python for them instead, lemmatize_uk.so, not packaged);
# - every dictionary Manticore gives: the directory https://repo.manticoresearch.com/repository/morphology/ has
#   these four, each as .pak, .pak.tgz and .pak.tar.xz (uk: no .tar.xz) with the same .pak in each (jail.yml
#   49668928357 of 15.12.2026, its whole index), and nothing else; the .tgz taken, as the manual links them;
#   their changes (a new file there, a Last-Modified, ETag, size or SHA-256 not of this distinfo) are an issue
#   of the upstream monitoring of azsupport/php-src (its line of freebsd/upstream.conf for this port);
# - the files of https://repo.manticoresearch.com/repository/morphology/: those of the manual (the "other
#   downloads" of https://manticoresearch.com/install/: de, en, ru), of dist/download_bundle_language_packs.sh
#   of Manticore 32.2.19 and of the package manticore-language-packs of Manticore (1.0.15 of 30.04.2026: de,
#   en, ru, uk; and the dictionaries of jieba, which manticore<line> has, share/manticore/jieba of its build).
#   They have no version: the version of this port is the date of the newest of them, YYMMDD (uk.pak.tgz,
#   Last-Modified 30.04.2026), and its DIST_SUBDIR the directory of that version (a new file of the same name:
#   another version and directory in the archive of the distfiles). de.pak and ru.pak of 29.01.2021 (their
#   archives of 06.06.2022), en.pak of 09.04.2020 (its archive of 20.01.2022), uk.pak of 30.04.2026; en.pak, ru.pak
#   and de.pak the same files (SHA-256 2b0ae53f…30d8, 39170582…8fbe, d666d7c4…7e57) as those of the installs of
#   Manticore of aZ (jail.yml runs 49667676092 and 49668928357 of 15.12.2026, and his, 15.12.2026 23:51–00:02);
# - nothing built: the archives unpacked, the .pak installed as they are (no ELF file: no compiler, nothing to
#   strip);
# - etc/manticore.d/lemmatizer.conf, the section common with lemmatizer_base = /usr/local/share/manticore (aZ,
#   15.12.2026 23:58), made from share/manticore/lemmatizer.conf.sample by pkg-post-install when Manticore is
#   installed (etc/manticore.d is there; this package does not make that directory, whose owner and mode are of
#   manticore14 and manticore32: pkg keeps the attributes of a directory that was there before) and no section
#   common is in etc/manticore.conf or etc/manticore.d/*.conf (searchd and indexer refuse a section twice:
#   jail.yml 49669683130), gone with the package unchanged (pkg-pre-deinstall).
# The licences: the AOT dictionaries of Alexey Sokirko and others (https://github.com/sokirko74/aot) LGPL 2.1, as
# its file copying and dist/bundle/BUNDLE_LICENSES.in of Manticore 32.2.19 ("built from AOT (sokirko74/aot);
# LGPL-2.1"); uk.pak: made with pymorphy2 and LT2OpenCorpora (MIT) from the Ukrainian data of LanguageTool and
# spell-uk (GPL-2.0-or-later, LGPL-2.1-or-later or MPL-1.1), distributed by Manticore under GPL or LGPL of the
# three (BUNDLE_LICENSES.in): LGPL 2.1 or later.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	manticore-lemmatizer
PORTVERSION=	260430
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	textproc
MASTER_SITES=	https://repo.manticoresearch.com/repository/morphology/
DISTFILES=	de.pak.tgz en.pak.tgz ru.pak.tgz uk.pak.tgz
DIST_SUBDIR=	manticore/lemmatizer-${PORTVERSION}

MAINTAINER=	github@azsupport.com
COMMENT=	Lemmatizer dictionaries of Manticore Search (German, English, Russian, Ukrainian)
WWW=		https://manual.manticoresearch.com/Creating_a_table/NLP_and_tokenization/Morphology \
		https://github.com/sokirko74/aot \
		https://github.com/azsupport/ports

LICENSE=	LGPL21 LGPL21+
LICENSE_COMB=	multi

NO_ARCH=	yes
NO_BUILD=	yes
NO_WRKSUBDIR=	yes

DATADIR=	${PREFIX}/share/manticore
MC_LANGS=	de en ru uk
PLIST_FILES=	${MC_LANGS:S|^|${DATADIR_REL}/|:S|$|.pak|} \
		${DATADIR_REL}/lemmatizer.conf.sample

do-install:
	@${MKDIR} ${STAGEDIR}${DATADIR}
.for l in ${MC_LANGS}
	${INSTALL_DATA} ${WRKSRC}/${l}.pak ${STAGEDIR}${DATADIR}/
.endfor
	${INSTALL_DATA} ${FILESDIR}/lemmatizer.conf.sample ${STAGEDIR}${DATADIR}/

.include <bsd.port.mk>
