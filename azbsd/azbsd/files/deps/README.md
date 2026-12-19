# Patches of a port, brought up to the release of its take line

## Which ports take these files

Every library of the kind `shared` in `deps.conf` is a port of its own, `azbsd/<name>`
(the package `azbsd-<name>`; fontconfig: `x11-fonts/fontconfig`), and the libraries of
the kind `static` are built together by `azbsd/azbsd` (the package `azbsd`, the
static tree `/usr/local/azbsd/static`). The confs and the patches are here, in
`azbsd/azbsd/files/`, with the port that reads all of them; the trigger of the
services is the port `azbsd/services`, and the `pkg-config` wrapper of the shared tree
is in no package (the ports that need it write it into their work,
`Mk/azbsd-pkg-config.mk`), so that a port that needs one of them takes none of these
files into its hash. The files of a library are those of its port, which
[`tools/azbsd-lib-ports.sh`](../../../../tools/azbsd-lib-ports.sh) makes from them
(`--write <official tree>`):

- its lines of `deps.conf` (`lib`, `take`, `needs`) and of `curl-deps.conf`, as they are, in
  `AZBSD_LIB_CONF` of its Makefile (until 19.12.2026 libpsl with the line `psl-list` of its
  built-in list: since then it has none and reads that of `dns/public_suffix_list`, its run
  dependency);
- `deps/<name>-*.patch`, `deps/<name>-<version>/` of its active take line,
  `curl/<name>-<version>.patch` of a library of the bundled curl, `curl/build-libcurl.sh` for
  libssh2 (its `ssh2_algos`), in `AZBSD_LIB_FILES`, which are in its `azbsd_hash`;
- the release file of its take line or of `curl-deps.conf`, a distfile of its own.

`tools/azbsd-build.sh --lib <name>` (its `do-build`) stops while its Makefile has other
lines or files than these: a change here goes with `--write` (`--check` shows what
differs). `azbsd/azbsd` reads all of them (its own `files/`).

## Releases ahead of the port

`azbsd/azbsd/files/deps.conf` can build a library of `/usr/local/azbsd` from a new upstream
release before its FreeBSD port has it (a `take` line). The ports framework applies
the patches of the port to it; when one of them no longer applies,
`azbsd/azbsd/files/deps/<name>-<version>/` holds all the patches of that port, the failing ones
brought up to the release, and the framework takes them from here instead
(`PATCHDIR`). [`tools/deps-take-check.sh`](../../../../tools/deps-take-check.sh) (workflow
[`deps-take-check.yml`](../../../../.github/workflows/deps-take-check.yml), "azbsd take check")
shows which patches apply; [`take-sources.yml`](../../../../.github/workflows/take-sources.yml)
whether the release file of a take line is the same from every source.

| Directory | From | Changed |
|---|---|---|
| `libiconv-1.19.1` | `converters/libiconv/files` at the ports commit of `deps.conf` (libiconv 1.18) | `patch-include-iconv.h.in`: the context line `_LIBICONV_VERSION 0x0113` of 1.19 (it was `0x0112`); the other two as they are |
| `gd-2.4.0pre20261007` | `graphics/gd/files` at the ports commit of `deps.conf` (libgd 2.3.3) | all six made again against libgd master 3e04b12, without offset or fuzz: `patch-Makefile.am` (`gd_io_stream.h` among the headers installed: the list of master has `gd_vector2d.h` too), `patch-gd_png.c` (the size checks of the PNG reader through the error path of master, `goto error`, which also frees the structures of libpng: the patch of the port returned without), `patch-gdtest.c` (the GIF part of the test program in the style of master); `patch-bdftogd`, `patch-gd.h`, `patch-tests_fontconfig_Makemodule.am` the same changes, with the context of master (`patch-gd.h` applied there only with fuzz). `extra-patch-threads` (the option `THREADS`, off) is not carried |

A directory goes with its take line, once the port has the version.
`gd-2.4.0pre20261007` is that of the take line of libgd master 3e04b12 since 08.12.2026 (aZ,
08.12.2026 19:00: «давай так», on taking the master of libgd as OpenBSD does).
`libiconv-1.19.1` is that of the take line of libiconv 1.19.1 since 08.12.2026 (aZ, 08.12.2026
17:49: every new release of the libraries of PHP taken, «обновляй все»); prepared on
04.11.2026, when releases were taken before their port only for a vulnerability that
touches us, or a bug we have.

## Fixes the port lacks

`azbsd/azbsd/files/deps/<name>-<version>.patch` (`-p0`, as the patches of `files/curl`, with
`Description:` and `Origin:` on top) is applied by `tools/azbsd-build.sh` after the patches
of the port (or of the take line) when `<version>` is the version built (`DISTVERSION`
of the port, or that of the take line); a file for another version stops the build, so
that it gets reviewed when the port moves on. Only for a vulnerability that touches us,
or a bug we have (rule of 04.11.2026); it goes when the port has the fix, or when a take
line brings a release with it (`freetype2-2.14.3.patch`: FreeType 2.15.0, 22.11.2026).

| File | What | From |
|---|---|---|
| `gd-2.4.0pre20261007.patch` | CVE-2026-9672, the LZW decoder of GIF (`imagecreatefromgif()`): a row of its table and its state uninitialised, the data after the end code read on; the declaration of `gdImageBoundsSafe()` in `gd.h`, which `imagecolorat()` of PHP of every version calls: libgd master defines and exports it, but its commit a4e8c36 (13.07.2026) dropped the line from `gd.h`, and a call of an undeclared function is an error of GCC 14 and clang 16 and later. Until 08.12.2026 `gd-2.3.3.patch`: also `IMG_BICUBIC` in `gdImageSetInterpolationMethod()` (39abd72) and `imagerotate()` of a palette image (#810, #929), which libgd master has | CVE-2026-9672: php-src [`fcd691b`](https://github.com/php/php-src/commit/fcd691b377d02285740744bee17c0f298be227d5), as [OpenBSD](https://github.com/openbsd/ports/blob/master/graphics/gd/patches/patch-src_gd_gif_in_c) carries it on libgd 3e04b12 (until 08.12.2026 as openSUSE carried it on 2.3.3: the same three changes); `gdImageBoundsSafe()`: the line of `gd.h` before libgd [`a4e8c36`](https://github.com/libgd/libgd/commit/a4e8c369e1b2d31772879c0118808555db392404) |
| `libxslt-1.1.45.patch` | CVE-2026-125350, use-after-free in the cache of direct pattern matches; CVE-2026-9947, a double free of the whitespace-only text of an `xsl:attribute` under `xml:space="preserve"`; CVE-2025-10911, a use-after-free through the cached result tree fragments, which XPath could reach on the `prev` and `next` of their documents (a list of their own now: fields of `xsltInternals.h` renamed, of the same size; unused by `ext/xsl`); CVE-2026-11196, a DTD in a template taken for elements (a type confusion); CVE-2026-87636, `document('')` with a base URI that does not resolve gave the stylesheet itself to the transformation (a stylesheet loaded from a string that reads itself so gets an empty node-set now: load it from a file, or set `DOMDocument::$documentURI`) | Chromium (06.11.2026), as Gentoo carries it (bug 986081); CVE-2026-9947 Chromium (20.04.2026), as [Alpine](https://github.com/alpinelinux/aports/blob/master/main/libxslt/CVE-2026-9947.patch) carries it; CVE-2025-10911 the fix of libxslt #144 (merge request 77), as Red Hat (RHEL 10) and Chromium [`abf266b`](https://chromium.googlesource.com/chromium/src/+/abf266b28588e4533242ca562ecb4be778d3e246) carry it (the same code on 1.1.45); CVE-2026-11196 Chromium [`f022d55`](https://chromium.googlesource.com/chromium/src/+/f022d55a424e6b5727681af0002b9e185b3b808b); CVE-2026-87636 Chromium [`8005fbd`](https://chromium.googlesource.com/chromium/src/+/8005fbd4ba5355dc88df069fd99bf76e3fd2b525), as [Alpine](https://github.com/alpinelinux/aports/blob/77c6bbe29ea4a9352138b3c974c3926f0ff3635e/main/libxslt/CVE-2026-87636.patch) and [Wolfi](https://github.com/wolfi-dev/os/tree/b05894c521b790b03b8f2dfe1bc573f7e31acb44/libxslt) carry them |
| `libmcrypt-2.5.8.patch` | undefined behaviour of the rotations (shifts by 32 and more: CAST-256, and CAST-128 on a rotation by 0) and an uninitialised read in Twofish; the ciphertexts of every algorithm as before on amd64 (`tools/azbsd-test.sh`) | [Gentoo](https://github.com/gentoo/gentoo/tree/master/dev-libs/libmcrypt/files) `rotate-mask` and `uninitialized` (Debian since 2.5.8-3), the mask extended to the other shift and to ROL of `cast-128.c` |
| `readline-8.3.6.patch` | the prompt with escape sequences in a single-byte locale after a recalled line that wrapped (readline83-004) | Kerin Millar, as [Gentoo](https://github.com/gentoo/gentoo/blob/master/sys-libs/readline/files/readline-8.3_p6-single-byte-prompt-reprint.patch) carries it (bug 984299); `shells/bash` carries it on its own readline |
| `libde265-1.1.3.patch` | GHSA-gcwv-rhgp-4mpm: the conformance window of the SPS checked with a sum that could wrap, so the window libheif crops HEIC with reached beyond the picture; and the offsets of the window applied as bytes instead of samples to pictures of more than 8 bits | libde265 [`956cd8c`](https://github.com/strukturag/libde265/commit/956cd8c09ba9b368d711d23448588d04df7fb0ba) and [`4fb298e`](https://github.com/strukturag/libde265/commit/4fb298ec1af0686211dc2def73f4f41c2ce19ce5) (30.09.2026, after 1.1.3) |
| `tidy-5.8.0.patch` | the attribute `type` of `<ol>` taken for one HTML5 does not allow: warned about by `tidy_parse_string()` and `tidy_repair_string()`, and dropped with `drop-proprietary-attributes` (tidy-html5 #1012) | tidy-html5 [`e411ad0`](https://github.com/htacg/tidy-html5/commit/e411ad0d2582471fe0961900b2789ee8b5b9cc4c) (no release after 5.8.0), as Gentoo carries it (bug 916074) |
| `icu-79.1.patch` | the time zone data of ICU 79.1 is tz 2026e: there Cuba falls back to -05 on 2026-11-01, which it did not do (tz 2026f: -04 through 2027-11-07), in `intl` of PHP and `Intl` of node, and Brazil ends its daylight time of 1965 and 1966 at other hours. Brought to tz 2026f as the ICU user guide documents it: `zoneinfo64` of the time zone update of ICU, compiled by the `genrb` of the build over the one it unpacks from the prebuilt data archive (the source tarball has no other data); `metaZones`, `timezoneTypes` and `windowsZones` of that update are those of ICU 79.1 byte for byte. Until 08.12.2026 `icu-76_1.patch`: ICU 76.1 (tz 2024b) brought to 2026f with all four | [icu-data](https://github.com/unicode-org/icu-data/tree/6eac2f4d349d9f4a0825103bb41845d8e5ab7add/tzdata/icunew/2026f/44) `tzdata/icunew/2026f/44` (29.10.2026, the newest tz there on 08.12.2026); [Updating the Time Zone Data](https://unicode-org.github.io/icu/userguide/datetime/timezone/#updating-the-time-zone-data) |
| `expat-2.11.0.patch` | CVE-2026-137992: a repeated `#IMPLIED` or `#REQUIRED` declaration of an attribute (`<!ATTLIST e a CDATA #IMPLIED>` again and again in the internal subset of a document) was stored once more each time, the default attributes of the element grew with every repetition and `storeAtts()` went through all of them for every start tag of the element: CPU quadratic in the size of one document; every repeated declaration is ignored now, the first one binding (XML 1.0, 3.3). The libexpat of azbsd is that of Python (pyexpat, ElementTree), APR-util of Apache, vips, unbound, Manticore and Rocket.Chat | libexpat [`accaab5`](https://github.com/libexpat/libexpat/commit/accaab524822d6191bc2ddbeeb7f01e0a56c37fc) (pull request [1537](https://github.com/libexpat/libexpat/pull/1537), no release after 2.11.0), as [openSUSE](https://github.com/bmwiedemann/openSUSE/blob/master/packages/e/expat/expat-CVE-2026-137992.patch) carries it (bsc#1292274) |

© [aZBSD.com](https://azbsd.com), [aZsupport.com](https://azsupport.com)
