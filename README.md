# azsupport/ports

**English** · [Русский](README.ru.md)

**FreeBSD 15 packages for production servers: fresh, hardened, tested and built for the processor.**
PHP 5.6 to 8.6 with all their extensions, nginx with Lua and its modules, FFmpeg, ImageMagick, OpenSearch,
Elasticsearch, Rocket.Chat, Node.js, Python, Ruby, curl and the rest: <!--n:packages-->851 packages<!--/n--> in the signed pkg repository
**azbsd**, built from this tree, so that nothing is built on a server.

Not affiliated with the FreeBSD Project. Provided as is, without warranty, by [aZBSD.com](https://azbsd.com) and [aZsupport.com](https://azsupport.com).

## Contents

- [Why](#why)
- [What you get](#what-you-get)
- [Quick start](#quick-start)
- [What it is](#what-it-is)
- [The packages](#the-packages)
- [The ports](#the-ports)
- [The layout of PHP on a server](#the-layout-of-php-on-a-server)
- [A server and the repository azbsd](#a-server-and-the-repository-azbsd)
- [The vulnerability database](#the-vulnerability-database)
- [How it is built](#how-it-is-built)
- [The rules of the ports](#the-rules-of-the-ports)
- [Credits and licenses](#credits-and-licenses)

## Why

The official FreeBSD packages are made for every machine: the baseline amd64 processor, the quarterly branch, the
default options. A production server needs more:

- **The versions its applications run.** PHP 5.6, 7.4 and 8.1 are gone from the FreeBSD ports (its tree of
  03.12.2026 has PHP 8.2 to 8.6), and so are Elasticsearch 6, Kibana 6, OpenSearch 2.11 and 2.17, Node.js 18 and
  Rocket.Chat.
- **Security fixes as soon as they are out**, for the versions their upstream no longer supports too.
- **All the hardening a compiler gives.** The ports framework turns on only the stack protector by default
  (`_DEFAULT_WITH_FEATURES= ssp` in [`Mk/bsd.port.mk`](https://github.com/freebsd/freebsd-ports/blob/main/Mk/bsd.port.mk));
  PIE, RELRO, BIND_NOW and `_FORTIFY_SOURCE` are left to whoever builds.
- **Speed** from the processor a server has and from the compiler that suits the code.
- **The packages tested together**, installed as on a server, before an update reaches it.

## What you get

| What | In detail |
|---|---|
| **<!--n:packages-->851 packages<!--/n-->, two processor levels** | every package for x86-64-v3 (AVX2, BMI2, FMA) and for x86-64-v2; <!--n:ours_only-->404 of them have<!--/n--> no counterpart in the official ports, <!--n:newer-->31 are<!--/n--> newer than the official port |
| **PHP 5.6, 7.4, 8.1, 8.2, 8.3, 8.4, 8.5 and 8.6 side by side** | one package per extension, each version in its own directories and with its own php-fpm, all on one server ([the layout](#the-layout-of-php-on-a-server)); the sources of [azsupport/php-src](https://github.com/azsupport/php-src) with the security fixes of every version, for the versions past their end of life the backports of Remi Collet |
| **Faster PHP** | built with GCC 16: `Zend/bench.php` and `micro_bench.php` 33–44% faster than with the clang of the base system for PHP 7.4, 36–38% for 8.3 without OPcache ([how](#the-libraries-and-programs-with-gcc)) |
| **Fixes beyond the version** | <!--n:cves_patched-->293 CVEs closed<!--/n--> by patches on top of the releases the packages are built from; <!--n:foreign_seen-->51,778 patches<!--/n--> of <!--n:foreign_systems-->30 other systems<!--/n--> for <!--n:foreign_ports-->304 of our ports<!--/n--> (Debian, Ubuntu, Fedora and the RHEL rebuilds, SUSE, Gentoo, Alpine, Arch, Void, OpenBSD, pkgsrc and others) compared with ours |
| **Hardened** | every port with PIE, RELRO, BIND_NOW, `_FORTIFY_SOURCE=2`, `-fstack-protector-strong` and `-fstack-clash-protection`: of the <!--n:elf_files-->2,661 ELF files<!--/n--> of the repository <!--n:relro_pct-->98%<!--/n--> have RELRO and <!--n:bind_now_pct-->96%<!--/n--> BIND_NOW, <!--n:pie_pct-->95%<!--/n--> of the programs are PIE |
| **Tested before it is published** | a publication installs its packages as a server would and runs <!--n:test_suites-->41 test suites<!--/n-->; the one of the servers alone makes <!--n:servers_checks-->582 checks<!--/n--> (nginx with its modules and Lua, PHP, databases, mail, search, Rocket.Chat); one failure, and nothing is published |
| **Watched every day** | the releases of the upstreams, the security trackers and the patches of the distributions, port by port |
| **Its own libraries** | the shared libraries of the builds are ports of this tree at the origins of the official ports, under the names of their packages, in `/usr/local` (aZ, 14.12.2026): one copy of each library, built as we build them |
| **A way back** | every publication keeps a snapshot of the whole repository (<!--n:snapshots-->the newest 31<!--/n-->), and a server goes back to one with a line of its `azbsd.conf` ([how](#a-server-and-the-repository-azbsd)) |
| **Lighter pictures, true colours** | FFmpeg 9.1 and ImageMagick 7.1.2 on mozjpeg: at the same quality a JPEG is 6.5% smaller than with libjpeg-turbo (the median of 24 photos); the accurate DCT; thumbnails straight from the frame of a video, in its colours; a strict policy of ImageMagick and only the formats that are needed |

The numbers come from <!--n:asof-->our database of the ports of 19.12.2026, the tests of the publication of 19.12.2026 and the audit of the ELF files of the packages of 19.12.2026<!--/n-->; they are counted anew with each publication and each review of the ports.

## Quick start

As root on a FreeBSD 15 server (amd64):

```sh
fetch https://github.com/azsupport/php-src/releases/download/azbsd-ports/azbsd-ports.sh
sh azbsd-ports.sh --repo
pkg install -r azbsd php84 php84-fpm nginx
```

`azbsd-ports.sh --repo` takes the level of the processor, installs the key of the repository, writes
`/usr/local/etc/pkg/repos/azbsd.conf`, adds `PKG_RWHICH_DATABASE = NO;` to `/usr/local/etc/pkg.conf` when it has no such line
and runs `pkg update -r azbsd`; the same [by hand](#a-server-and-the-repository-azbsd).

## What it is

- **An overlay**: only our ports, on top of the official tree
  [freebsd-ports](https://github.com/freebsd/freebsd-ports) at a pinned commit,
  [`f8c5246e24`](https://github.com/freebsd/freebsd-ports/tree/f8c5246e242d8f7e119ad25c88342d6ce9957d93)
  (main of 02.12.2026; `ports_commit` in [`tools/build.sh`](tools/build.sh), moved to the
  latest main before a build: the latest versions of the ports, aZ). The ports
  framework takes it as `OVERLAYS`: `bsd.port.mk` includes
  [`Mk/bsd.overlay.mk`](Mk/bsd.overlay.mk), takes `Mk/Uses/<name>.mk` of the overlay
  before the official one, and a port of the overlay takes the place of the official
  port with the same origin.
- **Minimal hacks of the official ports**: each port starts from the official port of
  the right commit and changes only what is needed; its Makefile says why it differs.
- **The base of each PHP version**: the ports of its own commit (as
  [`freebsd/targets.conf`](https://github.com/azsupport/php-src/blob/master/freebsd/targets.conf)
  of azsupport/php-src); a port that is not at that commit comes from the ports of the
  nearest higher version that has it, or is written by us:

  | PHP | freebsd-ports |
  |---|---|
  | 5.6 | [`d2c06ef5efae`](https://github.com/freebsd/freebsd-ports/tree/d2c06ef5efae/lang/php56) |
  | 7.4 | [`036685c034ba`](https://github.com/freebsd/freebsd-ports/tree/036685c034ba/lang/php74) |
  | 8.1 | [`6002588334a9`](https://github.com/freebsd/freebsd-ports/tree/6002588334a9/lang/php81) |
  | 8.2 | [`438e512499a9`](https://github.com/freebsd/freebsd-ports/tree/438e512499a9/lang/php82) |
  | 8.3 | [`eb0100f974b6`](https://github.com/freebsd/freebsd-ports/tree/eb0100f974b6/lang/php83) |
  | 8.4 | [`1a235373d266`](https://github.com/freebsd/freebsd-ports/tree/1a235373d266/lang/php84) |
  | 8.5 | [`b786be424cfd`](https://github.com/freebsd/freebsd-ports/tree/b786be424cfd/lang/php85) |
  | 8.6 | [`f6b7c9879f09`](https://github.com/freebsd/freebsd-ports/tree/f6b7c9879f09/lang/php86) |

- **The source of PHP**: the release tarballs of the fork
  [azsupport/php-src](https://github.com/azsupport/php-src) (for 7.4:
  [`php-7.4.33-fbsd-20261104-397aa202.tar.xz`](https://github.com/azsupport/php-src/releases/download/freebsd-7.4-20261104-397aa202/php-7.4.33-fbsd-20261104-397aa202.tar.xz)),
  which carry the patches of the FreeBSD port and the PCRE2 the fork bundles: our ports
  of PHP and of its modules apply no patches of their own. The PECL extensions are not
  in them (aZ, 07.12.2026): each is a port of the archive of its release on GitHub,
  `<category>/phpXY-<name>` with its version in `Makefile.pecl`, its `distinfo` and its
  patches in `files/`, so that a new release of one builds again only its packages;
  the fork's builds of PHP with PECL extensions inside it take them from these ports
  ([`tools/pecl.sh`](https://github.com/azsupport/php-src/blob/master/tools/pecl.sh)). What the fork
  adds to PHP: security fixes for every version the same day (the releases of php-src
  for 8.2 to 8.6; for 5.6, 7.4 and 8.1 their last release and the fixes after it as
  patches, each naming where its code comes from, Remi Collet's backports among them,
  and for 5.6 our own too), the patches with which the old versions build and work with the compilers
  and libraries of FreeBSD 15 (GCC 14+, clang 16+, OpenSSL 3, libxml2 2.12+, bison
  3), a built-in OPcache and no extension loading as options
  ([its README](https://github.com/azsupport/php-src#readme)).
- **Faster PHP**: the cores, the Apache modules and the modules in C are built with
  GCC 16, with which the Zend VM keeps its registers in global register variables
  (the clang of the base system has none), and `-fno-semantic-interposition`:
  `Zend/bench.php` and `micro_bench.php` run 33–44% faster with PHP 7.4 than with clang
  19, 36–38% with 8.3 without OPcache (5–15% with its JIT), and mod_php gets as much
  ([the benchmark](https://github.com/azsupport/php-src#what-it-is), the line Speed);
  sqlite3, expat, lcms2 and xxhash of azbsd, Python 3.12 and Redis 8.2 with GCC too ([The
  libraries and programs with GCC](#the-libraries-and-programs-with-gcc)).
- PHP 5.6, 7.4, 8.1, 8.2, 8.3, 8.4, 8.5 and 8.6, for x86-64-v3 and x86-64-v2 (a CPU without
  AVX2: the release `azbsd15.1-amd64v2`).

## The packages

Names and origins as the ports, files at the paths of the ports:

| Package and origin | What |
|---|---|
| `<package of the library>`<br>its official origin | the shared libraries of the builds, a port each (aZ, 26.11.2026), at the origins of the official ports and under the names of their packages, with their epochs, in `/usr/local` in the place of the official packages (aZ, 14.12.2026; until then the packages `azbsd-<library>` of `azbsd/<library>` in `/usr/local/azbsd`), 43: `apr` (`devel/apr1`), `libargon2` (`security/libargon2`), `c-ares` (`dns/c-ares`), `dav1d` (`multimedia/dav1d`), `expat` (`textproc/expat2`), `libfmt` (`devel/libfmt`), `freetype2` (`print/freetype2`), `libgd` (`graphics/gd`), `gettext-runtime` (`devel/gettext-runtime`), `gmp` (`math/gmp`), `icu` (`devel/icu`), `lcms2` (`graphics/lcms2`), `libde265` (`multimedia/libde265`), `libevent` (`devel/libevent`), `libffi` (`devel/libffi`), `libheif` (`graphics/libheif`), `libiconv` (`converters/libiconv`), `libidn2` (`dns/libidn2`), `libltdl` (`devel/libltdl`), `libmaxminddb` (`net/libmaxminddb`), `libmcrypt` (`security/libmcrypt`), `libmemcached` (`databases/libmemcached`), `libpsl` (`dns/libpsl`), `libsodium` (`security/libsodium`), `libssh2` (`security/libssh2`), `liburcu` (`sysutils/liburcu`), `libuv` (`devel/libuv`), `libxml2` (`textproc/libxml2`), `libxslt` (`textproc/libxslt`), `libyaml` (`textproc/libyaml`), `libzip` (`archivers/libzip`), `mozjpeg` (`graphics/mozjpeg`), `libnghttp2` (`www/libnghttp2`), `oniguruma` (`devel/oniguruma`), `png` (`graphics/png`), `readline` (`devel/readline`), `libslang2` (`devel/libslang2`), `sqlite3` (`databases/sqlite3`), `svt-av1` (`multimedia/svt-av1`), `tidy-html5` (`www/tidy-html5`), `webp` (`graphics/webp`), `libx264` (`multimedia/libx264`), `xxhash` (`devel/xxhash`): its `lib` (shared, by the hints of ldconfig, no run path), `libdata/pkgconfig`, `include`, `bin/*-config`, its manifest `share/azbsd/interface/<library>.txt`, its licences in `share/licenses/<package>/`, `share/azbsd/versions/<library>.txt`; what our packages take of the library, not all of the official package (no libasprintf of gettext, libgmpxx of gmp, libturbojpeg of mozjpeg), with the SONAMEs of our builds (`libgd.so.3` of upstream, ICU 79, where the official packages have `libgd.so.6` and ICU 76); a package depends on those it links, each of them on those it needs and on `azbsd-services`. zlib and bzip2 are those of the base system; OpenSSL that of `openssl` (libssh2, libzip, libevent); brotli, zstd and lz4 are the ports `brotli`, `zstd` and `liblz4` (libzip takes `zstd`) |
| `azbsd-services`<br>`azbsd/services` | the trigger of the services, `share/pkg/triggers/azbsd-services.ucl` (at the end of `pkg upgrade`, the commands that restart the services it touched), which every library package depends on |
| `azbsd`<br>`azbsd/azbsd` | the static libraries of the builds, `/usr/local/azbsd/static`, for the special builds of `azbsd-ports.sh` of azsupport/php-src: frozen (aZ, 14.12.2026), not built and not published, `azbsd/azbsd/Makefile.frozen`; its confs (`files/deps.conf`, `files/deps/`, `files/curl*`) are those of the library ports and `ftp/curl` (a server that has the package can remove it, `pkg delete azbsd`) |
| `fontconfig`<br>`x11-fonts/fontconfig` | fontconfig 2.18.4 in the place of the official package, with its name and files in `/usr/local` (aZ, 26.11.2026), on `expat` and `freetype2` of this tree: for ImageMagick, cairo, pango and librsvg2 (`openjdk21` takes its headers to build only) |
| `curl`<br>`ftp/curl` | `bin/curl` and `libcurl.so.4`, in the place of the package of the port, with SCP and SFTP (libssh2 of azbsd, without the old algorithms of SSH: the MACs on MD5, 3DES, RC4, Blowfish, CAST; so are `ssh2` of PHP and the SFTP of `mc`); its `libcurl.so.4` is the libcurl of every package (the PHP module curl, git) |
| `curl-impersonate`<br>`ftp/curl-impersonate` | curl-impersonate 2.4.2, built from source: `curl-impersonate` and the wrappers `curl_<browser>` (the TLS, HTTP/2 and HTTP/3 handshakes of Chrome, Edge, Firefox, Safari and Tor Browser), `libcurl-impersonate.so` (for `py-curl-cffi`; not the libcurl of the other packages); BoringSSL, nghttp2 1.63.0, nghttp3 and ngtcp2 inside it (patched by upstream for the browsers), c-ares, libidn2 (IDN) and libpsl (PSL) of azbsd, brotli and zstd of `brotli` and `zstd`, zlib of the base system |
| `py312-curl-cffi`<br>`ftp/py-curl-cffi` | curl_cffi 0.17.0 for our `python312`, on the `libcurl-impersonate.so` of `curl-impersonate`: the impersonation of `yt-dlp` (`--impersonate`); the official port as it is, with `py312-cffi` and `py312-certifi` of this tree (below) |
| `ffmpeg`<br>`multimedia/ffmpeg` | `ffmpeg` and `ffprobe` with only the formats the video sites need; JPEG pictures also by the encoder `libjpeg` on `mozjpeg` (`files/ffmpeg/libjpeg-encoder.patch`): the formats of a screenshot straight from the frame of the video, one compression instead of the screenshot and its recompression by ImageMagick, the same bytes as ImageMagick writes from the same picture, the accurate DCT, the colours of the video |
| `imagemagick6`<br>`graphics/imagemagick6` | the programs of ImageMagick 6 by their usual names (`convert`, `identify`, ...); conflicts with `imagemagick7` and `imagemagick67` (`ImageMagick6` and `graphics/ImageMagick6` until 17.12.2026: [a server with ImageMagick, GraphicsMagick or p5-SNMP_Session](#a-server-with-imagemagick-graphicsmagick-or-p5-snmp_session)) |
| `imagemagick7`<br>`graphics/imagemagick7` | the programs of ImageMagick 7 (`magick` and the usual names linked to it); conflicts with `imagemagick6` and `imagemagick67` (`ImageMagick7` and `graphics/ImageMagick7` until 17.12.2026: [a server with ImageMagick, GraphicsMagick or p5-SNMP_Session](#a-server-with-imagemagick-graphicsmagick-or-p5-snmp_session)) |
| `imagemagick67`<br>`graphics/imagemagick67` | the programs of both: ImageMagick 7 as in `imagemagick7` and ImageMagick 6 with 6 at the end (`convert6`, `identify6`, ...); conflicts with `imagemagick6` and `imagemagick7` (`ImageMagick67` and `graphics/ImageMagick67` until 17.12.2026: [a server with ImageMagick, GraphicsMagick or p5-SNMP_Session](#a-server-with-imagemagick-graphicsmagick-or-p5-snmp_session)) |
| `libimagemagick6`<br>`graphics/libimagemagick6` | the libraries of ImageMagick 6 (`libMagickCore-6`, `libMagickWand-6` in `/usr/local/lib`), their headers, `.pc` files, `MagickWand-config` (`/usr/local/libexec/ImageMagick-6/bin`) and `etc/ImageMagick-6` with our policy; a dependency of `imagemagick6`, `imagemagick67` and the module imagick6 |
| `libimagemagick7`<br>`graphics/libimagemagick7` | the libraries of ImageMagick 7 (`libMagickCore-7.so`, `libMagickWand-7.so` in `/usr/local/lib`), their headers, `.pc` files and `MagickWand-config`, and `etc/ImageMagick-7` with our policy; a dependency of `imagemagick7`, `imagemagick67` and the module imagick7 |
| `graphicsmagick`<br>`graphics/graphicsmagick` | GraphicsMagick (`gm`) with the formats of our ImageMagick; its libraries in `/usr/local/lib`, which `gm` and the module gmagick link (`GraphicsMagick` and `graphics/GraphicsMagick` until 17.12.2026: [a server with ImageMagick, GraphicsMagick or p5-SNMP_Session](#a-server-with-imagemagick-graphicsmagick-or-p5-snmp_session)) |
| `mc`<br>`misc/mc` | Midnight Commander: the editor, the subshell, the charsets, SFTP; the screen of S-Lang of azbsd (the default of mc; no 200 ms of ESCDELAY of ncurses on an Esc), GLib of `glib`, libssh2 of azbsd, PCRE2 of `pcre2`; zip, 7z, rar and ISO images through `tar` of the base system (the names of a zip of Windows in CP866); fixes of mc after 4.8.33 ([`misc/mc/files/*.patch`](misc/mc/files), each with its source): the overflow of `%cd` with a long name in an archive, Reget spoiling the next files of a copy, the mouse with `TERM=xterm` (Gentoo) and a crash of a drag, the exit of the subshell on FreeBSD (NetBSD), the prompt of tcsh kept, a prompt with bytes not UTF-8, the descriptor of the subshell's pipe (Debian), "ls -l" lines with names of one byte (Alpine), ftp: reconnect after an idle timeout, the password of `~/.netrc`; copies that clone the blocks on ZFS (`copy_file_range`, upstream #5082); ours: none of mc's own lines (its cd, its init, the user menu) in the history of a tcsh subshell |
| `pcre2`, `pcre`<br>`devel/pcre2`, `devel/pcre` | PCRE2 10.49 and PCRE 8.45, the official ports: the PCRE of every package (PHP, Apache, git, wget, mc, MariaDB; nginx later) |
| `modsecurity3`, `yajl`<br>`security/modsecurity3`, `devel/yajl` | libmodsecurity 3.0.18 for `nginx-modsecurity3` (aZ, 03.12.2026; the connector ModSecurity-nginx 1.0.5: where `modsecurity` is on, nginx answers no Range requests and the rules see no compressed response body, as the messages of the packages say), on `libxml2` and `libmaxminddb` of this tree (one copy of each in the process of nginx), the libcurl of `ftp/curl` and PCRE2 of `devel/pcre2`, without LMDB, ssdeep, Lua and GeoIP 1; YAJL 2.1.0 (its JSON bodies) with the fix of CVE-2023-33460 the official port has not |
| `modsecurity-crs`<br>`security/modsecurity-crs` | OWASP CRS 4.31.0, the Core Rule Set for `modsecurity3` and `nginx-modsecurity3` (aZ, 03.12.2026; FreeBSD has no port of it): the rules, `crs-setup.conf` and the exclusion files in `/usr/local/etc/modsecurity/crs` (the settings and exclusions kept over updates), included from `modsecurity.conf` as its message says; its releases followed by `freebsd/upstream.conf` of `azsupport/php-src` |
| `git`<br>`devel/git` | git without Perl, Python, Tcl/Tk, gettext, the manual pages and git daemon; HTTPS through our `curl`, `git grep -P` with `pcre2` |
| `apache24`, `apache24-mod_maxminddb`<br>`www/apache24`, `www/mod_maxminddb` | Apache 2.4 with prefork only and the modules of the servers (cgi, env and headers too), no SSL; APR and libmaxminddb of azbsd |
| `apache24-mod_fastcgi`<br>`www/mod_fastcgi` | the FastCGI module of our Apache 2.4 (aZ, 19.11.2026): the official port as it is ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)) |
| `apache24-suexec`<br>`www/apache24-suexec` | suexec of our Apache 2.4 apart from it, for the one server that runs the CGI and FastCGI programs of its sites as their users (aZ, 19.11.2026): `libexec/apache24/mod_suexec.so` and `sbin/suexec` (setuid root, only the user `www` may run it) of the same Apache built with SUEXEC, on the httpd of `apache24`; the docroot `/var/www`, the rest the defaults of the ports |
| `memcached`, `memcached-openssl`<br>`databases/memcached`, `databases/memcached-openssl` | memcached without TLS, SASL and DTrace, libevent of azbsd; the variant with TLS; one of the two |
| `gearmand`, `gearmand-openssl`, `libgearman`<br>`devel/gearmand`, `devel/gearmand-openssl`, `devel/libgearman` | Gearman 2.2.0 with the fixes of master after it: the job server gearmand (the persistent queue in SQLite of azbsd; libevent of azbsd), its variant with TLS, one of the two; libgearman (the client library, with TLS) and the tools gearman and gearadmin, which the servers and the modules `phpXY-gearman` take |
| `manticore14`, `manticore14-columnar`, `manticore32`, `manticore32-columnar`, `manticore-lemmatizer`<br>`textproc/manticore14`, `textproc/manticore14-columnar`, `textproc/manticore32`, `textproc/manticore32-columnar`, `textproc/manticore-lemmatizer` | Manticore Search 14.7.6 (the last of the line 14) and 32.2.25 (the current line), one of the two: searchd with Galera (replication), indexer and the tools, an rc.d script with profiles; ICU of azbsd; their columnar, secondary and vector (KNN, embeddings) libraries; the dictionaries of the lemmatizers of both (de, en, ru, uk), a package of their own |
| `mariadb1011-server`, `mariadb1011-client`<br>`databases/mariadb1011-server`, `databases/mariadb1011-client` | MariaDB 10.11.20 (ahead of the official 10.11.19): of the engines of the options InnoDB only, no GSSAPI; the socket `/tmp/mysql.sock` compiled in and in `my.cnf` |
| `postgresql18-server`, `postgresql18-client`, `postgresql18-contrib` and their `-openssl`<br>`databases/postgresql18-server`, `-server-openssl`, `-client`, `-client-openssl`, `-contrib`, `-contrib-openssl` | PostgreSQL 18.7 in two chains, one of each component: without OpenSSL, and `-openssl` with that of `openssl` (pgcrypto and sslinfo only in `contrib-openssl`); the JIT of LLVM (`devel/llvm19`), ICU, LZ4, ZSTD, XML, `-O3 -funroll-loops`; no PAM, LDAP, GSSAPI, pl*, NLS, DTrace; the time zones of the base system; ICU, libxml2 and libxslt of azbsd, lz4 of `liblz4`, zstd of `zstd`, the readline of azbsd for psql (`readline`, not the libedit of the base system) |
| `llvm23`<br>`devel/llvm23` | LLVM 23.1.6, the compiler of the ports GCC does not build (clang and lld in the place of the clang 19 of the base system) and the LLVM of the JIT of PostgreSQL: the backend of X86, clang and lld only (no lldb, MLIR, OpenMP, Polly, Flang, compiler-rt, extra tools), libLLVM whole with its optimization, Release; no zstd |
| `gcc16`, `gcc16-libs`<br>`lang/gcc16`, `lang/gcc16-libs` | GCC 16.2.0 (the official port is at 16.1.0), C and C++ only, in two packages: `gcc16-libs` the run-time libraries alone (`libgcc_s`, `libstdc++`, `libatomic`, `libgomp` in `lib/gcc16`, for `arcconf`), `gcc16` the compiler (needs `gcc16-libs` and `binutils`, below): profiledbootstrap with LTO (bootstrap-lto-lean), Graphite, gmp, mpfr, mpc and isl built in; no Fortran, Objective-C, libgccjit, multilib, sanitizers, libitm, libquadmath, plugins, NLS; the CFLAGS of the build in every stage and library; the ports that build with GCC (PHP, Redis, Python, the GCC libraries of azbsd) build with it (the official `gcc16` until 26.11.2026) |
| `vsftpd-ext`, `vsftpd-ext-openssl`<br>`ftp/vsftpd-ext`, `ftp/vsftpd-ext-openssl` | vsftpd-ext with its rc.d script (its check of `/etc/inetd.conf` only where the file is there: a base without inetd has none), the fix of CVE-2021-3618 (ALPACA) of vsftpd 3.0.5, ours of CVE-2026-119567, CVE-2026-119568 and `deny_file`, and of Debian: `deny_file` by the real path (CVE-2015-1419), PAM modules that start processes, and of openSUSE: no stderr of a session on the FTP connection; the variant with SSL; one of the two |
| `3proxy`, `3proxy-openssl`<br>`net/3proxy`, `net/3proxy-openssl` | 3proxy 0.9.9.3 of the LTS line, ahead of the official 0.9.5 for its security fixes, with the names and paths of the official port; PAM, PCRE2 of `pcre2`, no TLS; the variant with TLS; one of the two |
| `postfix`, `postfix-mysql`<br>`mail/postfix`, `mail/postfix-mysql` | Postfix 3.11.7 with the options of aZ: EAI (SMTPUTF8, the ICU of azbsd), PCRE2 of `pcre2`, TLS (the OpenSSL of `openssl`) and TLSRPT (`libtlsrpt`); no LMDB, CDB, blocklistd, LDAP, Cyrus SASL; the variant with the MySQL maps (the client of `mariadb1011-client`); one of the two; the package installs `/usr/local/etc/mail/mailer.conf` (Postfix for `sendmail`, `mailq` and `newaliases` of mailwrapper) when there is none, and leaves one that is there as it is (aZ, 19.11.2026) |
| `dovecot`, `dovecot-mysql`<br>`mail/dovecot`, `mail/dovecot-mysql` | Dovecot 2.3.21.1, the branch 2.3 as long as upstream supports it, with the options of aZ: no GSSAPI, LDAP, libwrap, FTS, Lua, LZ4; zstd of `zstd`; the variant with the SQL driver of MySQL; one of the two; the security fixes after 2.3.21.1 of Ubuntu noble and RHEL 10 |
| `redis82`, `redis82-openssl`<br>`databases/redis82`, `databases/redis82-openssl` | Redis 8.2.11 (the line of 8.x with the long support of upstream), without the modules: JEMALLOC on (its own jemalloc: active defragmentation), no TLS; the variant with TLS (the OpenSSL of `openssl`); one of the two; the configurations of aZ: `redis.conf.sample` (the main cache), `redis-session.conf.sample` (PHP sessions), on 127.0.0.1, without snapshots |
| `mongodb80`<br>`databases/mongodb80` | MongoDB 8.0.40 Community (the database of Rocket.Chat 8.9 and 9.1; the official port: 8.0.38, without the fixes of 25 CVE of MongoDB Server): ThinLTO, `-O3` and the `-march` of the level, the AVX2 of SpiderMonkey by the level (no NOAVX), no debug symbols; the allocator of the system, no libunwind; OpenSSL of `openssl`, curl of `ftp/curl`; a build the time of a run stopped goes on in the next run (the disk cache of Bazel) |
| `mongodb-tools`<br>`databases/mongodb-tools` | the MongoDB Database Tools 100.20.1: bsondump, mongodump, mongoexport, mongofiles, mongoimport, mongorestore, mongostat, mongotop; TLS on (crypto/tls of Go), SASL and docs off; GOAMD64 by the level, `-trimpath`, `-s -w` |
| `nginx`, `nginx-stream`, `nginx-image-filter`, `nginx-lua`, `nginx-stream-lua`, `nginx-vts`, `nginx-cache-purge`, `nginx-testcookie`, `nginx-dav`, `nginx-dav-ext`, `nginx-vod`, `nginx-passenger`, `nginx-modsecurity3`<br>`www/nginx`, `www/nginx-stream`, `www/nginx-image-filter`, `www/nginx-lua`, `www/nginx-stream-lua`, `www/nginx-vts`, `www/nginx-cache-purge`, `www/nginx-testcookie`, `www/nginx-dav`, `www/nginx-dav-ext`, `www/nginx-vod`, `www/nginx-passenger`, `www/nginx-modsecurity3` | nginx 1.31.11, the mainline (`nginx-devel*` and `www/nginx-devel*` until 07.12.2026: [a server with nginx-devel](#a-server-with-nginx-devel)), with brotli, headers-more and geoip2 built in (`--with-compat`); stream, image_filter, Lua (LuaJIT), VTS, cache_purge, testcookie, WebDAV (DAV, dav-ext), VOD (nginx-vod-module 1.11.3, HLS and DASH on the fly, without FFmpeg) and Phusion Passenger 6.3.0 (its agent of `ruby34-passenger-nginx`) as packages of their own (`load_module`) |
| `lua51-vips`, `lua51-base64`<br>`graphics/lua51-vips`, `converters/lua51-base64` | lua-vips 1.1-12 and lbase64 1.5.3 for the LuaJIT of nginx (`share/lua/5.1`) |
| `aria2`, `aria2-ssh2`<br>`www/aria2`, `www/aria2-ssh2` | aria2 1.37.0: Metalink and XML-RPC (libxml2 of azbsd), asynchronous DNS (c-ares of azbsd), BitTorrent, HTTPS (the OpenSSL of `openssl`), the event poll kqueue; no libuv, no SQLite (the cookies of the browsers), no NLS, no static build; SFTP (libssh2 of azbsd) only in `aria2-ssh2`, one of the two |
| `php56-composer` … `php86-composer`<br>`devel/php56-composer` … `devel/php86-composer` | Composer 2.11.4 (for PHP 5.6 2.2.34, its LTS line) as `bin/composerXY`, which runs it with `bin/phpXY`: one for each PHP, side by side |
| `bind920`, `bind-tools`<br>`dns/bind920`, `dns/bind-tools` | BIND 9.20: the DNS server `named` with TCP Fast Open, no GSSAPI, DNSTAP, LMDB and statistics channels; dig, host, nslookup, delv, nsupdate and the DNSSEC tools, with IDN |
| `unbound`<br>`dns/unbound` | Unbound 1.26.3, the validating, recursive and caching DNS resolver, in the place of local_unbound of the base system (aZ, 20.11.2026): the resolver of the server itself, with ECDSA, libevent, threads and TCP Fast Open; the rc.d script unbound |
| `vips`<br>`graphics/vips` | libvips 8.19 for the Lua scripts of nginx that convert images on the fly: JPEG (mozjpeg), PNG, WebP, HEIC (load), AVIF (load and save), GIF, with ICC profiles, EXIF and SIMD (Highway); `vips`, `vipsthumbnail`, `vipsheader`, `vipsedit` |
| `glib`, `libexif`, `cgif`, `libimagequant`, `highway`<br>`devel/glib20`, `graphics/libexif`, `graphics/cgif`, `graphics/libimagequant`, `devel/highway` | the libraries of `vips` (GLib of `mc` too, libimagequant of the libgd of azbsd too: LIQ, the palette of `imagegif()` and `imagetruecolortopalette()` of PHP 5.6 to 8.4; GPLv3 or later): GLib 2.90 shared, without introspection, NLS, documents and manual pages, on libffi, libintl and libiconv of azbsd and PCRE2 of `pcre2`; the others the official ports as they are (libexif without NLS). The packages on GLib (`vips`, `cairo`, `harfbuzz`, `pango`, `librsvg2-rust`, `fusefs-sshfs`) without the official `gettext-runtime` that `USE_GNOME=glib20` adds (aZ, 26.11.2026: none of them but `vips` links a libintl, and `vips` that of azbsd) |
| `rocketchat89`<br>`net-im/rocketchat89` | Rocket.Chat 8.9.2, the Meteor bundle on our node24 (`/usr/local/www/rocketchat89`, rc script `rocketchat89`, the user `rocketchat`; `rocketchat8` until 07.12.2026), its npm modules checked against the advisory database of npm and fixed as aZ agreed, every native module built here (sharp on a libvips 8.18.8 of its own, static in it) |
| `rocketchat91`<br>`net-im/rocketchat91` | Rocket.Chat 9.1.0 as `rocketchat89` (aZ, 03.12.2026): the Meteor bundle on our node24 (`/usr/local/www/rocketchat91`, rc script `rocketchat91`, the user `rocketchat`), its npm modules checked against the advisory database of npm and fixed within the ranges of the modules that need them, every native module built here (argon2, bcrypt, isolated-vm, deasync, sodium-native, gc-stats, pinyin, esbuild 0.28.2, sharp on a static libvips 8.18.8); MongoDB 8.0 as a replica set |
| `youtrack`<br>`www/youtrack` | YouTrack Server of JetBrains, which ships it as a Docker image alone: no file of JetBrains in the package, only the command `youtrack` (`fetch`, `upgrade`, `versions`: the version from Docker Hub on the server, its sha256 checked, as it is in `/usr/local/youtrack/<version>`) and the rc script `youtrack` (the user `youtrack`, the Java of `youtrack_java`: our `openjdk21`), the data in `/var/db/youtrack`; no text recognition on FreeBSD |
| `tiff`, `harfbuzz`, `fribidi`, `pixman`, `cairo`, `pango`, `librsvg2-rust`, `libultrahdr`<br>`graphics/tiff`, `print/harfbuzz`, `converters/fribidi`, `x11/pixman`, `graphics/cairo`, `x11-toolkits/pango`, `graphics/librsvg2-rust`, `graphics/libultrahdr` | the libraries of the libvips of sharp in `rocketchat89` and `rocketchat91` that `vips` does not take (TIFF, text, SVG, Ultra HDR), shared, with the options of sharp-libvips: no X11, documents, NLS, tests, introspection, tools |
| `dejavu`<br>`x11-fonts/dejavu` | the DejaVu fonts 2.37 (the letters of the avatars of `rocketchat89` and `rocketchat91`, the text of ImageMagick and Java), the official port with `USES=fonts:fc` (aZ, 26.11.2026): fc-cache of fontconfig to run it and when it installs, no mkfontscale (X11) |
| `qt-faststart`<br>`multimedia/qt-faststart` | qt-faststart (the moov atom of an MP4 first), back for compatibility: the official port expired on 30.06.2022 |
| `yt-dlp`<br>`www/yt-dlp` | yt-dlp at the latest release of GitHub, not at the version of the official port (aZ, 12.11.2026): [`yt-dlp-update.yml`](.github/workflows/yt-dlp-update.yml) looks every 6 hours, takes a new release into the port by itself (and its `yt-dlp-ejs`), builds it and publishes it when nothing else differs from the release ([yt-dlp from GitHub](#yt-dlp-from-github)); with our `ffmpeg` and, by the option IMPERSONATE (on by default, aZ, 16.11.2026), our `py312-curl-cffi` for `--impersonate`; node of `node24` the JavaScript runtime by default (two patches of ours: yt-dlp enables deno alone; aZ, 26.11.2026), its Python packages of this tree (below) |
| `py312-yt-dlp-ejs`, `py312-brotli`, `py312-certifi`, `py312-mutagen`, `py312-pycryptodomex`, `py312-requests`, `py312-charset-normalizer`, `py312-idna`, `py312-pysocks`, `py312-urllib3`, `py312-websockets`, `py312-cffi`, `py312-pycparser`<br>`www/py-yt-dlp-ejs`, `archivers/py-brotli`, `security/py-certifi`, `audio/py-mutagen`, `security/py-pycryptodomex`, `www/py-requests`, `textproc/py-charset-normalizer`, `dns/py-idna`, `net/py-pysocks`, `net/py-urllib3`, `devel/py-websockets`, `devel/py-cffi`, `devel/py-pycparser` | the Python packages of `yt-dlp` and `py312-curl-cffi` on our `python312` (aZ, 26.11.2026: «Делаем его самодостаточным — лишние зависимости убираем, нужные собираем у нас.»): the official ports as they are ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), `py312-brotli` on the brotli of `brotli` and `py312-cffi` on the libffi of azbsd, requests and urllib3 with SOCKS (PySocks); `py312-yt-dlp-ejs` ours: the scripts of yt-dlp-ejs 0.8.0 built, as the wheel of PyPI has them (the official port builds them with deno and runs them with it; aZ, 26.11.2026 13:40), run by node of `node24` |
| `gallery-dl`<br>`www/gallery-dl` | gallery-dl at the latest release of GitHub, not at the version of the official port (aZ, 04.12.2026), as `yt-dlp`: [`gallery-dl-update.yml`](.github/workflows/gallery-dl-update.yml) looks every 6 hours, takes a new release into the port by itself (its sdist of PyPI, with the SHA-256 PyPI gives), builds it and publishes it when nothing else differs from the release ([gallery-dl from GitHub](#gallery-dl-from-github)); otherwise the official port as it is, its configuration file of the system `/usr/local/etc/gallery-dl.conf`, on our `py312-requests` (above), `python312` and `py312-sqlite3` (below) |
| `node24`, `node24-npm`, `node24-yarn`, `node24-corepack`<br>`www/node24`, `www/npm-node24`, `www/yarn-node24`, `www/corepack-node24` | Node.js 24.22.3 (for yt-dlp, Kibana 6 and OpenSearch Dashboards 2.17 and 2.19; the security release of 11.11.2026, ahead of the official port at 24.22.2) with npm, Yarn 1 and corepack: `node` on c-ares, ICU, nghttp2, libuv and SQLite of azbsd, brotli and zstd of `brotli` and `zstd`, the OpenSSL of `openssl` (with the CA store of the base system) and zlib of the base system and the libraries below; no DTrace; npm and Yarn the official ports as they are, corepack ours (node24-corepack: 0.37 runs on Node 22 and 24 only, Node 18 gets node18-corepack; one of the two) |
| `node18`, `node18-npm`, `node18-yarn`, `node18-corepack`<br>`www/node18`, `www/npm-node18`, `www/yarn-node18`, `www/corepack-node18` | Node.js 18.20.8, the last 18.x (end of life since 30.04.2025), for a legacy project, back in the ports (the official port went on 2025-09-03), with npm 10.9.10 and corepack 0.33.0 (the last ones for Node 18) and Yarn 1.22.19 (that of `node24-yarn`): `node` on c-ares, ICU, nghttp2 and libuv of azbsd, brotli of `brotli`, llhttp 9.4.3 of `www/llhttp` and the OpenSSL of `openssl` and zlib of the base system; the fixes of the vulnerabilities after the end of life as SUSE carries them for its nodejs18 18.20.8 (SLE 15 SP4 LTSS; with llhttp 9) and, backported, those of the Node.js 22 and 24 security releases of October and November 2026 (dns, http.Agent, tls.checkServerIdentity, https.Agent, zlib, crypto in startup snapshots; the fixes of the TLS and HTTP/2 code, for servers too; the eMudhra/emSign intermediates of compromised keys refused in every chain), with undici 6.29.1 of Node.js 22.23.4 in the place of 5.29.0 (the list, and what is left out and why, in `www/node18/Makefile`); npm with the fix of CVE-2026-9496 (that of pacote 21.5.1) in both its pacote and with brace-expansion 2.1.8, ip-address 10.7.6, picomatch 4.0.7 and postcss-selector-parser 7.1.8 of the npm registry in the place of the 2.0.2, 10.1.0, 4.0.3 and 7.1.1 it bundles (their 17 CVEs, and those of glob, minimatch and sigstore, not taken: fixed only in a new major version, in `www/npm-node18/Makefile`); one of `node18` and `node24`, with their npm, yarn and corepack (`pkg install node18 node18-npm node18-yarn` takes those of node24 away; not with `kibana68`, which needs node24) |
| `libada`, `llhttp`, `nbytes`, `libnghttp3`, `libngtcp2`, `simdjson`, `uvwasi`, `hdr_histogram`<br>`devel/libada`, `www/llhttp`, `www/nbytes`, `www/libnghttp3`, `net/libngtcp2`, `devel/simdjson`, `devel/uvwasi`, `graphics/hdr_histogram` | the libraries that Node.js bundles, as ports of this tree (aZ, 11.11.2026): the official ports as they are, `uvwasi` ours on the libuv of azbsd, `libada` ours: ada 4.1.1 ahead of the official 3.4.4 (aZ, 16.11.2026: 4.0.0, the one of Node.js 24.22.3; 22.11.2026: 4.1.1, its memory safety fixes) |
| `python312`, `py312-sqlite3`, `mpdecimal`, `python3`<br>`lang/python312`, `databases/py-sqlite3`, `math/mpdecimal`, `lang/python3` | Python 3.12, the default Python of the ports tree, under the names of the official packages (aZ, 11.11.2026), so that the `py312-*` packages of the FreeBSD repository install over it and use it: the options of the official package (LTO, PYMALLOC, IPV6) but NLS (off, as everywhere: 16.11.2026), libffi, expat and readline of azbsd, OpenSSL of `openssl`, ncurses, zlib, bzip2 and liblzma of the base system, libmpdec of `mpdecimal` (the official port as it is); its module sqlite3, `py312-sqlite3`, on the SQLite of azbsd; no gdbm and tkinter; `python3` the official meta port as it is (`bin/python3` and the other links to Python 3.12) |
| `ruby34`, `ruby34-gems`, `ruby34-bundler`, `ruby34-rake`, `ruby34-etc`, `ruby34-logger`, `ruby34-rack`, `ruby34-rackup`, `ruby34-passenger-nginx`<br>`lang/ruby34`, `devel/ruby-gems`, `sysutils/rubygem-bundler`, `devel/rubygem-rake`, `devel/rubygem-etc`, `devel/rubygem-logger`, `www/rubygem-rack`, `www/rubygem-rackup`, `www/rubygem-passenger` | Ruby 3.4.13 (the fixes of Regexp and String of 18.11.2026, before the ports tree has it), the default Ruby of the ports tree, under the names of the official packages (aZ, 20.11.2026), ours: GMP and YJIT on, RDOC off, libffi, GMP and libyaml of azbsd, no libunwind; RubyGems 4.0.24, Bundler 4.0.24 (`bundle`; the port of Ruby leaves it out) and the gems Passenger needs, the official ports as they are; Phusion Passenger 6.3.0 for nginx (the agent of `nginx-passenger`), ours: the flavor nginx alone, without APR, on the libcurl of our `curl`, the anonymous telemetry of its agent off unless the configuration turns it on (`passenger_disable_anonymous_telemetry off;` in nginx.conf; the patch of the official port changes only the default the configuration reports), and so its daily check for security updates, which sends Phusion the versions of Passenger and nginx (`passenger_disable_security_update_check off;`; the official port leaves it on) |
| `gmake`, `pkgconf`, `rust`<br>`devel/gmake`, `devel/pkgconf`, `lang/rust` | GNU make 4.4.1, pkgconf 3.0.9 and Rust 1.99.1 for the servers, where the native extensions of gems build with them (aZ, 20.11.2026): the official ports as they are ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), gmake without NLS, pkgconf without the docs, Rust with LTO (ThinLTO of rustc and its LLVM), without SOURCES, WASM, the docs, GDB and PORT_LLVM; the builds of this tree take the official packages of the three as their build tools (`AZBSD_TOOLS_OFFICIAL` of [`tools/build.sh`](tools/build.sh)) |
| `meson`, `ninja`<br>`devel/meson`, `devel/ninja` | Meson 1.12.1 and Ninja 1.13.2 for the servers and for Python (aZ, 16.12.2026): the official ports as they are ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), meson on our `python312`, ninja what it runs with (with the completions of bash and zsh, without the docs); the distfile of meson is also the one the builds of [`tools/ubuntu`](tools/ubuntu) take, from `https://src.azbsd.com`; the builds of this tree take the official packages of the two as their build tools (`AZBSD_TOOLS_OFFICIAL` of [`tools/build.sh`](tools/build.sh): `USES=meson`, `USES=ninja`) |
| `automake`, `autoconf`, `autoconf-switch`, `m4`<br>`devel/automake`, `devel/autoconf`, `devel/autoconf-switch`, `devel/m4` | GNU automake 1.20, autoconf 2.73 (with the scripts of autoconf-switch) and m4 1.4.21: the official ports as they are ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), INFO and NLS off; automake ours since the `Mk/Uses/autoreconf.mk` of a pin wanted an automake the official packages did not have yet (19.11.2026), autoconf, autoconf-switch and m4 what it runs with (aZ, 26.11.2026: «Делаем его самодостаточным — лишние зависимости убираем, нужные собираем у нас.»); the builds of this tree take the official packages of these three as their build tools (`AZBSD_TOOLS_OFFICIAL` of [`tools/build.sh`](tools/build.sh): phpize of every PHP module, `USES=autoreconf`), automake ours |
| `binutils`<br>`devel/binutils` | GNU binutils 2.44 (with gold), the `as` and `ld` of `gcc16` (aZ, 26.11.2026): the official port ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)) in the flavor native, INFO, ELFU and RELRO off, without zstd (the compression of debug sections, which our builds do not have), the zlib of the base system; the builds of this tree take the official package as their build tool (`AZBSD_TOOLS_OFFICIAL`: `USE_BINUTILS` of `USES=azgcc`) |
| `erlang-runtime28`, `rabbitmq`<br>`lang/erlang-runtime28`, `net/rabbitmq` | RabbitMQ 4.4.1 on Erlang/OTP 28.5 (aZ, 20.11.2026): the official ports as they are ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), Erlang 28.5.0.10 ahead of the pin (a port of this tree with the official Makefile of e700b9a6ca, for its security fixes) with KQUEUE, OPENSSL (the crypto of `openssl`) and SHARING, without CHUNKS, CORBA, SCTP, DTrace, Java, ODBC and WX |
| `procmail`<br>`mail/procmail` | procmail at the master of upstream (BuGlessRB/procmail at 8b379c4, 12.08.2026: v3.24 and the 13 commits after it, the hardening of its memory safety of 2026 among them; 3.24.260812), the local delivery with its filters (aZ, 20.11.2026; the master: aZ, 21.11.2026), ours: of the patches of the official port for 3.22 those 3.24 still needs (paths, the build) |
| `py312-pip`, `py312-wheel`, `py312-packaging`, `py312-supervisor`<br>`devel/py-pip`, `devel/py-wheel`, `devel/py-packaging`, `sysutils/py-supervisor` | for our `python312`: pip 26.3.1, ahead of the official 23.3.2 (CVE-2025-8869: its own unpacking of tar archives does not check where symbolic links point); wheel, packaging and supervisor, the official ports as they are |
| `py312-spf-engine`, `py312-pyspf`, `py312-authres`, `py312-pymilter`, `py312-dnspython`, `libmilter`<br>`mail/py-spf-engine`, `mail/py-pyspf`, `mail/py-authres`, `mail/py-pymilter`, `dns/py-dnspython`, `mail/libmilter` | the SPF policy server of Postfix (`policyd-spf`) and `pyspf-milter` with what they need, on our `python312` (aZ, 19.11.2026): the official ports as they are ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), `py312-pymilter` on the libmilter of `mail/libmilter` (its default), not the one of a base system that may be built without sendmail; `py312-dnspython` with IDNA (IDNA 2008 for the internationalized domains of the SPF checks, on `py312-idna`), without DNSSEC, DOH, DOQ and TRIO (26.11.2026: pyspf asks the resolver of the system, which validates DNSSEC itself, and DNS over HTTPS and QUIC and trio are of no use to it, while they would take py-cryptography, aioquic and the stack of httpx) |
| `opendkim`<br>`mail/opendkim` | the DKIM milter of Postfix (aZ, 19.11.2026): the official port ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)) with FILTER (the milter, rc.d `milter-opendkim`) on the libmilter of `mail/libmilter`, the stock resolver of the base system in the place of UNBOUND (no `unbound`), no LUA; the other options off, as in the official default |
| `opendmarc`, `public_suffix_list`<br>`mail/opendmarc`, `dns/public_suffix_list` | the DMARC milter of Postfix (aZ, 16.12.2026): the official ports ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)); `opendmarc` 1.4.2 with its options SPF and DOCS off: no SPF check of its own and no libspf2 (the SPF result is the first `Received-SPF` field, the one `policyd-spf` prepends), on the libmilter of `mail/libmilter`, without the Perl scripts of the aggregate reports and so without Perl and a client of MySQL at run time, with the fixes of upstream develop since 1.4.2 (CVE-2024-25768 and others, the parsers of the ARC fields, a DMARC record, the From field, strict alignment) and ours (the bounds of its parser of the `Authentication-Results` fields); the `Authentication-Results` fields that come from outside are to be removed before it by Postfix (`header_checks`, RFC 8601 section 5); `public_suffix_list`: the list of Mozilla for the organizational domain (RFC 7489 6.6.3), its date as the version (261031) |
| `proxychains-ng`<br>`net/proxychains-ng` | programs through a chain of SOCKS and HTTP proxies (`proxychains`; aZ, 19.11.2026): the official port as it is |
| `rtorrent`, `libtorrent`<br>`net-p2p/rtorrent`, `net-p2p/libtorrent` | the BitTorrent client in the console with its library (aZ, 19.11.2026): the official ports as they are ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), XML-RPC on the tinyxml2 inside rtorrent, kqueue, the OpenSSL of `openssl`, the libcurl of our `curl` |
| `vm-bhyve`, `bhyve-firmware`, `edk2-bhyve`, `grub2-bhyve`<br>`sysutils/vm-bhyve`, `sysutils/bhyve-firmware`, `sysutils/edk2`, `sysutils/grub2-bhyve` | the manager of the virtual machines of bhyve, vm-bhyve 1.7.5 (aZ, 19.11.2026): the official ports ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), vm-bhyve with BHYVE_FIRMWARE (UEFI guests: the edk2-bhyve of `sysutils/edk2`), GRUB2_BHYVE (guests booted by grub: `grub2-bhyve`), TMUX (the consoles of the guests in tmux) and EXAMPLES (the templates of guests: `vm init` copies their `default.conf` into `.templates`) |
| `amnezia-tools`, `amnezia-kmod`<br>`net/amnezia-tools`, `net/amnezia-kmod` | `awg`, `awg-quick` and the rc.d script `amnezia` of AmneziaWG (WireGuard with its anti-detection; aZ, 19.11.2026) and its kernel module `if_amn`: the official ports as they are; the module built against the sources of the kernel of the release (gitup of `releng/15.1` in the build), one for GENERIC and the kernel of aZ; no `amneziawg-go`, which `awg-quick` runs only without the module |
| `virtualbox72`, `virtualbox72-kmod`, `virtualbox72-additions`<br>`emulators/virtualbox72` (flavor nox11), `emulators/virtualbox72-kmod`, `emulators/virtualbox72-additions` (flavor nox11) | VirtualBox 7.2.22 without a desktop (aZ, 20.11.2026): the official ports `emulators/virtualbox-ose-72`, `-kmod-72` and `-additions-72` ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk); our directories had their names until 07.12.2026); VirtualBox (`VBoxManage`, `VBoxHeadless`, `VBoxSVC`, the rc.d scripts `vboxheadless` and `vboxwatchdog`) with AIO, TPM, UDPTUNNEL and VNC (the extension pack VNC), without PYTHON, R0LOGGING, VBOXIMG, VDE and WEBSERVICE (ALSA, DBUS, DEBUG, DOCS, GUESTADDITIONS, NLS, PULSEAUDIO, QT6 and X11 are not in nox11), on libjpeg (mozjpeg), libpng and libxml2 of azbsd and the libcurl of our `curl`, with libvpx, libogg, libvorbis, libtpms and libvncserver of this tree (below; aZ, 26.11.2026, until then the official packages); the kernel modules `vboxdrv`, `vboxnetflt` and `vboxnetadp` (the rc.d script `vboxnet`) with VIMAGE, without DEBUG and INVARIANTS, built against the sources of the kernel of the release (gitup of `releng/15.1` in the build), one for GENERIC and the kernel of aZ; the Guest Additions of a FreeBSD guest (`vboxguest`, `vboxvfs`, `VBoxService`, `VBoxControl`), without X11, DBUS and DEBUG |
| `libogg`, `libvorbis`, `libvpx`, `libtpms`, `libvncserver`, `lzo2`, `libgcrypt`, `libgpg-error`<br>`audio/libogg`, `audio/libvorbis`, `multimedia/libvpx`, `sysutils/libtpms`, `net/libvncserver`, `archivers/lzo2`, `security/libgcrypt`, `security/libgpg-error` | the libraries of `virtualbox72` (aZ, 26.11.2026: «Делаем его самодостаточным — лишние зависимости убираем, нужные собираем у нас.»): libogg 1.3.6, libvorbis 1.3.7 and libvpx 1.17.0 (its recording), libtpms 0.10.3 (TPM, on the OpenSSL of `openssl`; ahead of the pin: a port of this tree with the official Makefile of 3c9affb17b35, for its vulnerabilities), LibVNCServer 0.9.15 (VNC: with Libgcrypt 1.12.5 (ahead of the pin: a port of this tree with the official Makefile of cb0eeb70ab, for the fixes of its random numbers), libgpg-error 1.61 and LZO 2.10, the OpenSSL of `openssl`, libpng and libjpeg of azbsd); the official ports as they are ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), without their docs |
| `axel`, `dmidecode`, `smartmontools`<br>`ftp/axel`, `sysutils/dmidecode`, `sysutils/smartmontools` | axel 2.17.14 (downloads over several connections), dmidecode 3.7 (the SMBIOS tables), smartmontools 7.5 (`smartctl`, `smartd`; aZ, 19.11.2026): the official ports as they are, without NLS and DOCS |
| `stunnel`<br>`security/stunnel` | stunnel 5.82, the TLS wrapper of plain network services (aZ, 19.11.2026): the official port ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)) with IPV6 and the PTHREAD model of threads, without FIPS, LIBWRAP (TCP wrappers), the FORK and UCONTEXT models and the docs (aZ, 23.11.2026); the OpenSSL of `openssl`, the rc.d script `stunnel`; without `bin/stunnel3`, the Perl wrapper of the command line of stunnel 3.x (Perl only builds it; aZ, 23.11.2026) |
| `openssl`<br>`security/openssl` | OpenSSL 3.5.10, the long-term support branch (upstream support to 08.04.2030), for the packages of this tree in the place of the OpenSSL of the base system (aZ, 12.12.2026): the ports of this tree that need SSL take it (`USES=ssl`, `DEFAULT_VERSIONS ssl=openssl`), `azbsd` and `curl` too; certificate compression (RFC 8879) with `brotli` and `zstd` of this tree and zlib of the base system, KTLS, `ec_nistp_64_gcc_128`, the legacy provider (RC4 of the PHP sites), otherwise the options of the base system (no ARIA, IDEA, MDC2, SM2, SM3, SM4), no CAPI engine; less code than the base system: no SCTP, TLS 1.0, TLS 1.1, DTLS 1.0, NPN, deprecated elliptic curves of TLS, GOST and Certificate Transparency (aZ, 12.12.2026); the libraries of the official port (`libcrypto.so.17`, `libssl.so.17`, the symbol versions of upstream, which those of the base system do not share), OPENSSLDIR `/etc/ssl` of the base system (its `openssl.cnf`, the certificates of certctl); no static libraries (those of `openssl-static`, for `pkg` alone); the fix of openSUSE for a NULL read in `ocsp_find_signer_sk()` |
| `openssl-static`<br>`security/openssl-static` | the static `libssl.a` and `libcrypto.a` of `openssl` (the same Makefile, version, options and patch) and their headers, in `lib/openssl-static` and `include/openssl-static`, for `pkg`, which links them in (aZ, 14.12.2026): a package to build with, not for the servers |
| `libarchive`<br>`archivers/libarchive` | libarchive 3.8.11, the release of the official port, for `pkg`, which links its `libarchive.a` in (aZ, 13.12.2026 and 14.12.2026): on the OpenSSL of `openssl`, `zstd` and the GNU libiconv of `libiconv`, liblzma, libbz2 and libz of the base system; no lz4, xar, LZO, Nettle, libb2, no programs (tar, cpio and unzip of the base system); `libarchive.so.13` and `libarchive.a` (the libarchive 3.8.7 of the base system lacks the fixes of the reader of tar of 3.8.8 to 3.8.11) |
| `libiconv-static`<br>`converters/libiconv-static` | the GNU libiconv of `libiconv` (the same release and patches) as the static `libiconv.a`, PIC, in `lib/libiconv-static`, for the `libarchive.a` of `pkg` (aZ, 14.12.2026): a package to build with, not for the servers |
| `brotli`<br>`archivers/brotli` | Brotli 1.2.1 (the release of the bundled curl of `azbsd`), the shared `libbrotlicommon`, `libbrotlidec` and `libbrotlienc` of the packages of this tree in the place of those of `azbsd`, which keeps them static only (aZ, 12.12.2026): the official port with its option STATIC (the archives `libbrotli*.a` too, which `pkg` links in under the static OpenSSL of `openssl-static`), with its program `brotli` |
| `zstd`<br>`archivers/zstd` | Zstandard 1.6.0 (the release of the bundled curl of `azbsd`), the shared `libzstd` of the packages of this tree in the place of that of `azbsd`, which keeps it static only (aZ, 12.12.2026): the official port of 1.6.0 built by the clang 19 of the base system (it decompresses faster than with clang 23 and GCC 16), with the legacy formats 0.5 to 0.7, with `.lz4` in the program `zstd` (the lz4 of `liblz4`) |
| `liblz4`<br>`archivers/liblz4` | LZ4 1.11.1, the shared `liblz4` of the packages of this tree in the place of that of `azbsd`, which keeps it static only (aZ, 12.12.2026): the official port as it is, built by the clang 19 of the base system (it decompresses faster than with clang 23 and GCC 16), with its program `lz4` |
| `pkg`<br>`ports-mgmt/pkg` | pkg 2.9.4, the package manager of the servers (aZ, 12.12.2026: no official package on the servers, pkg among them), static by design on the OpenSSL and the libarchive of this tree (aZ, 14.12.2026): the official port ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)); `pkg`, `pkg-static` and `libpkg.so.4` with the static OpenSSL of `openssl-static`, `libarchive.a` of `libarchive`, `libiconv.a` of `libiconv-static`, `libzstd.a` of `zstd` and the archives of `brotli` linked in, their symbols hidden, so that the package depends on no package, as the official one (pkg(7) bootstraps it alone, pkg upgrades itself first and alone) and one OpenSSL, ours, is in the process of pkg; `pkg` and `libpkg.so.4` need the libraries of the base system alone (liblzma, libbz2, libz, libmd, libutil, libelf), `pkg-static` none; SQLite, libucl and Lua bundled, as the official package; on a server with the repository `azbsd` `pkg upgrade` puts it in the place of the official one before anything else (pkg updates itself first, then starts again); the builds of this tree keep the official package for the packaging of every port (`AZBSD_TOOLS_OFFICIAL` in [`tools/build.sh`](tools/build.sh)) |
| `github-act-runner`, `gh`<br>`devel/github-act-runner`, `devel/gh` | the self-hosted runner of GitHub Actions in Go, github-act-runner 0.13.0 of ChristopherHX (aZ, 20.11.2026: the builds in a jail of FreeBSD; the runner of GitHub, actions/runner, has no FreeBSD build), and gh 2.103.3, the command line tool of GitHub (the steps of those builds call `gh api`): the official ports as they are ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)); github-act-runner with cgo, a PIE (the official port: a static binary, CGO_ENABLED=0), both built by our `go127` (`Mk/Uses/azgo.mk`), gh on the git of `devel/git`, its telemetry off unless the user turns it on (the patch of Fedora and the default `disabled` of its config option; `gh config set telemetry enabled` or `GH_TELEMETRY=1` turn it on); the JavaScript actions run on the `node` of `node24` |
| `go127`<br>`lang/go127` | Go 1.27.5, the toolchain of the Go programs of this tree (aZ, 12.12.2026), ahead of the 1.27.4 of the pin of the official tree (its security release: CVE-2026-97047, -97048, -97049, -97050, -97053), built with the level of the CPU, whose GOAMD64 (`v2`, `v3`) is the default of what it builds (`go env GOAMD64`); `GOTOOLCHAIN=local` (no toolchain fetched and run for a newer `go.mod`, as Gentoo, Alpine and OpenBSD have it); `cc` of the base system the default C compiler of its cgo. The Go programs of this tree (`gh`, `github-act-runner`, `rclone`, `mongodb-tools`) take its level and the protections of the ports through [`Mk/Uses/azgo.mk`](Mk/Uses/azgo.mk): PIE, RELRO and BIND_NOW, the CFLAGS of the ports for the C of their cgo |
| `cvs`<br>`devel/cvs` | the CVS client of the workflows on our runners (openbsd-fetch of azsupport/php-src: the -stable branches of the OpenBSD ports through anoncvs; aZ, 24.11.2026: a port of ours, minimal): the official port ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)) without KERBEROS (the official package needs the Kerberos of the base system, libgssapi_krb5.so.122 and libkrb5.so.122, which our worlds have not: it did not start), INFO and EXAMPLES; IPV6 excluded, as officially |
| `php56-phpmyadmin49`, `php74-phpmyadmin52` … `php86-phpmyadmin52`<br>`databases/php56-phpmyadmin49`, `databases/php74-phpmyadmin52` … `databases/php86-phpmyadmin52` | phpMyAdmin for each PHP (aZ, 19.11.2026; `php56-phpmyadmin` and `phpXY-phpmyadmin`, `databases/phpmyadmin`, `phpmyadmin5` and `phpmyadmin5-phpXY` until 07.12.2026: [a server with elasticsearch6, kibana6 or phpMyAdmin](#a-server-with-elasticsearch6-kibana6-or-phpmyadmin)): 4.9.11 for PHP 5.6 (the line for 5.5 to 7.4), 5.2.3 for 7.4 and 8.1 to 8.6; the official ports with the modules of their default options (bz2, gd, mbstring, zip, zlib) and those they require, but mysqli and openssl, of which we have two variants each (`phpXY-mysqli` or `-mysqli-openssl`, `phpXY-openssl` or `-openssl-legacy`: one of each two goes with it); one phpMyAdmin on a server (`www/phpMyAdmin`) |
| `elasticsearch68`<br>`textproc/elasticsearch68` | Elasticsearch 6.8.23, the last 6.x, for the legacy sites (`elasticsearch6` and `textproc/elasticsearch6` until 07.12.2026: [a server with elasticsearch6, kibana6 or phpMyAdmin](#a-server-with-elasticsearch6-kibana6-or-phpmyadmin)), back in the ports (the official port went on 2023-01-01, at 6.8.16): its rc script with profiles; on our OpenJDK 21 (`java/openjdk21`; aZ, 12.11.2026: one JDK with OpenSearch; `-Djava.security.manager=allow` in `jvm.options`, without which JDK 18 and later refuse its Security Manager), what a start prints (the four lines of the warning of the JDK about `System::setSecurityManager`, the two about the COMPAT locale provider, an error of the start) in `/var/log/elasticsearch/elasticsearch-console.log`, not on the terminal, with no process beside the JVM for it; without ML; the error files of a crash of the JVM in `/var/log/elasticsearch`; no writes of no use (aZ, 11.11.2026): no heap dump at an OutOfMemoryError, no GC log, nothing in `/tmp` but the one `/tmp/elasticsearch` (no `hsperfdata`; its temporary directory, `elasticsearch_tmpdir` of `rc.conf`, made anew at each start), no archives of old logs (the log files of Elastic's `log4j2.properties` as they are, each rolled at its size alone and the rolled file deleted at once: no dated files, no `.gz`); `xpack.ssl.cipher_suites` without the four suites OpenJDK 17 and 21 no longer have (no `[ERROR]` about unsupported ciphers at start); `jvm.options` for OpenJDK 17 and later, one file for every server (`-XX:UseAVX=2` for JDK 10 alone: on JDK 17 it warned at every start on a CPU without AVX2; `-XX:+ExitOnOutOfMemoryError`; each change with its source in the file); the heap of a server is `elasticsearch_heap="4g"` in `rc.conf` (`-Xms` and `-Xmx`), without it the 31g of `jvm.options` (below the cutoff of compressed oops; for a server with 64 GB of RAM and more: with less set `elasticsearch_heap`, at most half of the RAM); its tools run by hand (`elasticsearch-keystore`, `elasticsearch-plugin` and the others) leave nothing in `/tmp` either; licences: the default distribution with X-Pack, so Apache 2.0 and the Elastic License 1.0 (its `LICENSE.txt`), which allows the use at no charge and no redistribution |
| `kibana68`<br>`textproc/kibana68` | Kibana 6.8.23, the last 6.x, for the legacy sites with `elasticsearch68` (`kibana6` and `textproc/kibana6` until 07.12.2026; its directory `www/kibana6` stays), back in the ports (the official port went on 2022-03-31, at 6.8.16, with Node.js 10): on our `node24`, with what it needs of Node.js 10 put back (`util.is*` and `util.log`, the MD4 of webpack 4 as MD5, a rejected promise nothing handles a warning, the IPv4 address of `localhost` first), the fixes of hapi for Node.js 11 and 16 in its hapi 17, and `re2` (Timelion's labels) as node-re2 1.27.1 built for this Node.js, with the RE2 2025-11-05 and abseil 20260817.0 it vendors compiled in (a node-re2 that vendors others stops the build); its rc script with daemon(8), as the user www, `reload` for the log; without Machine Learning and Reporting (no Chromium or PhantomJS for FreeBSD), the bundles of the browser built in the build for that set of plugins; licences: the default distribution with X-Pack, so Apache 2.0 and the Elastic License 1.0 (its `LICENSE.txt`), which allows the use at no charge and no redistribution |
| `opensearch211`<br>`textproc/opensearch211` | OpenSearch 2.11.1, the last 2.11.x, for a node of a cluster on 2.11.1 until that cluster moves to 2.17 or 2.19 (aZ, 01.12.2026): `opensearch217` on the bundle of 2.11.1, with its rc script with profiles and its heap, `jvm.options`, the rollover of the logs and the JNA of `devel/jna`; on OpenJDK 21 of ours (`java/openjdk21`; aZ, 01.12.2026; OpenSearch names Java 11 and 17 for 2.11.x and 21 from 2.12.0, so the bundle was tried on 21 first: its node indexed, searched, made a snapshot and restored it, 01.12.2026; if 21 does not hold, `java/openjdk17` comes back for this port alone); the plugins of the bundle without the four that `opensearch217` leaves out (`opensearch-security`, k-NN, Neural Search, Performance Analyzer: the other 15 and every module are in; ML Commons without the two jars of the native code of its local models); the jars of the bundle as they are |
| `opensearch217`<br>`textproc/opensearch217` | OpenSearch 2.17.1, the last 2.17.x (2.17.2 was never released), for a legacy project: the bundle of OpenSearch that the official `textproc/opensearch` installed at 2.17.1 (the branch 2025Q1 of freebsd-ports), with its rc script with profiles, on OpenJDK 21 of ours (`java/openjdk21`, the JDK of its bundle and of 3.x; aZ, 12.11.2026) and the JNA of `devel/jna` (its library from `lib/jna`, nothing unpacked at a start); without `opensearch-security` (aZ, 12.11.2026: no TLS and no passwords; the rc script refuses a start with a `plugins.security.*` setting in `opensearch.yml`, such as `plugins.security.disabled: true`, and names its lines) and without the plugins that cannot run on FreeBSD or need one that cannot: k-NN (its engines are native code of Linux), Neural Search, Performance Analyzer (the other 19 plugins of the bundle and every module are in, as on aZ's cluster of 2.17.1, so that a node of this package can take the place of one of his; ML Commons runs its remote models only: its local ones need native code of Linux, and the two jars of that code, ONNX Runtime with CUDA and the tokenizers of DJL, 309 of the 357 MiB of the plugin, are left out: aZ, 12.11.2026); the jars of the bundle as they are; the decisions of `elasticsearch68`: the heap is `opensearch_heap` of `rc.conf`, without it the 31g of `jvm.options`, no heap dump, no GC log, nothing in `/tmp` but `/tmp/opensearch` (`opensearch_tmpdir`, made anew at each start), no archives of old logs, what a start prints, the warnings JDK 21 prints at each start for what OpenSearch sets itself (`System::setSecurityManager`, the incubator module `jdk.incubator.vector`, the COMPAT locale provider) and an error of the start, in `/var/log/opensearch/opensearch-console.log`, not on the terminal, with no process beside the JVM for it; its tools run by hand without `JAVA_HOME` and leave nothing in `/tmp`; the paths of the official port, `/var/db/opensearch` and `/var/log/opensearch` |
| `opensearch219`<br>`textproc/opensearch219` | OpenSearch 2.19.8, in the place of the official `textproc/opensearch219` and ahead of it (2.19.6 in freebsd-ports, 12.11.2026 and 26.11.2026), for the migration of aZ's cluster of 2.17.1 to 3.x (aZ, 12.11.2026: 3.x upgrades from 2.19 alone): his sites give the text of their visitors to `query_string`, and up to 2.19.6 a `query_string` with deeply nested parentheses overflows the stack of Lucene's parser and halts the node, which 2.19.7 prevents (`search.query.max_query_nesting_depth`, 200; CVE-2025-9624, a `query_string` of nested clauses, is fixed since 2.19.4 by `search.query.max_query_string_length`, 32000), and 2.19.8, a release of the same branch with fixes of security: Jackson 2.18.12 and zstd-jni 1.5.7-25 (12 CVEs, among them the parsers of CBOR and Smile, which read the request bodies of any client of the HTTP port), netty 4.1.141.Final, the parameters of `min_hash` bounded; the other fixes of 2.19.7 and 2.19.8 listed in the header of its Makefile; on OpenJDK 21 of ours (`java/openjdk21`: the JDK of its bundle and the least of 3.x; 2.x does not run on JDK 24 and later, which refuse its Security Manager) and the JNA of `devel/jna`; every decision of `opensearch217`: without `opensearch-security` (the rc script refuses a `plugins.security.*` setting), k-NN, Neural Search and Performance Analyzer, `opensearch-ml` without its two jars of native code, the other plugins of the bundle and every module in, and Learning to Rank (`opensearch-ltr`, the one plugin of the bundle of 2.19 that 2.17.1 lacks: Java); the jars of the bundle as they are; the heap `opensearch_heap` of `rc.conf` or the 31g of `jvm.options`; nothing written that is of no use, and what a start prints (the warnings JDK 21 prints for what OpenSearch sets itself) in `/var/log/opensearch/opensearch-console.log`, not on the terminal; the tools without `JAVA_HOME`; the paths `/var/db/opensearch` and `/var/log/opensearch`; the prepackaged rules of Security Analytics, which 2.19 reads from the directory of the configuration, in `/usr/local/etc/opensearch/opensearch-security-analytics` (the official port leaves them out); `pkg install opensearch219` takes the place of `opensearch217` on its data (`tools/opensearch-upgrade-test.sh`: a node with the role of cluster manager alone, and a data node of 2.17.1 come up as 2.19.8 with their indices, documents and objects of the plugins; of his cluster settings the five exporters of query-insights per metric of 2.17, which 2.19 does not have (it has one exporter of all), become `archived.*`, the rest is kept, and on a new cluster of 2.19 they are refused as not recognized; a cluster of a node of each version) |
| `opensearch-dashboards217`<br>`textproc/opensearch-dashboards217` | OpenSearch Dashboards 2.17.1, the last 2.17.x (2.17.2 was never released), for a legacy project with `opensearch217`: the bundle of the official port of 2.17.1 (branch 2025Q1) on our `node24`, not on the Node.js 18 it was made for (end of life since 30.04.2025; its version check takes the first comparator of `engines.node` only, `>=14.20.1`), without its Node.js for Linux, the only ELF files of the bundle (no native module: nothing built); 13 plugins, without `securityDashboards` (`opensearch217` has no security plugin: OpenSearch over plain http without credentials), `reportsDashboards` in (no Chromium in 2.17.1: CSV and XLSX made by the server, PDF and PNG by the browser); its rc script with daemon(8), as the user www, refuses a configuration with a setting of a plugin it does not have (`opensearch_security.*`), reads `node.options`, `reload` for the log, which newsyslog rolls at 10 MB without archives; the commits of the 2.17 branch after 2.17.1 that fit a binary build, and the security fixes after 2.17.1 that touch it (the DoS of `/api/core/capabilities`, CVE-2026-75897; redirects off-site; `__proto__` in imports; `@hapi/content`, `@hapi/inert`, js-yaml 3.15.2; and those of 3.x that `opensearch-dashboards219` takes too: the DoS of chained datasource functions of Timeline, of the counts of saved objects and of a compressed import): the list, and what is not taken and why, in `textproc/opensearch-dashboards217/Makefile` |
| `opensearch-dashboards219`<br>`textproc/opensearch-dashboards219` | OpenSearch Dashboards 2.19.7, in the place of the official `textproc/opensearch-dashboards219` and ahead of it (2.19.6 in freebsd-ports, 13.11.2026), with `opensearch219` (aZ's cluster moves from 2.17.1 to 2.19, and his Dashboards with it; Dashboards 2.19 is for OpenSearch 2.19 alone; there is no Dashboards 2.19.8, 26.11.2026: the 2.19.8 of OpenSearch alone, and 2.19.7 runs with `opensearch219` 2.19.8): 2.19.7 bounds `/api/core/capabilities` (CVE-2026-75897), which `opensearch-dashboards217` patches in, with the other fixes of its release notes; every decision of `opensearch-dashboards217`: the bundle on our `node24`, not on the Node.js 18 it was made for (its version check takes the first comparator of `engines.node` only, `>=14.20.1`), without its Node.js for Linux, the only ELF files of the bundle (no native module: nothing built); 15 plugins, without `securityDashboards` (`opensearch219` has no security plugin: OpenSearch over plain http without credentials), `flowFrameworkDashboards` and `queryInsightsDashboards` in (their server plugins are in `opensearch219`; the presets of Flow Framework for semantic, hybrid, multimodal and vector search need k-NN and Neural Search, which `opensearch219` leaves out); its rc script with daemon(8), as the user www, refuses a configuration with a setting of a plugin it does not have (`opensearch_security.*`), reads `node.options`, `reload` for the log, which newsyslog rolls at 10 MB without archives; the security fixes of 3.x that touch it (`@hapi/content` 6.0.3; the DoS of chained datasource functions of Timeline, of the counts of saved objects and of a compressed import): the list, and what is not taken and why, in `textproc/opensearch-dashboards219/Makefile`; `pkg install opensearch-dashboards219` takes the place of `opensearch-dashboards217` on its saved objects (`tools/opensearch-dashboards-upgrade-test.sh`: Dashboards 2.17.1 on OpenSearch 2.17.1, then OpenSearch 2.19.8 on its data and Dashboards 2.19.7 with aZ's configuration: the saved objects migrated, read and exported, Advanced Settings kept) |
| `perl5`<br>`lang/perl5.42` | Perl 5.42 under the name of FreeBSD's (aZ, 11.11.2026), so that the `p5-*` packages of the FreeBSD repository work with it: the official port as it is (threads, MULTIPLICITY, 64-bit integers, the shared libperl), without DTrace, as every build here (its probes are in the core of Perl only: the XS modules of FreeBSD's packages load and run with it, `tools/perl-test.sh`) |
| `openjdk21`, `jna`, `apache-ant`<br>`java/openjdk21`, `devel/jna`, `devel/apache-ant` | the JDK of `elasticsearch68`, `opensearch211`, `opensearch217` and `opensearch219`, and of OpenSearch 3.x later, ours (aZ, 11.11.2026: so that a server with Elasticsearch gets nothing of a desktop; 12.11.2026: one JDK for them all: OpenSearch 2.x and Elasticsearch 6 do not run on JDK 24 and later, where the Security Manager is disabled for good, and OpenSearch 3.x needs 21 at least): OpenJDK 21 headless in `/usr/local/openjdk21`, without X11, sound, fonts and javavmwrapper (no `/usr/local/bin/java`), on the libjpeg, FreeType and Little CMS of azbsd; JNA without X11 and JAWT, on the libffi of azbsd, its library also as `/usr/local/lib/jna/libjnidispatch.so`, which `elasticsearch68`, `opensearch217` and `opensearch219` load (`-Djna.boot.library.path`, `-Djna.nounpack`: nothing unpacked at a start), built on 21 for Java 8; Ant, the official port, on our JDK 21, to build JNA (aZ, 12.11.2026: JNA and Ant on 21). `openjdk21` and `jna` need `azbsd` only |
| `bash`, `bsddialog`, `bsnmp-ucd`, `portconfig`, `portmaster`, `rsync`, `screen`, `sudo`, `unzip`, `wget`, `yamdi`, `zip`<br>their official origins | the utilities of the servers: the official ports as they are ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)) with the options of aZ in each port's Makefile (`unzip` with ICONV: the Cyrillic names of Windows archives, and the fixes of the vulnerabilities the official port lacks, from Fedora: CVE-2014-8141 … CVE-2022-0530, zip bombs, and from Debian 6.0-31 and 6.0-32 and OpenBSD (`files/debian/`): CAN-2026-2034442 and CAN-2026-2034443 (a heap and a stack overflow), a Unicode path extra field shorter than 5 bytes (a read past it), CVE-2022-1271 of zipgrep, the ZIP64 archives of Windows, the times of the Unix extra fields; and the patterns of zipgrep with `\|`, the error of closing an extracted file, an extra field cut short, the Zip64 data descriptors of Java (madler `af0d07f`), `memmove()` in the sliding window (OpenBSD, `files/openbsd/`), the fix of CVE-2014-8139 as Info-ZIP corrected it (`unzip -t` of a jar failed), `memmove()` for a backslash in `UNZIP` (Fedora) and the help of zipinfo (four `%c` of the ICONV patch of the official port without their arguments); `screen` with the ncurses of the base system and the sockets in `~/.screen`, NOSOCKETDIR, and three fixes of Debian (a heap overflow on a resize, the padding of the status line, `defflow` after a reattach); `sudo` with PAM only: no AUDIT, LOGSRVD, SSL, NLS, with the fixes of CVE-2026-96512 (three upstream commits), CVE-2026-35535 (the mailer as root with the groups of the user) and of an `@includedir` file with `:` in its name (upstream `3e474c2`, `ff0b6be`, as Debian carries them); `yamdi` with the fix of Debian for `-c`; `zip` with three fixes: with `-j` the patterns of `-i` and `-x` lost their paths (openSUSE), `memmove()` for a backslash in `ZIP` (RHEL), the offsets after a name with the UTF-8 flag (`zipnote` hung; Gentoo); `bash` without NLS, on the readline of azbsd (`readline`, not the copy of readline in bash; the fix of the prompt in a single-byte locale, as Gentoo carries it, is in that readline), with two fixes of 5.3 as Gentoo carries them: `wait` of an ended background job, command substitutions with a large environment, and that of openSUSE for a byte 0x80–0xFF in `${…}` (bash53-019); `portmaster` with the completion of bash only; `bsnmp-ucd`, the module of bsnmpd of the base system for MRTG, with a patch of ours for the objects of the UCD-SNMP-MIB of 2020 that FreeBSD can give (aZ, 15.12.2026): the 64-bit memory objects `memTotalSwapX` … `memCachedX` (the values of the 32-bit ones, not cut to 32 bits), `memSysAvail` (the free and inactive pages and the ARC of ZFS above its minimum, in kB) and `ssCpuNumCpus` (`hw.ncpu`), and with files the official port leaves out, where the author of the module meant them (aZ, 15.12.2026: the directories of the MIBs and of the definitions of bsnmpd): the MIBs of what the module gives, `share/snmp/mibs/UCD-SNMP-MIB.txt` and `share/snmp/mibs/UCD-DISKIO-MIB.txt` (its diskIOTable), and that of the module hostres of bsnmpd, `share/snmp/mibs/HOST-RESOURCES-MIB.txt` (hrProcessorLoad, hrSystemProcesses; RFC 2790, the newest revision, the same in the master of net-snmp), those of net-snmp 5.9.5.2 (UCD-SNMP-MIB of 2020, with the objects added since the one of 2006 of its archive: the 64-bit memory objects, memSysAvail, ssCpuNumCpus; out of the distfile of net-snmp 5.9.5.2, that of the official port at the pin; for `LoadMIBs` of MRTG, UCD-SNMP-MIB.txt before UCD-DISKIO-MIB.txt, which imports from it; the official package `net-snmp` has files of those paths, so the two packages conflict: one or the other on a server), and the tree of the module with those objects, `share/snmp/defs/ucd_tree.def` (the directory of definitions of bsnmptools; for `-i` of bsnmpget and bsnmpwalk by its absolute path: `bsnmpwalk -i /usr/local/share/snmp/defs/ucd_tree.def …`), and the notices of those MIBs, `share/licenses/bsnmp-ucd/` (see [Credits and licenses](#credits-and-licenses))), `wget` and `rsync` ours with the shared libraries of azbsd (`wget`: IDN, PSL, no OPIE (the S/KEY logins of FTP), the fixes of CVE-2026-15146, CVE-2026-58470, CVE-2026-58471 and CVE-2026-58472 as Ubuntu carries them, of CVE-2026-16599 (the S/KEY login, upstream `e9697d9`, as Fedora carries it), of CVE-2021-31879 (the `Authorization:` and `Cookie:` of `--header` go only to the origin of the first URL after a redirect: openSUSE's patch, as curl does it) and of the SIGHUP handler (upstream `e1f2559`, as RHEL carries it); `rsync` 3.5.2, ahead of the official 3.5.1 for its security fixes: lz4, zstd, xxhash, no ICONV), PCRE2 of `pcre2` (`wget`) and the OpenSSL of `openssl`; `portconfig`: the options dialog of `make config` and of portmaster (DIALOG4PORTS of the pinned tree), so that they do not build it on a server (aZ, 19.11.2026) |
| `tmux`, `keychain`<br>`sysutils/tmux`, `security/keychain` | tmux 3.8: the official port with libevent the shared library of azbsd (no LIBEVENT_STATIC; no UTF8PROC: the widths of the characters come from the libc of FreeBSD, the distributions take utf8proc for macOS alone), ncurses and utempter of the base system; keychain 2.9.8: the official port as it is (sh in front of ssh-agent of the base system; its 3.x is a rewrite in Python, which the official port does not take) |
| `tcl86`<br>`lang/tcl86` | Tcl 8.6.18, the last release of Tcl 8.6 (aZ, 02.12.2026: an old application of his is to run on the last Tcl 8.6; the main Tcl; `tcl84`, Tcl 8.4.20, was here from 19.11.2026 to 02.12.2026 and is back for a test since 03.12.2026): the official port as it is (TCLMAN, TZDATA and THREADS on; without DTRACE, as every build here; without the packages its tarball bundles); what in this tree needs Tcl takes this package: the code generators of SQLite in `azbsd`, the tests of `redis82`, `tcl86-tbcload` |
| `tcl86-tbcload`<br>`lang/tcl86-tbcload` | tbcload 1.7, the loader of the byte code of TclPro (the `.tbc` files of procomp and tclcompiler), for Tcl 8.6 of `tcl86` (aZ, 02.12.2026: in the place of the `libtbcload1.4.so` of TclPro an old application loads by its path): the last open source of it, `lib/tbcload` of [ActiveState/teapot](https://github.com/ActiveState/teapot/tree/master/lib/tbcload) at da0dc90, built against the internals of Tcl 8.6; it loads the `.tbc` files of the format of Tcl 8.0 to 8.3 and of that of 8.4 and later; `libtbcload1.7.so` and `pkgIndex.tcl` in `lib/tcl8.6/tbcload1.7`; RELRO and BIND_NOW (TEA links without the LDFLAGS of the framework: given to it), `-O3` of the builds (not the `-O2` of TEA); its own tests after the build |
| `tcl84`<br>`lang/tcl84` | Tcl 8.4.20, the last release of 8.4 (2013), for an old application of aZ (19.11.2026; since 03.12.2026 a port for a test beside the main `tcl86`, which no port depends on): the official port of freebsd-ports fc3b56ba75eb before its removal (7fc25c874cfc, 21.11.2017), with its patches, on the framework of the pinned tree; THREADS on, TCLMAN off, as in that port; beside `lang/tcl86` (`tclsh8.4`, `libtcl84.so.1`, `lib/tcl8.4`, `include/tcl8.4`) |
| `tcl84-tbcload`<br>`lang/tcl84-tbcload` | tbcload 1.7 for Tcl 8.4 of `tcl84`, for a test beside `tcl86-tbcload` (aZ, 03.12.2026): the same port with `TBCLOAD_TCL` 8.4 (`lib/tcl8.4/tbcload1.7`: `libtbcload1.7.so` and its `pkgIndex.tcl`); built by GCC 16 (prog-bench 46906498059: Tcl 8.4.20, 1.9% faster than clang 23 by the median, in all 5 rounds); the tests of tbcload after the build |
| `tcl84-tbcload14`<br>`lang/tcl84-tbcload14` | tbcload 1.4 for Tcl 8.4 of `tcl84`, the version of TclPro left open source (its CVS on SourceForge as of 30.10.2006, the archive of the source RPM of Fedora EPEL 4), for a test beside `tcl84-tbcload` (aZ, 03.12.2026): `lib/tcl8.4/tbcload1.4` (`libtbcload1.4.so` and its `pkgIndex.tcl`), loaded by its path (with both installed, `package require tbcload` takes 1.7); the source as it is, built by GCC 16; the tests of tbcload after the build |
| `ipmitool`, `mtr`, `trafshow`, `gitup`<br>`sysutils/ipmitool`, `net/mtr` (flavor nox11), `net/trafshow`, `net/gitup` | the tools of an old server of aZ: the official ports with the options of aZ (`mtr` and `trafshow` with IPv6, `mtr` without GTK and JSON) and fixes they lack: `ipmitool` (its `shell` on the readline of azbsd, the port `devel/readline` of this tree) with CVE-2011-4339 (the PID file of ipmievd writable by every user), a stack overflow of `tsol` `options=no-timeout` of `chassis bootparam` (Debian) and the time of the timestamps of `sel get` (upstream after 1.8.19, as Ubuntu), `mtr` (setuid root) with CVE-2026-14461 (a buffer overrun of the ASN lookup, as Debian) and no privileged source port of its UDP probes (upstream after 0.96) |
| `calc`, `ipcalc`<br>`math/calc`, `net-mgmt/ipcalc` | the calculators of aZ (20.11.2026): calc 2.17.0.2 of Landon Curt Noll, the arbitrary precision calculator, the official port with FULL (libcalc, libcustcalc, the headers, the resource files and cscripts) and HELP (the help files of its `help`), without the flavor tiny, its command line on the readline of azbsd (the port `devel/readline` of this tree); ipcalc 0.51 of Krischan Jodies, the IPv4 address calculator in Perl: the official port as it is ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)) on the `perl5` of this tree |
| `fcgiwrap`<br>`www/fcgiwrap` | fcgiwrap 1.1.1 (30.11.2026; aZ, 02.12.2026), the FastCGI server that runs CGI scripts for nginx (aZ, 20.11.2026): our port ahead of the official 1.1.0, on the libfcgi of `fcgi-devkit` (`www/fcgi` of this tree, the official port as it is), the rc script `fcgiwrap` with profiles of the official port; 1.1.1 reads the input of a request to its end before it accepts the next one (a body a script left unread could be taken for a request of its own on a kept connection, `fastcgi_keep_conn on`), has `FCGI_CHDIR`, `-p`, the unix socket removed at the stop and the fix of the parent of the preforked children busy in its SIGCHLD handler; our fixes: the CGI child of a failed request not stopped (`kill()` with its arguments swapped; upstream pull request #44, as Gentoo carries it) and the address of the socket zeroed before `bind()` (of the official port) |
| `mrtg`, `p5-snmp_session`, `p5-net-snmp`, `p5-crypt-des`, `p5-digest-sha1`, `p5-digest-hmac`, `p5-crypt-rijndael`<br>`net-mgmt/mrtg`, `net-mgmt/p5-snmp_session`, `net-mgmt/p5-net-snmp`, `security/p5-crypt-des`, `security/p5-digest-sha1`, `security/p5-digest-hmac`, `security/p5-crypt-rijndael` (`p5-SNMP_Session` and `net-mgmt/p5-SNMP_Session` until 17.12.2026: [a server with ImageMagick, GraphicsMagick or p5-SNMP_Session](#a-server-with-imagemagick-graphicsmagick-or-p5-snmp_session)) | the traffic graphs (aZ, 20.11.2026): MRTG 2.17.10, the official port with its options DOCS and EXAMPLES off, SNMPV3 on (off in the official package; aZ, 16.12.2026: SNMPv3 to bsnmpd, SNMPv2c beside it): `EnableSnmpV3: yes` polls by Net::SNMP 6.0.1 with `SnmpOptions[]` per target, authPriv HMAC-SHA1 (or HMAC-MD5) and AES-128, what bsnmpd has (its DES does not work with the OpenSSL 3 of the base system, which keeps DES in its legacy provider), `privprotocol=>'aes'` (Net::SNMP 6.0.1 does not know `aescfb128` of the documents of MRTG), on Crypt::DES, Digest::SHA1, Digest::HMAC and Crypt::Rijndael, the AES Net::SNMP loads and its official port does not name (the official ports on our perl, in lower case, the packages of FreeBSD of the same files in capitals in `CONFLICTS_INSTALL`; `p5-net-snmp` a copy of the official port, whose dependencies name the official origins; the XS modules linked with `-z relro` and `-z now`), and without IPV6 (SNMP over IPv6: IO::Socket::INET6 and Socket6, not needed on aZ's servers), but `rateup`, which draws the graphs, on the libgd and libpng of azbsd (`libgd` and `png`, the library ports `graphics/gd` and `graphics/png` of this tree), and SNMP_Session 1.13 of this tree (the official port as it is), not Pod::Parser and Module::CoreList (Pod::Usage and Module::CoreList of the core of our perl 5.42), with two fixes of upstream after 2.17.10, as Debian carries them: CVE-2026-72694 (the pid file of `mrtg --daemon`, which root created and chowned through a symbolic link of the user of the daemon) and the options of a target of RouterUpTime; MRTG polls the agents itself (SNMP_Session, BER and SNMP_util: Perl on a UDP socket) and needs nothing of `net-snmp` (aZ, 14.12.2026): its agent is bsnmpd of the base system with `bsnmp-ucd` (`share/snmp/mibs/UCD-SNMP-MIB.txt` for `LoadMIBs`), and the rc script `mrtg_daemon` requires `bsnmpd` alone, not `snmpd`; with a fix of ours for bsnmpd, which gives the `ifSpeed` of an interface of 2³² bit/s or more cut to 32 bits, not 4294967295: `cfgmaker` takes an `ifHighSpeed` of 4295 Mbit/s or more whatever `ifSpeed` says (10 Gbit/s: a MaxBytes of 1250000000, not 176258176, above which mrtg ignores the rates); the pid file of the daemon, by which the rc script finds it, kept: the deinstall script of the package no longer removes `/var/run/mrtg` in an upgrade (pkg runs it there with `PKG_UPGRADE=true`: the daemon lost its pid file, and `restart` started a second one beside it), the rc script stops a daemon of its pid file that lost it before it starts one, and a fix of ours to MRTG: the children of `Forks` removed the pid file of the daemon on their exit (oetiker/mrtg issue 113), and the daemon that ran itself again after an error took its own pid for another copy and quit; two more fixes of upstream after 2.17.10: the prototypes C23 asks of `rateup` (as Gentoo carries it) and the descriptions of the ports of Cisco NX-OS 10.x in `cfgmaker`; and the index page of `indexmaker` in HTML5 (ours), as the pages of `mrtg` are since 2.17.7, and of those pages (ours): UTF-8, which they declare, for the 24 translations of a legacy charset (`russian`, `russian1251`, `ukrainian`, `polish`, `czech` …: their letters broken since 2.17.7), `lang` by `Language`, the row of `avgpeak` in a table of 4 columns; in both the favicon of MRTG in the page (PNG and SVG of its pixels) and the footer in one line (MRTG, its authors, the copyright of the package) without the logo of MRTG, so a page loads no file but its graphs; and the version of RRDtool (ours): `$RRDs::VERSION` of RRDtool 1.10 and later (1.11.0: 1.011000) came out below 1.2 as a number, and `mrtg` took it for an RRDtool older than 1.2 (`RRDs::update`, `info` and `fetch` on every update, not `updatev`; `RRDCached` not used); and `mrtg-hostcfg` (ours): the file of a host, `mrtg.<name>.cfg`, made from what its `bsnmpd` answers, every OID by its name (the traffic of each interface with a public IPv4 address, `MaxBytes` by its `ifHighSpeed`; the load average, each disk, each processor, the TCP connections, the processes, the memory and the swap), by default a dry run with the diff, `--write` adds to `mrtg.cfg` its `Include` and the one `LoadMIBs` line; a host by SNMPv2c or, with `--v3`, by SNMPv3 (its user, the keys of its passwords localized to the engine of the agent in `SnmpOptions[]`, not the passwords, and `EnableSnmpV3: yes` in `mrtg.cfg`), each host as it is given |
| `arcconf`<br>`sysutils/arcconf` | arcconf 5.12.00 build 28542 of Microchip (Adaptec RAID), the binary of its archive for FreeBSD 15 with the periodic script of the official port; its `libstdc++.so.6` from `gcc16-libs`, not the whole `lang/gcc14`; the archive may not be fetched or mirrored: the build takes it from the private repository of aZ, the package may be given out |
| `fcron`<br>`sysutils/fcron` | fcron 3.4.1 ahead of the official 3.2.1 (aZ, 16.11.2026): the official port on 3.4.1, without the docs and the examples |
| `acme.sh`, `iperf3`, `socat`<br>`security/acme.sh`, `benchmarks/iperf3`, `net/socat` | the official ports ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk); aZ, 08.12.2026): acme.sh 3.1.8, the ACME client in shell, run as the user `acme` (its home `/var/db/acme/.acme.sh`, its `account.conf` its own: acme.sh writes it), with its hooks (`dnsapi/` with `dns_nsupdate.sh`, `deploy/`, `notify/`: EXAMPLES), the curl of `curl` and the `socat` of `socat` (STANDALONE: the HTTP-01 server of `--standalone`; `--alpn` runs `openssl s_server`), updated by pkg alone (ACME_PACKAGED: `acme.sh --upgrade` refuses), with the defaults of ours: domain keys ec-256 (ECDSA P-256, as Cloudflare serves its certificates; 3.1.8: ec-384) kept on renewal, Let's Encrypt the CA of new certificates (`account.conf.sample`; 3.1.8: ZeroSSL), no wait and no checks through public DNS for the TXT records of dns-01 without `--dnssleep` (`DEFAULT_DNS_SLEEP`, 0); iperf3 3.22.1, the throughput of TCP, UDP and SCTP, with the OpenSSL of `openssl` (the authentication of the users of a server), its bundled cJSON brought to 1.7.19 (its 64-bit counters kept) and an rc.d script of ours, `iperf3`: the server under daemon(8) as its user `iperf3` (uid and gid 847; never root), started again when it exits, its log in `/var/log/iperf3.log`; socat 1.8.1.3 with the OpenSSL of `openssl`, its rc.d script `socat` as in the official port |
| `jq`<br>`textproc/jq` | jq 1.8.2, the command-line JSON processor (aZ, 19.12.2026): the official port as it is ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), its regular expressions on the `oniguruma` of this tree (`libonig.so.5`, linked dynamically), its numbers by the decNumber of jq (the digits of a number of the input kept as they are), no manual page; 1.8.2 fixes 16 CVEs of 2026 (overflows of the stack and the heap on deep paths, containment, equality, comparison and merges of objects, a NUL in the parser...); the jq of the runners of this tree |
| `nagios-check_bsnmp`<br>`net-mgmt/nagios-check_bsnmp` | Plugins of Nagios on `bsnmpget` of the FreeBSD base system, ours (aZ, 15.12.2026: Nagios onto the bsnmp of the base system; 16.12.2026: the plugins put by hand on the server of Nagios as ports), each with the name, the options, the thresholds, the status line, the performance data and the exit codes of the plugin it replaces, so that its commands stay as they are: `check_bsnmp` in the place of `check_snmp` of nagios-plugins (`snmpget` of net-snmp; `-H`, `-o`, `-C`, `-w`, `-c`, `-u`, `-l`, `-P` 1 or 2c, `-t`, `-p`; OIDs by number or by the names of the files `.def` of `bsnmpget`), `check_snmp_mem.pl` in the place of `check_snmp_mem.pl` 1.5 of Manubulon (Perl, Net::SNMP; the memory and the swap of UCD-SNMP-MIB of `bsnmp-ucd`), `check_iftraffic64` in the place of `check_iftraffic64` (`check_iftraffic.pl`; the traffic of an interface since its last check), `check_bandwidth3` in the place of `check_bandwidth3` 3.0.0rc2, and `check_freebsd_version.sh` (the version of FreeBSD in `sysDescr.0`); the three that were Perl by SNMPv2c and SNMPv3 (MD5 or SHA, AES); scripts of `/bin/sh` and awk, no ELF |
| `nagios4`, `nagios-plugins`, `fping`<br>`net-mgmt/nagios4`, `net-mgmt/nagios-plugins`, `net/fping` | Nagios (aZ, 16.12.2026: our ports of Nagios, and those of their dependencies): Nagios Core 4.5.15, ahead of the official tree of the builds (4.5.14), for the fixes of its CGIs in 4.5.15 (a heap overflow in the escape of an invalid multibyte input to JSON, an out-of-bounds read and the checks of authorization of the JSON CGIs, the entropy of the CSRF cookie), the official port with its default options (the plugins of `nagios-plugins`), on `libltdl` (the loader of the modules of its event broker), `libgd`, `png` and `mozjpeg` of our ports of the libraries; without PHP (aZ, 16.12.2026: its PHP pages not used): no `index.php`, `side.php`, `main.php` and `includes/`, no dependency on a PHP, the web interface is its CGIs (`/usr/local/www/nagios/cgi-bin/*.cgi`, the entry `tac.cgi` or `status.cgi`) with their images, styles, scripts and pages of HTML; the paths and the user `nagios` of the official port. The plugins 2.5, ahead of the official tree of the builds (2.4.4; aZ, 16.12.2026: 2.5), the official port on 2.5 with its patches checked on it, with the options of aZ's Nagios but SNMP: `check_dig` and `check_dns` on `dig` and `nslookup` of `bind-tools`, `check_fping` on `fping` (5.5, the official port as it is, setuid root), `check_mysql` and `check_mysql_query` on the client of `mariadb1011-client`, IPv6, extra-opts; without NLS, `check_snmp` and `check_hpjd` (net-snmp: SNMP on `bsnmpget` of the base system, `nagios-check_bsnmp`); the fixes of upstream since 2.4.4, among them `check_dns -q CNAME`, which wrote a byte past its buffer and aborted with the `_FORTIFY_SOURCE=2` of our builds, and `check_http`, which crashed when SSL failed |
| `nagios-check_postgres`<br>`net-mgmt/nagios-check_postgres` | check_postgres 2.26.0, the latest release of upstream, the plugin of Nagios that checks PostgreSQL through `psql` (aZ, 12.12.2026: no official packages on his servers; its link `check_postgres_connection` in the place of the official package): the official port with its options (`NAGIOS`: the 58 links `libexec/nagios/check_postgres_<action>` to `bin/check_postgres.pl`), on `psql` of `postgresql18-client` of this tree (the script links no `libpq`, it runs `psql`) and on the perl of `perl5` by its path (`#!/usr/local/bin/perl`, not the `#!/usr/bin/env perl` of upstream: `/etc/rc` gives the daemons a `PATH` without `/usr/local/bin`); the patch of the official port (`$PGBINDIR`: `psql` by its path) written again at the lines of 2.26.0; no ELF; no TLS (`postgresql18-client` has no OpenSSL) |
| `ca_root_nss`, `cpu-microcode-intel`, `cpu-microcode-rc`, `rclone`, `fusefs-libs`, `fusefs-sshfs`, `fusefs-libs3`, `libtlsrpt`<br>their official origins | the official ports as they are ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)): the root certificates of Mozilla (NSS 3.134: the official port of freebsd-ports b64078572ff3, after the pinned commit, copied into this tree as it is until the pin moves past it; aZ, 19.11.2026), the microcode of Intel CPUs with RC and SPLIT (its rc.d script `cpu-microcode-rc` and the split files), rclone with `rclone mount` (libfuse 2 of `fusefs-libs`, with the fix of libfuse #571 for `-o remember`), sshfs 3.7.7 (libfuse 3 of `fusefs-libs3`, the GLib of `glib`; with two fixes of master after 3.7.7: bracketed IPv6 sources, readlink targets longer than the FUSE buffer), the TLSRPT library of `postfix` |
| `cpu-microcode-amd`<br>`sysutils/cpu-microcode-amd` | the microcode of AMD CPUs: the official port with the options of `cpu-microcode-intel`, RC (the rc.d script of `cpu-microcode-rc`) and SPLIT (the files of the families in `share/cpucontrol`), both on; `/boot/firmware/amd-ucode.bin` always; 260926, the 20260926 of upstream (linux-firmware 9b858e5bb58d: a new `microcode_amd_fam1ah.bin`), ahead of the official 20251202 |
| `phpXY`<br>`lang/phpXY` | the core of PHP X.Y (`XY`: 56, 74, 81, 82, 83, 84): CLI, phpize |
| `apache24-phpXY`<br>`www/apache24-phpXY` | the Apache module `libphpXY.so` (its directory `www/mod_phpXY` until 07.12.2026) |
| `phpXY-fpm`<br>`www/phpXY-fpm` | the FastCGI Process Manager `sbin/phpXY-fpm` with the rc.d script `phpXY_fpm` (aZ, 21.11.2026: php-cgi and php-fpm as packages of their own) |
| `phpXY-cgi`<br>`www/phpXY-cgi` | the CGI `bin/phpXY-cgi` (for suexec and mod_fastcgi of Apache) |
| `phpXY-<module>`<br>`<category>/phpXY-<module>` | a package per module (`php84-gd`: `graphics/php84-gd`): the modules of the official ports of the commit of the version and the PECL ones, without "pecl": `phpXY-redis`, `phpXY-igbinary`, `phpXY-memcached`, `phpXY-memcache`, `phpXY-imagick`, `phpXY-gmagick`, `phpXY-mcrypt` (5.6: the mcrypt of PHP itself), `phpXY-ssh2`, `phpXY-gearman` (libgearman of `libgearman`), from 7.4 on `phpXY-swoole`, `phpXY-openswoole` (not for 8.6: upstream has neither for it yet) and `phpXY-excimer` (each the archive of its release on GitHub: `Makefile.pecl`, `distinfo` and `files/` of its port, which its variants take too); OPcache is a module too up to 8.4 (`phpXY-opcache`; 8.5 and 8.6 build it into the core), json up to 7.4 (`php74-json`), mysqlnd as well (`phpXY-mysqlnd`: the database modules use it); `php86-mbstring` is without mbregex (`mb_ereg*()`), which 8.6 deprecates, its Oniguruma being no longer maintained (the official `lang/php86` the same). 72 for 7.4, 70 for 8.1, 69 for 8.2 to 8.4, 68 for 8.5, 65 for 8.6, 67 for 5.6 (with the variants below); the list of one: `pkg search -r azbsd '^php84-'` |
| `phpXY-ioncube`<br>`devel/phpXY-ioncube` | the ionCube Loader 15.5.1 for PHP X.Y (56 to 85; ionCube has no loader for 8.6 yet): the binary of ionCube for FreeBSD as it is (`ioncube_loaders_fre_11_x86-64_15.5.1.tar.gz`, built on FreeBSD 11: the kernel needs `COMPAT_FREEBSD11`), `lib/php/<API>/ioncube_loader.so`, loaded first by `etc/phpXY/conf.d/ext-05-ioncube.ini` (before `ext-10-opcache.ini`), the license of ionCube in `share/licenses/phpXY-ioncube/`; as FreeBSD `devel/ioncube`, Remi `php-ioncube-loader` and Arch `php-ioncube_loader` install it |

- openssl in two kinds, one of the two: `phpXY-openssl` and `phpXY-openssl-legacy` (the
  legacy provider of OpenSSL: RC4, Blowfish, DES, CAST5, MD4).
- ftp, mysqlnd, swoole and openswoole without OpenSSL, and each as a variant with the
  OpenSSL of `openssl`, one of the two per module (aZ, 10.11.2026):
  `phpXY-ftp-openssl` (FTP over SSL), `phpXY-mysqlnd-openssl`, `phpXY-swoole-openssl`,
  `phpXY-openswoole-openssl`. `phpXY-mysqlnd` makes TLS to the server through the module
  openssl when a site asks for it and has no logins caching_sha2_password and
  sha256_password (MySQL 8 and later; MariaDB has neither): `phpXY-mysqlnd-openssl` has
  them. The modules on mysqlnd go with one of the two: `phpXY-mysqli-openssl`,
  `phpXY-pdo_mysql-openssl` (5.6 also `php56-mysql-openssl`), `phpXY-openswoole-openssl`
  and `php74-swoole-openssl` with `phpXY-mysqlnd-openssl`. Swoole 6.1 and 6.3 (8.1 to
  8.5) need no mysqlnd (aZ, 11.11.2026: its option only made mysqlnd a module to load;
  their hooks of mysqli and PDO MySQL work without it) and go with either; swoole 6.3
  (8.2 to 8.5) has no build without OpenSSL, so `phpXY-swoole` has it and there is no
  `phpXY-swoole-openssl`.
- redis in four packages, one of the four (aZ, 11.11.2026; the same files): `phpXY-redis`
  without compression, `phpXY-redis-lz4`, `phpXY-redis-zstd` and `phpXY-redis-lz4-zstd`
  with the lz4 of `liblz4` and the zstd of `zstd` (`Redis::OPT_COMPRESSION` of a site; 5.6 has only
  `php56-redis`: phpredis 4.3.0 knows neither). All with igbinary and sessions in Redis.
- gd of 5.6 also as `php56-gd-t1lib`, one of the two (aZ, 11.11.2026): with T1lib, the
  PostScript Type 1 fonts of `imagepsloadfont()` and `imagepstext()` (gone from PHP 7.0),
  on libt1 of our `devel/t1lib`: the official port without X11, with the fixes of the
  vulnerabilities of t1lib 5.1.2 it lacks, as Gentoo carries them (CVE-2010-2642,
  CVE-2011-0433, CVE-2011-5244, CVE-2011-0764, CVE-2011-1552, CVE-2011-1553,
  CVE-2011-1554).
- `phpXY-swoole` and `phpXY-openswoole` can both be installed; the ini of openswoole is
  off (they define the same classes), its package message says how to switch.
- `phpXY-imagick7` (or `phpXY-imagick6`) and `phpXY-gmagick` can both be installed and are both on in
  one PHP (08.12.2026: our GraphicsMagick exports every name with the prefix Gm, none of ImageMagick,
  imagick no longer refuses gmagick, and the phpt tests of each module give the same results with the
  other loaded, in either order); installing gmagick also makes the CLI profile gmagick
  (`/usr/local/etc/php74-gmagick`: gmagick on, imagick off; `php74-profile gmagick script.php`) for
  the scripts that run with it, which stays when the package is removed.
- Not built: the modules that need a library of the ports (enchant, imap, ldap, odbc,
  pdf, pdo_dblib, pdo_firebird, pdo_odbc, pdo_pgsql, pgsql, pspell, snmp).
- A special build (a static PHP, the options of a server of its own) is not a port
  here: `azbsd-ports.sh` of [azsupport/php-src](https://github.com/azsupport/php-src) makes it.

## The ports

- **The ports of the libraries** (aZ, 26.11.2026: every library a port of its own; 14.12.2026:
  at the origins of the official ports, under the names of their packages, in `/usr/local`):
  the 42 of [The packages](#the-packages) (`textproc/libxml2`, the package `libxml2`;
  `devel/icu`, `icu` ...), each the shared library of the official port of its origin, in its
  place on a server and in the builds of this tree (its epoch too: `graphics/gd`, `devel/icu`,
  `security/libssh2`, `databases/sqlite3`), which our packages link: our ports link each
  other's shared libraries, never a static or bundled copy of a library another of our ports
  has (aZ, 10.11.2026). What our packages take of a library, not all of the official package
  (aZ, 14.12.2026: no libasprintf, libgmpxx, libturbojpeg; the official packages are no
  measure of it). Built from its official port of the pinned commit (or the release of
  its take line) by [`tools/azbsd-build.sh`](tools/azbsd-build.sh) `--lib <library>`
  with its lines of [`azbsd/azbsd/files/deps.conf`](azbsd/azbsd/files/deps.conf) (`lib`, `take`,
  and `needs`: the libraries it needs, its dependencies to build and to run); its Makefile is
  written from those lines by [`tools/azbsd-lib-ports.sh`](tools/azbsd-lib-ports.sh)
  (`--write`; [`tools/check-tree.sh`](tools/check-tree.sh) runs its `--check`), and its build
  stops when they differ; the rest is
  [`azbsd/azbsd/Makefile.lib`](azbsd/azbsd/Makefile.lib). It builds for `/usr/local`, where
  the packages of the libraries it needs are, installs into a stage of its work (`DESTDIR`,
  nothing into the `/usr/local` of the machine) and packages the files it wrote there: the
  library (the hints of ldconfig, no run path), its headers, `.pc` files (`libdata/pkgconfig`)
  and `*-config`, its manifest (`share/azbsd/interface/<library>.txt`), its licences
  (`share/licenses/<package>/`) and `share/azbsd/versions/<library>.txt`. Until 14.12.2026
  the ports `azbsd/<library>`, the packages `azbsd-<library>` in `/usr/local/azbsd` with the
  run path `/usr/local/azbsd/lib`. It depends on `azbsd/services` to run; libssh2,
  libzip and libevent on `security/openssl` (`USES=ssl`), libzip on `archivers/zstd` too.
- **`azbsd/services`**: the package `azbsd-services`, the trigger of the services
  (`share/pkg/triggers/azbsd-services.ucl`, [`Mk/bsd.overlay.mk`](Mk/bsd.overlay.mk)), which
  every library port depends on to run. The ports that link a library take its `.pc` files
  from `/usr/local/libdata/pkgconfig` with the pkgconf of the ports, as the official ports do
  (until 14.12.2026 a script in the work of the port, `Mk/azbsd-pkg-config.mk`).
- **`azbsd/azbsd`**: the package `azbsd`, the static tree `/usr/local/azbsd/static` (static,
  position independent: the libraries of `deps.conf` of the kind static, the bundled curl
  among them) of the static PHP builds of `azbsd-ports.sh` of azsupport/php-src: frozen
  (aZ, 14.12.2026: for now, so as not to spend on it), its Makefile is
  [`azbsd/azbsd/Makefile.frozen`](azbsd/azbsd/Makefile.frozen), so it is neither built nor
  published, and no port depends on it. Its confs stay where they are, as the sources of the
  library ports and `ftp/curl`: [`files/deps.conf`](azbsd/azbsd/files/deps.conf),
  `files/deps/`, `files/curl.conf`, `files/curl-deps.conf` and `files/curl/` (the last three
  as those of azsupport/php-src, `tools/curl-sync-check.sh`); `Makefile.common` and
  `Makefile.lib` next to them are those of the library ports.
- **`x11-fonts/fontconfig`** (aZ, 26.11.2026): the package `fontconfig` in the place of the
  official one, its name and files in `/usr/local`: the official port as it is (2.18.4,
  [`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), on
  the expat and FreeType of azbsd (`textproc/expat2`, `print/freetype2`); its interface
  counts as that of a library port (its manifest has the line `prefix /usr/local`, as
  theirs). The static fontconfig was in the static tree, frozen since 14.12.2026.
- **`ftp/curl`**: the package `curl` in the place of the official one: `bin/curl` and
  `lib/libcurl.so.4` (only `curl_*` exported), the libcurl of every package (the PHP
  module curl, git: one libcurl, aZ 10.11.2026), the options of the official port but
  NTLM, which curl 8.24.0 removed, against the shared libraries of azbsd
  ([`tools/curl-build.sh`](tools/curl-build.sh)).
  Build and run: `libidn2`, `libpsl`, `libssh2`, `libnghttp2`, `brotli`, `zstd`,
  `openssl`.
- **`ftp/curl-impersonate`** (aZ, 16.11.2026): curl-impersonate 2.4.2 of lexiforest in the
  place of the official port, built from source, the program and the library:
  `bin/curl-impersonate`, the 49 wrappers `curl_<browser>` (POSIX sh, no bash),
  `lib/libcurl-impersonate.so.4` (the program links it) with its headers in
  `include/curl-impersonate`, `curl-impersonate-config` and its `.pc`: the layout of the
  official port, so that `ftp/py-curl-cffi` (below) builds on it. c-ares, brotli,
  zstd, libidn2 (IDN) and libpsl (PSL; aZ, 16.11.2026: as in `ftp/curl`) of azbsd and zlib
  of the base system, shared; the library is curl 8.23.0 with the
  patch of upstream, with these in it alone, static, their symbols hidden: BoringSSL with
  the patch of upstream, nghttp2 1.63.0 (1.65 dropped the priorities the HTTP/2 of the
  browsers sends), nghttp3 1.15.0 and ngtcp2 1.20.0 with the patches of upstream (the
  HTTP/3 of the browsers); the fixes of CVE-2026-27135 (nghttp2), CVE-2026-40170 (ngtcp2),
  the conncache fix of `ftp/curl` and those of curl 8.24.0 for CVE-2026-111480, 111481,
  111950, 111951, 111954, 125700 and 125701; no static libraries; the CA certificates of the
  base system. Build and run: `c-ares`, `libidn2`, `libpsl`, `brotli`, `zstd`.
- **`ftp/py-curl-cffi`** (aZ, 16.11.2026): the package `py312-curl-cffi` of our
  `python312`, the official port as it is ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)):
  curl_cffi 0.17.0, its extension on the `libcurl-impersonate.so` of
  `ftp/curl-impersonate` (nothing downloaded), for `yt-dlp --impersonate` (yt-dlp
  2026.10.26 takes curl_cffi 0.10.x to 0.17.x); `py312-cffi` and `py312-certifi` ours
  (aZ, 26.11.2026). Build and run: `curl-impersonate`, `python312`, `py312-cffi`.
- **`multimedia/ffmpeg`**: the package `ffmpeg` in the place of the official one:
  `bin/ffmpeg` and `bin/ffprobe` (the libraries of FFmpeg in them) with only what the
  video sites need ([`multimedia/ffmpeg/files/ffmpeg.conf`](multimedia/ffmpeg/files/ffmpeg.conf)),
  linking x264, dav1d, SVT-AV1 (AV1 and AVIF written, aZ 11.11.2026) and libwebp of azbsd.
  FFmpeg 9.1 before its port (a take line of `ffmpeg.conf`; aZ, 22.11.2026: a release
  of the same major line is taken when it has security fixes): it has the fixes the
  patches of 9.0.2 here brought from release/9.0 and master (the CVEs of 2026 that reach
  what is built here among them), and those of master up to 19.11.2026; after it, the
  fixes of master for the AAC encoder
  ([`files/ffmpeg/fix-aacenc-*.patch`](multimedia/ffmpeg/files/ffmpeg), each with its
  upstream commit, what and why: the coefficients of a 5.1 layout restored, the
  scalefactor chain of the NMR coder, the default of 9.1, kept legal, the re-encoding
  of a frame that does not fit bounded instead of endless).
  Build and run: `libx264`, `dav1d`, `svt-av1`, `webp`, `mozjpeg`.
- **`graphics/libimagemagick6`** and **`graphics/libimagemagick7`** (aZ, 14.11.2026): the
  libraries of ImageMagick 6 and 7 in packages of their own, so that the module imagick of
  PHP needs no programs: `libMagickCore-6`, `libMagickWand-6` and
  `libMagickCore-7.so`, `libMagickWand-7.so` in `/usr/local/lib`, their headers, `.pc`
  files and `MagickWand-config` (ImageMagick 7 in `/usr/local/bin`, ImageMagick 6 in
  `/usr/local/libexec/ImageMagick-6/bin`: the same names), `etc/ImageMagick-6` and
  `etc/ImageMagick-7` with our policy, which the libraries read (until 14.12.2026 in
  `/usr/local/azbsd`, ImageMagick 7 with its static libraries for the static imagick of
  the frozen static tree). JPEG, PNG, WebP, GIF, HEIC and AVIF only; ImageMagick 6 with
  the fix OpenBSD carries for an image with a broken EXIF or 8BIM profile, which
  6.9.13-60 did not write at all ([`files/imagemagick6-write-profiles.patch`](graphics/imagemagick6/files/imagemagick6-write-profiles.patch),
  ImageMagick6 issue 427). JPEG with the accurate DCT of mozjpeg at every quality, where
  ImageMagick takes the fast one up to `-quality 90`: at the same quality about 1% smaller
  at 80 and about 9% at 90 (aZ, 25.11.2026;
  [`imagemagick7/files/imagemagick7-jpeg-accurate-dct.patch`](graphics/imagemagick7/files/imagemagick7-jpeg-accurate-dct.patch),
  [`imagemagick6/files/imagemagick6-jpeg-accurate-dct.patch`](graphics/imagemagick6/files/imagemagick6-jpeg-accurate-dct.patch));
  `-define jpeg:dct-method=ifast` still takes the fast one. Build and run: `freetype2`,
  `lcms2`, `libheif`, `mozjpeg`, `png`, `webp`, `fontconfig`.
- **`graphics/imagemagick6`**, **`graphics/imagemagick7`** and
  **`graphics/imagemagick67`** (aZ, 14.11.2026; `graphics/ImageMagick6`, `ImageMagick7` and
  `ImageMagick67` until 17.12.2026): the programs, which conflict with each
  other: `imagemagick6` has `bin/convert`, `identify`, `mogrify`, `composite` and the
  others of ImageMagick 6, `imagemagick7` `bin/magick` and the usual names linked to it,
  `imagemagick67` both, ImageMagick 6 with 6 at the end (`convert6`, `identify6`, ...);
  each depends on the libraries of its ImageMagick (`imagemagick67` on both). The
  modules `phpXY-imagick7` and `phpXY-imagick6` (the same `imagick.so`, so they conflict
  too) depend on `libimagemagick7` and `libimagemagick6`. Build and run: the libraries of
  their ImageMagick, as `libimagemagick6` and `libimagemagick7`.
- **`graphics/graphicsmagick`**: the package `graphicsmagick` (`GraphicsMagick` of
  `graphics/GraphicsMagick` until 17.12.2026) in the place of the official
  one: `bin/gm`, built as our ImageMagick, with JPEG, PNG, WebP, GIF, BMP, HEIC and
  AVIF only; with no policy file, the coders it registers and an empty `delegates.mgk` take
  its place (`files/graphicsmagick.conf`). `gm` links its shared `libGraphicsMagick` and
  `libGraphicsMagickWand` (symbol prefix `Gm`) in `/usr/local`, with
  `GraphicsMagick-config`, which gmagick of PHP links too (`--with-gmagick=/usr/local`; until
  14.12.2026 in `/usr/local/azbsd`, with static libraries for the frozen static tree).
  Build and run: `freetype2`, `lcms2`, `libheif`, `libzip`, `mozjpeg`, `png`, `webp`.
- **`misc/mc`**: the package `mc` in the place of the official one: Midnight Commander
  with the editor, the subshell, the charsets and SFTP, without X11, translations and
  Aspell ([`misc/mc/files/mc.conf`](misc/mc/files/mc.conf): what and why), built by
  [`tools/mc-build.sh`](tools/mc-build.sh) on GLib of `devel/glib20`, libssh2 and S-Lang of azbsd
  (the screen library: the default of mc, in the place of the ncurses of the base system;
  aZ, 20.11.2026), shared, with the fixes of `files/*.patch` (taken from upstream after 4.8.33, from
  Gentoo, Debian, NetBSD and Alpine, and two of ours: each patch says where from, what
  and why; tested by `tools/mc-test.sh` where a terminal in
  script(1) can show them). In a subshell of tcsh the history (Up, `history`,
  `~/.history`) keeps what one types there or at mc's command line and none of mc's own
  lines: the cd that follows a panel runs by a key bound with `bindkey -c`; the
  directories stay in mc's own history (Alt-Shift-H, Alt-Y, Alt-U). A copy (F5, F6
  across directories) clones the blocks where the file system
  can (upstream's file cloning of #5082, [`files/copy-clone-1.patch`](misc/mc/files/copy-clone-1.patch)
  and its fix `copy-clone-2-reget.patch`; mc-build.sh runs autoreconf for its
  `configure.ac` and checks `HAVE_COPY_FILE_RANGE` and `HAVE_FILE_CLONING_BY_RANGE`, and runs
  its unit test): on FreeBSD by `copy_file_range(2)` with `COPY_FILE_RANGE_CLONE`, which ZFS
  does by block cloning when `vfs.zfs.bclone_enabled` is 1 (the default of FreeBSD 15.x):
  the copy takes no new space and no time, its blocks shared until one of the two files
  changes them; elsewhere (another pool or file system, UFS, cloning off) mc copies as
  before. Off: Options, Configuration, "Use COW file cloning", or `file_cloning=false` in
  `~/.config/mc/ini`. zip, jar, 7z, rar and ISO images open as a directory with
  [`files/ubsdtar`](misc/mc/files/ubsdtar), on `tar` of the base system (libarchive),
  without Perl, 7-Zip or unrar (a file of an encrypted zip fails at once: `tar` asked for
  its passphrase on the terminal, and mc waited); Perl, zip and GNU diff give what they
  give (writing into zip, the deb and rpm helpers, `mcdiff`) once they are installed.
- These seven: the version of the official port at the pinned commit (or of the take
  line of its conf) with the build stamp as `PORTREVISION`; every distfile in the fetch
  phase; tests after the install: `tools/ffmpeg-test.sh`,
  `imagemagick-test.sh`, `curl-test.sh`,
  `azbsd-test.sh`, `mc-test.sh`.
- **`devel/pcre2`** and **`devel/pcre`**: the official ports
  ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), PCRE2 10.49 and PCRE 8.45 (its last
  release): the PCRE of PHP (7.4 to 8.6 `--with-external-pcre`, 5.6
  `--with-pcre-regex`), Apache, git, wget, mc (GLib) and MariaDB, and nginx later (aZ,
  10.11.2026). With a fix each that the releases lack (in `EXTRA_PATCHES`, not in the
  hash of the ports that need them: a fix inside a shared library, as for azbsd): PCRE2
  the backward scans of `pcre2_dfa_match()` and of the JIT `\X` bounded by the checked
  part of a UTF subject (GHSA-9qww-pwc4-77qq, the patches of SUSE,
  [`files/patch-GHSA-9qww-pwc4-77qq`](devel/pcre2/files/patch-GHSA-9qww-pwc4-77qq)),
  PCRE the name table of a compiled pattern initialised (Fedora,
  [`files/patch-name-table`](devel/pcre/files/patch-name-table)).
- **`devel/git`**: git without Perl (send-email, svn, the cvs scripts), Python, Tcl/Tk,
  gettext, expat (`git http-push`), the manual pages and the user and rc.d script of git
  daemon; HTTPS through our `curl`, PCRE2 (`git grep -P`) of `pcre2`, iconv of libc.
- **`www/apache24`** and **`www/mod_maxminddb`**: Apache 2.4.72 with prefork only (a
  module) and the modules of the servers (cgi, env and headers too; everything else off), no SSL,
  APR and APR-util of azbsd (shared: those of mod_php too), PCRE2 of `pcre2`;
  mod_maxminddb with libmaxminddb of azbsd.
- **`databases/memcached`** and **`databases/memcached-openssl`**: memcached without TLS,
  SASL, DTrace and the docs, libevent of azbsd; the variant with TLS on the OpenSSL of the
  base system; one of the two.
- **`devel/gearmand`** and **`devel/gearmand-openssl`** (aZ, 16.11.2026): Gearman 2.2.0 of
  18.10.2026 — the job server gearmand, the client library libgearman (of the modules
  `phpXY-gearman`), the tools gearman and gearadmin. The FreeBSD tree has none any more
  (`devel/gearmand-devel` removed 20.04.2021, `devel/gearmand`, 1.0.6 of 2013, 04.04.2024):
  a port of this tree after the last official one. With the fixes of master after 2.2.0
  (background jobs without a unique ID lost by the persistent queue, a client blocked on
  one connection or sending without TLS, a server that did not stop, a division by zero
  of gearman); the persistent queue of aZ in SQLite (libsqlite3 of azbsd; no MySQL,
  PostgreSQL, Redis, memcached, Tokyo Cabinet); libevent of azbsd; Boost.Program_options and
  libuuid of the official ports linked in at build time; `gearmand-openssl` with TLS on the
  OpenSSL of `openssl`; one of the two. The rc.d script: on 127.0.0.1:4730, the queue
  in `/var/db/gearmand/gearmand.sqlite` (`gearmand_listen`, `gearmand_port`,
  `gearmand_queue`; TLS by `gearmand_flags`).
- **`textproc/manticore14`** and **`textproc/manticore32`** (aZ, 16.11.2026; the line 32 in the
  place of 31 since 20.11.2026): Manticore Search 14.7.6 of 29.11.2025 (the last of the line 14)
  and 32.2.25 of 18.12.2026 (upstream fixes no older line), one of the two;
  the FreeBSD tree has no port of it (`textproc/sphinxsearch` only). searchd, indexer,
  indextool, spelldump, wordbreaker, index_converter; Galera (replication: `CREATE
  CLUSTER`), its module in `share/manticore/modules` (Boost 1.89+ fixed); ICU of azbsd; OpenSSL
  of the base system (shared, not the static one upstream links); Boost.Context and
  Boost.Filesystem of the official ports linked in at build time; zstd of `zstd` and expat of azbsd, the
  libcurl of our `ftp/curl` and the client of MariaDB loaded when used (dlopen, as upstream
  builds it); xxHash of azbsd (its header); RE2, libstemmer (Snowball 3.0.3), cctz, CRoaring,
  uni-algo, nlohmann/json and cppjieba built in from distfiles (cmake downloads nothing). The config
  `/usr/local/etc/manticore.conf` (the default path of the programs), its sample in RT
  mode on 127.0.0.1 (9312, 9306 MySQL, 9308 HTTP), data `/var/db/manticore`, the user
  `manticore`; time zones: `share/manticore/tzdata` a link to `/usr/share/zoneinfo`. The rc.d
  script `manticore` with profiles (`manticore_profiles`: one searchd per config, the pid
  file read from it). CMake 4: `CMAKE_POLICY_VERSION_MINIMUM=3.5` for the dependencies.
  Not built: the ODBC and PostgreSQL sources of indexer, Buddy.
- **`textproc/manticore14-columnar`** and **`textproc/manticore32-columnar`**: the libraries
  searchd loads from `share/manticore/modules` — columnar storage, secondary indexes, KNN
  and the auto embeddings (Rust: models of HuggingFace by candle, OpenAI, Voyage and Jina
  over HTTPS with rustls; Oniguruma of azbsd) — and their `_avx2` builds (and `_avx512` for
  32), as upstream builds them, but each with its dependencies (streamvbyte, FastPFOR) built for
  it: upstream builds them once for `_avx2` and `_avx512`, and `_avx2` could get those of
  `_avx512`, which stop searchd on a CPU without AVX-512; the build fails on an instruction of
  AVX-512 in the plain or the `_avx2` libraries; Manticore Columnar 9.0.0 for 14.7.6, 14.5.10
  (`2cb6761d`) for 32.2.25.
- **`textproc/manticore-lemmatizer`**: the dictionaries of the lemmatizers of Manticore Search, the
  same files for both lines, every one Manticore gives (`de.pak`, `en.pak`, `ru.pak`: AOT,
  `lemmatize_de`, `lemmatize_en`, `lemmatize_ru` and their `_all`; `uk.pak`: `lemmatize_uk` of 32),
  in `/usr/local/share/manticore`, where searchd looks by default; a package of its own (no package
  of Manticore pulls it); `/usr/local/etc/manticore.d/lemmatizer.conf` (the section `common` with
  `lemmatizer_base`) made at install when no section `common` is in the config.
- **`databases/mariadb1011-server`** and **`databases/mariadb1011-client`**: MariaDB 10.11
  with the options of aZ (of the engines of the options InnoDB only; no GSSAPI, wsrep,
  RocksDB, Spider, Mroonga, S3, CONNECT with ODBC and XML, HashiCorp Vault, AWS key
  management), the socket `/tmp/mysql.sock` compiled into the server and the client
  library and in `my.cnf.sample` (`/tmp` is a memory disk on the servers, tmpmfs), the
  PID file in `/var/run/mysql`; PCRE2 of `pcre2`, lz4 of `liblz4`, fmt of azbsd, zstd of `zstd`, zlib (not the
  copy MariaDB has), OpenSSL of `openssl`, libedit of the base system (not the GNU readline of
  azbsd, as bash, psql and BIND: MariaDB is GPLv2 only, readline 6 and later GPLv3, and
  MariaDB takes such a readline only in a build not for distribution). 10.11.20 ahead of the
  official 10.11.19 (aZ, 16.11.2026): MDEV-42025 (before the authentication, the
  database name of the handshake without a limit of its length), MDEV-41432 (a check of
  privileges missing), MDEV-40374, three crashes, the fixes of the CONNECT engine; its
  Connector/C has the fix of the regression CONC-821 of 10.11.19 (`ead038d`), whose
  patch is out.
- **`ftp/vsftpd-ext`** and **`ftp/vsftpd-ext-openssl`**: vsftpd-ext with its rc.d script
  (RC_SCRIPT; [`files/vsftpd.in`](ftp/vsftpd-ext/files/vsftpd.in): the official one, with its check of
  `/etc/inetd.conf` only where the file is there, as a base built `WITHOUT_INETD` has none); the variant with SSL (VSFTPD_SSL, the OpenSSL of `openssl`); one of
  the two. With the fix of CVE-2021-3618 (ALPACA) as vsftpd 3.0.5 has it
  ([`files/patch-CVE-2021-3618`](ftp/vsftpd-ext/files/patch-CVE-2021-3618)): an HTTP
  method or the 11th unknown command before the login closes the connection, a TLS
  client whose ALPN does not offer `ftp` is refused, `ssl_sni_hostname`. And fixes of
  ours, which upstream does not have (each file says what and why):
  [`files/patch-CVE-2026-119567`](ftp/vsftpd-ext/files/patch-CVE-2026-119567):
  `cmds_allowed` and `cmds_denied` take `XMKD`, `XRMD`, `XCWD`, `XCUP`, `XPWD` and
  `P@SW` as `MKD`, `RMD`, `CWD`, `CDUP`, `PWD` and `PASV` (a denied `MKD` was done as
  `XMKD`); [`files/patch-deny_file`](ftp/vsftpd-ext/files/patch-deny_file): `deny_file`
  denies the paths through a denied directory too (with `{*.mp3,*.mov,.private}`,
  `.private/secret` was not denied);
  [`files/patch-CVE-2026-119568`](ftp/vsftpd-ext/files/patch-CVE-2026-119568): a data
  connection over TLS resumes only a session of its own login (no stateless session
  tickets: their key was the same for every login, and `require_ssl_reuse` took the
  session of another one). And of Debian:
  [`files/patch-deny_file-realpath`](ftp/vsftpd-ext/files/patch-deny_file-realpath):
  `deny_file` by the real path too, the part of the fix of CVE-2015-1419 vsftpd-ext lacks
  (a symbolic link to a denied directory or file, made other than by FTP, led past it;
  the greedy `*` it has already: with `{*.php}`, an upload named `a.php.x.php` is
  refused); [`files/patch-pam-exec-hang`](ftp/vsftpd-ext/files/patch-pam-exec-hang): a
  login hung when a PAM module had started and reaped a process of its own (pam_exec).
  And of openSUSE:
  [`files/patch-no-stderr-on-control-connection`](ftp/vsftpd-ext/files/patch-no-stderr-on-control-connection):
  the client socket was the stderr of a session, so what a library printed there (NSS,
  PAM, libwrap) went to the FTP client.
- **`net/3proxy`** and **`net/3proxy-openssl`**: 3proxy 0.9.9.3, the LTS line of upstream
  (07.11.2026), for its security fixes: the official port has 0.9.5, which upstream no
  longer supports. With the three fixes of the 0.9 branch after it (a pcre rule without an
  ACL, tlspr and a short ServerHello, the credentials of an earlier request on a
  keep-alive connection taken for the next), built with CMake with the names and paths of the
  official port (`httppr`, `mycrypt`, `/var/log/3proxy`, its sample config and rc.d
  script) and links by the 0.9.5 names of the plugins (`StringsPlugin.so`,
  `TrafficPlugin.so`, `pamauth.so`; PCRE is inside 3proxy since 0.9.7, a
  `pcre_plugin` line is taken as it is); PAM, PCRE2 of `pcre2`; without TLS, as the
  official port, users with NT passwords too (as in 0.9.5); the variant with TLS on the
  OpenSSL of `openssl` (TLS servers and clients, MITM); one of the two.
- **`mail/postfix`** and **`mail/postfix-mysql`** (aZ, 15.11.2026): Postfix 3.11.7, the
  official port with the options of aZ (those of his servers): EAI, PCRE2, TLS and
  TLSRPT; no Berkeley DB of the ports, blocklistd, CDB, LDAP, LMDB, MongoDB, NIS,
  PostgreSQL, Cyrus SASL (Dovecot SASL is always built in), SQLite and the test
  programs. ICU of azbsd (its headers alone in a directory of the work), PCRE2 of
  `devel/pcre2`, `libtlsrpt` of `mail/libtlsrpt`, the OpenSSL of `openssl`;
  `postfix-mysql` (a slave port, not a flavor) with the MySQL maps on the client of
  `databases/mariadb1011-client`. Tested by `servers-test.sh`: STARTTLS, SMTPUTF8, a
  mail into a Maildir, a `mysql:` map on MariaDB.
- **`mail/dovecot`** and **`mail/dovecot-mysql`** (aZ, 15.11.2026): Dovecot 2.3.21.1, the
  branch 2.3 as long as upstream supports it (only critical security fixes now), the
  official port with the options of aZ: no GSSAPI, CDB, LDAP, PostgreSQL, SQLite, FTS,
  libsodium, libunwind, Lua, LZ4 and libwrap (no `tcpwrap` on his servers); zstd of
  azbsd; `dovecot-mysql` with the SQL driver of MySQL. The security fixes of 2.3 after
  2.3.21.1 (aZ, 16.11.2026: the patches on 2.3.21.1): 28 patches in `files/cve`, those of
  Ubuntu noble-security (2.3.21+dfsg1-2ubuntu6.5) and RHEL 10 (dovecot-2.3.21-22.el10_3)
  in their order: CVE-2022-30550 (never in the branch 2.3), CVE-2026-0394, -27852,
  -27855, -27856, -27857, -27859, -33263, -33603, -40018, -40020, -42006, -42391 and
  -73208 (the three patches of RHEL in one on 2.3.21.1, without its tests); CVE-2025-59031
  by `decode2text.sh` not installed, as upstream removed it; those of Pigeonhole not (no
  port of it here). Tested by `servers-test.sh`: IMAP with STARTTLS (the mail of
  `postfix`), a `passdb sql` on MariaDB.
- **`databases/redis82`** and **`databases/redis82-openssl`** (aZ, 15.11.2026): Redis 8.2.11,
  the official port with JEMALLOC on (the jemalloc of Redis, for `activedefrag`) and
  without TLS; `redis82-openssl` with TLS on the OpenSSL of `openssl`, the same
  files. No modules (JSON, search, time series, probabilistic). The configurations of
  aZ in the place of the redis.conf of Redis: `etc/redis.conf.sample`, the main cache,
  and `etc/redis-session.conf.sample`, the PHP sessions (the profile `session` of the rc
  script: `redis_profiles="redis session"`); on 127.0.0.1 only, without snapshots (the
  variants of a snapshot commented out), lazy freeing on, `hide-user-data-from-log`.
  Tested by `servers-test.sh`: jemalloc, PING, SET, GET, TLS on its port, both
  configurations as they are: what they set, the socket 777, no snapshot on stop.
- **`databases/mongodb80`** (aZ, 18.11.2026): MongoDB 8.0.40 Community, `mongod` and
  `mongos` (the official port: 8.0.38; 8.0.40 has the fixes of 25 CVE of MongoDB Server
  that 8.0.38 lacks), the official port of the pinned tree (its patches, its Bazel distfiles, its rc
  script `mongod`, the user `mongodb`) with the flags of aZ and no options: ThinLTO
  always (`--thin_lto=True`; the official LTO off), `-O3` and the `-march` of the level
  (`--copt`: Bazel takes no CFLAGS, and the official build has neither), no debug symbols
  (`--//bazel/config:debug_symbols=False`); the AVX2 `memchr` of SpiderMonkey by the level
  of the build, on v3 and off on v2 (our patch of `SIMD.cpp` in the place of the official
  NOAVX, which leaves the choice to the CPU at run time). As the official port: the
  allocator of the system (the jemalloc of libc), libunwind off (the backtraces by the
  execinfo of the base system), OpenSSL of `openssl`, no enterprise features; curl
  of `ftp/curl`. The disk cache of Bazel (`AZBSD_PORT_CACHE`, below) goes from run to run:
  a build the time of a run stopped goes on in the next one from the actions it did.
- **`databases/mongodb-tools`** (aZ, 18.11.2026 15:29): the MongoDB Database Tools
  100.20.1 of the official port of the pinned tree, its eight programs (bsondump,
  mongodump, mongoexport, mongofiles, mongoimport, mongorestore, mongostat, mongotop)
  without its options: TLS by crypto/tls of Go (the build tag `ssl`), no SASL (no
  Kerberos), no documents; the Go code for the level of the build (GOAMD64 v3 or v2 by
  its `-march`), `-trimpath`, `-s -w`. mongosh is not a port: the npm package on our
  node24 when it is needed (aZ, 18.11.2026 11:05).
- **`www/nginx`**, **`www/nginx-stream`** and **`www/nginx-image-filter`**
  (aZ, 15.11.2026; `www/nginx-devel` and its modules until 07.12.2026, when aZ took the `-devel`
  away: the only nginx of this tree, the mainline, in the place of the official `www/nginx` of the
  stable branch, its package `nginx` with the epoch 4, above the 3 of that one): nginx 1.31.11 (11.12.2026; 1.31.10 from 24.11.2026, 1.31.9 from 18.11.2026, 1.31.8 before) with seven fixes of freenginx nginx has not (gzip, mp4, charset, the captures of subrequests; since 22.11.2026 a limit on chunk extensions and trailer headers of a request body, the reading of a request body blocked after an error, no reuse of the connection of an HTTP/3 stream while it is reset: of the open pull request 1696 of nginx) and headers-more 0.42 (19.11.2026, with its fix of `more_set_input_headers -r`: an absent header of several values was written through an uninitialized pointer), the options the union of those of the servers of aZ.
  Built in: the modules of nginx FILE_AIO, IPV6, THREADS, WWW, HTTP, HTTP_CACHE,
  HTTP_GZIP_STATIC, HTTP_MP4, HTTP_REALIP, HTTP_SECURE_LINK, HTTP_SLICE, HTTP_SSL,
  HTTP_STATUS (stub_status: its counters are those VTS reads), HTTP_SUB, HTTPV2, HTTPV3, and brotli, headers-more and geoip2 (http), which every server uses, and zstd (aZ, 22.11.2026: nginx-zstd-module 0.1.3 of the fork sysadmin-labs, that of the FreeBSD `www/nginx-module-zstd`: the module of tokers with the spin of a worker on an empty flush buffer, the cut at 131072 bytes and the dropped last buffer fixed; nginx, freenginx and Angie have no zstd of their own): in the core (no `load_module`), before brotli in the chain of the filters (a client of `zstd, br` gets zstd, of `br, gzip` br), with the length of a response given to zstd as a hint and the window of one without a length capped at 512 KiB (at level 3: 1273 KiB of memory for a response of 100 KB in place of 3577; a hint, not a pledge: zstd fails a stream that is not of the pledged length, and the `Content-Length` of a response is not always the length of its body, where gzip and brotli compress it whole), no flush after every buffer of input (the module ended a block of zstd with each one: a proxied page was 5 to 9 percent larger than the same page from a file, one through `sub_filter` 20 percent), and the q-values of Accept-Encoding as nginx takes them for gzip (`zstd;q=0` a refusal). The ready files (aZ, 22.11.2026): `gzip_static`, `brotli_static` and `zstd_static`, each off until a server turns it on, and all alike: a `.zst` before a `.br` before a `.gz` among those that are on, that the client takes and that lie next to the file, then the filters in the same order; `q=0` a refusal; `Vary: Accept-Encoding` (with `gzip_vary`) wherever a ready file is, also for the client that does not take it; none of them takes the gzip filter away from a response it did not serve; a ready file is not compared with the file it was made of (whoever makes them makes them again when the file changes). One `Vary` line (aZ, 22.11.2026; a patch of the core): the `Vary` lines of a response (of an upstream, of `add_header`) and the `Accept-Encoding` of `gzip_vary` go out as a single line, each member once (nginx added its own line without a look at those of the response: two of them behind an upstream with its own `Vary: Accept-Encoding`); only a list of header names is rewritten (the token characters of RFC 9110, 32 members and 1024 bytes at most), anything else stays as without the patch. The two fixes of the cache of the open pull request 1948 of nginx (CERT Polska): a tab between the members of `Vary`, and `*` among them. A response the slice filter puts together for a request with a `Range` is not compressed (aZ, 22.11.2026; by gzip of nginx, brotli and zstd alike): compressed, nginx 1.31.9 sends a 200 with the slice the range begins in for the whole object, and fetches every slice to the end of the object for it; not compressed it is the 206 that was asked for. No `Server` line of nginx itself (aZ, 22.11.2026; built with `-DNGX_HTTP_AZ_SERVER=0`, which `nginx -V` shows): `more_clear_headers 'server'` then has nothing to do, and a `Server` of a backend that is passed goes out as before. Of the open pull requests of nginx (aZ, 22.11.2026: each read against the code of 1.31.9 before it was taken): ACK frames with ECN counts of QUIC handled (949 and 1005: a client that sends them got no response), no busy loop when `SSL_write()` wants to read (2004, with `ssl_early_data`), the length of a slice response checked (1966: an origin that sends a slice too long or too short had its bytes go out among those of the object, with nothing in the log), a 101 of a backend taken only where an upgrade is under way (1941); of 23.11.2026 (aZ): the context of a slice subrequest that an `error_page` sends to a named location (1611: `$slice_range` was empty there, and the whole object of the origin went into the response at the offset of the slice), no signed overflow with a `Content-Range` near the largest offset (1942), and the request body series of freenginx (1943: what a request carries of its body after an error of the reading of it or after it was discarded; `error_page 413` over HTTP/2 and HTTP/3 also where the limit holds in its own location; a discarded body is no body: no `Content-Length` to a proxied backend, where it was `Content-Length: 0`, and `$content_length` empty — `-` in a log — where it was the header of the client, for every request nginx answers itself by `return`, a file or an error page; `r->discard_body` stays set after a discard, which lua-nginx-module reads: after one, `ngx.req.set_body_data()`, `set_body_file()`, `init_body()` and `ngx.req.socket()` fail and `ngx.req.get_post_args()` gives an empty table, as its documentation has it). In nginx itself since 1.31.11, their patches out: no use of a QUIC path retired while its packet is handled (1634) and the lengths of names in the resolver (1858). The compression filters give way to the other connections (aZ, 23.11.2026; pull request 1808 of nginx for gzip, the same in brotli and zstd): no more than `sendfile_max_chunk` bytes of a response (2m unless set) compressed in one iteration of the event loop, where a worker compressed a large file whole before it turned to its other connections (beside a file of 33 MB the slowest small request waited 258 ms with zstd, 645 with brotli and 938 with gzip, a build with ASan; 41 to 46, 80 to 123 and 116 to 141 with the patches); off: the other
  modules of nginx (MAIL among them), NJS, OTEL, Perl, XSLT, GeoIP 1, GSSAPI, VOD and
  every other third-party module. `--with-compat`: the modules only some servers use
  are packages of their own, built from the same nginx: `nginx-stream` (stream
  with realip, ssl and ssl_preread, and geoip2 for stream) and
  `nginx-image-filter` (image_filter), loaded by `load_module`. A module package has a distinfo
  of its own, the archive of nginx and those of its module, and the patches of its module in its
  `files/`, so that a new version of a module builds its package alone, and a new nginx all of
  them (aZ, 07.12.2026): after `make makesum` in `www/nginx`, `sh tools/nginx-distinfo.sh` writes
  the lines of the archive of nginx into the distinfo of each module. OpenSSL of the base
  system, PCRE2 of `devel/pcre2`, zlib of the base system; brotli, libzstd, libmaxminddb and
  libgd of azbsd. Tested by `servers-test.sh`: brotli; zstd (the same bytes after `zstd -d`, Vary, HTTP/1.1, HTTP/2 and HTTP/3, a proxied response, a large one without a length, `zstd, br` zstd, `br, gzip` br, `gzip` gzip, `zstd;q=0` not zstd); `zstd_static`, `brotli_static`, `gzip_static` in each of their 8 combinations with the filters off, on and gzip alone, a page with its ready files and one without, clients of every set of the encodings and with `q=0` (480 requests); the one `Vary` line over HTTP/1.1, HTTP/2 and HTTP/3; no `Server` line over HTTP/1.1, HTTP/2 and HTTP/3 (a page, a 404, the `Server` of an upstream passed and cleared); zstd of a proxied page no larger than of the same page from its file, a body that is not of its `Content-Length` whole; slice with zstd, brotli and gzip on: a `Range` a 206 not compressed, no `Range` the whole object compressed; gzip_static, headers-more, geoip2, the
  stream proxy, image_filter. Patches from Debian (aZ, 16.11.2026): `brotli_static` sets
  `Vary` only where a `.br` file is, as `gzip_static`; geoip2 takes no cached lookup
  result of a database `auto_reload` has closed. From Gentoo (aZ, 16.11.2026): `HTTP_PROXY ""`
  in `fastcgi_params`, `scgi_params` and `uwsgi_params` (httpoxy, CVE-2016-5385: the `Proxy`
  header of a request not passed on to the application as `HTTP_PROXY`), checked by
  `servers-test.sh`. From Angie (aZ, 17.11.2026): `mp4_limit_rate` and `mp4_limit_rate_after`
  of its mp4 module, those of NGINX Plus: the rate of a response limited to a factor of the
  average bitrate of the file after a playback time (`on`: 1.1, after 60s), checked by
  `servers-test.sh`. From Intaro (aZ, 17.11.2026): the watermark of their image_filter
  (`image_filter watermark`, `image_filter_watermark`, `_position`, `_width_from`,
  `_height_from`; github.com/intaro/nginx-image-filter-watermark 62d1468) on the image_filter
  of nginx 1.31.8, the output byte for byte theirs, without the crashes of their file (a
  watermark missing or not PNG, an empty path, rotate under the thresholds) and its read of
  freed memory (the watermark in the top left corner); checked by `servers-test.sh`. Module packages of 17.11.2026 (aZ): `nginx-vts` (nginx-module-vts
  at 128ccd2: the traffic of the server, upstream and cache zones as JSON, Prometheus and an
  HTML page), `nginx-cache-purge` (ngx_cache_purge 4.0.3 since 02.12.2026) and `nginx-testcookie`
  (testcookie-nginx-module at de7ca88, with the fixes of 14.11.2026 for two heap buffer
  overflows and a read past the query); checked by `servers-test.sh`. WebDAV of 18.11.2026
  (aZ): `nginx-dav` (the DAV module of nginx — PUT, DELETE, MKCOL, COPY, MOVE — built
  dynamic with a patch to `auto/options` and `auto/modules`: nginx builds it only into the
  binary; a core of `--with-compat` parses its request headers) and `nginx-dav-ext`
  (PROPFIND, OPTIONS, LOCK, UNLOCK: nginx-dav-ext-module 3.0.1 of sysadmin-labs, the fork
  the official port takes, on libxml2 and libxslt of azbsd; with `DAV: 1,2` when LOCK is
  configured, as Alpine, and without the empty entry its PROPFIND gave for a child it cannot
  stat, such as a broken link); checked by `servers-test.sh`. From OpenResty (aZ,
  18.11.2026): the SSL handshake waits when the callback of the certificate yields
  (`ssl_cert_cb_yield`, as Debian), so that `ssl_certificate_by_lua*` can do non-blocking
  I/O.
- **`www/nginx-lua`** and **`www/nginx-stream-lua`** (aZ, 15.11.2026): Lua
  of nginx, on LuaJIT alone (lua-nginx-module has no standard Lua): `nginx-lua`
  — ndk 0.3.6 and lua-nginx-module 0.10.32rc8; `nginx-stream-lua` —
  stream-lua-nginx-module 0.0.20rc4 with the patch of the official port, on the stream of
  `nginx-stream`. The Lua of nginx is updated by us when its upstreams release, not
  after the FreeBSD ports (aZ, 04.12.2026): its core as the set of the newest release of
  OpenResty (1.31.9.1 of 22.11.2026: LuaJIT v2.1-20261117, lua-nginx-module 0.10.32rc8,
  stream-lua-nginx-module 0.0.20rc4, lua-resty-core 0.1.35rc3, which checks the versions
  of the two modules), the others by their own releases. LuaJIT a port of this tree: the
  official port on the LuaJIT of OpenResty; lua-resty-core 0.1.35rc3 a port of this tree,
  lua-resty-lrucache the official port as it is (`Mk/azbsd-official.mk`); lua-resty-http
  0.18.0 with the run dependency on `www/lua-resty-string` (0.19, a port of this tree) the
  official port misses, its notice of the missing lua-resty-openssl at the debug level and
  the client chain of its mTLS counted with count() (our LuaJIT is built without
  LUA52COMPAT); `www/lua-resty-http-openssl` the same with `security/lua-resty-openssl`
  (1.10.0, a port of this tree) for its mTLS, one of the two installs; lua-vips
  (`graphics/lua51-vips`, on the libvips of `graphics/vips`) and lbase64
  (`converters/lua51-base64`) ports of this tree in the place of luarocks; not built:
  inspect, patch, lua-fs-module, luasocket (the scripts of aZ do not need them). Tested by
  `servers-test.sh`: LuaJIT and resty.core in nginx, base64, resty.http and its mTLS, vips
  with the savers and options of resize.lua, Lua in a stream server.
- **`www/aria2`** (aZ, 15.11.2026): aria2 1.37.0, the official port with LIBXML2 of
  its default and CARES, without STATIC, NLS and the docs, and without LIBUV, SQLITE
  and SSH2 (aZ, 17.11.2026: the event poll is kqueue anyway; the cookies of the
  browsers and SFTP are not needed, and each adds code that can be vulnerable):
  libxml2 and c-ares of azbsd, OpenSSL of `openssl` and zlib of the base system; with the fix of
  openSUSE for `IOFile::getLine()` (a read before the buffer on the stack, 16.11.2026).
  `www/aria2-ssh2` (aZ, 19.11.2026): the same with SSH2 (SFTP, the libssh2 of azbsd), the
  package `aria2-ssh2`; one of the two on a server.
- **`devel/py-pip`** (aZ, 15.11.2026): pip 26.3.1 for our `python312`, ahead of the
  official 23.3.2 (CVE-2025-8869), from its source of PyPI by flit_core; `bin/pip`
  only, as the official package.
- **`devel/php84-composer`** and its slaves `devel/php56-composer` … `php83-composer`, `php85-composer`, `php86-composer`
  (aZ, 15.11.2026): Composer 2.11.4 (2.2.34 for 5.6) of the releases of GitHub (the
  file of getcomposer.org) as `bin/composerXY`, which runs `libexec/composerXY.phar`
  with `bin/phpXY`, for every PHP side by side; the modules of the official port
  (ctype, filter, intl, mbstring, phar, curl; json for 5.6 and 7.4). Tested by
  `check-php.sh`: its version, an autoloader made offline.

- **`dns/bind920`** and **`dns/bind-tools`**: BIND 9.20, as in the official tree the
  tools a slave of the server port, with the options of aZ: TCP_FASTOPEN and IDN, without
  GSSAPI, DNSTAP, LMDB (`rndc addzone` keeps the zones in a `.nzf` file), the statistics
  channels (STATS_JSON, STATS_XML), FIXED_RRSET and LARGE_FILE; no manual pages and no
  headers of the libraries of BIND. `named` with its rc.d script and
  `/usr/local/etc/namedb` as the official port; the tools (dig, host, nslookup, delv,
  nsupdate, the DNSSEC ones) with IDN. libuv, liburcu, nghttp2 (DNS over HTTPS),
  libidn2 and readline (the line editing of nslookup and nsupdate, not the libedit of the
  base system) of azbsd, OpenSSL of `openssl`, zlib of the base system.
- **`dns/unbound`**: Unbound 1.26.3 in the place of local_unbound of the base system,
  which the servers build WITHOUT_UNBOUND (aZ, 20.11.2026: a package is updated as the
  others, the resolver of the base system only with the system, cut down and with its own
  startup scripts): the official port as the resolver of the server itself, with ECDSA
  (the DNSSEC algorithms 13 and 14), LIBEVENT, THREADS and TCP Fast Open (TFOCL, TFOSE, as
  TCP_FASTOPEN of BIND); without DNSCrypt and DNS over HTTPS for clients, the modules of
  other libraries (DYNLIB), the event API of libunbound (EVAPI), GOST (RFC 8624), DNSTAP,
  Redis cache, Python, Munin, AAAA filter, client subnet, manual pages and docs. expat
  and libevent of azbsd, OpenSSL of `openssl`. `unbound` with the rc.d script unbound of the official port
  (unbound_enable, profiles, unbound-anchor before the start), `/usr/local/etc/unbound`
  with unbound.conf.sample.
- **`graphics/vips`**: libvips 8.19 (aZ, 11.11.2026: for a Lua script of nginx that
  converts images on the fly) with aZ's formats: JPEG (mozjpeg), PNG (libpng), WebP,
  HEIC/AVIF (libheif of azbsd: both loaded, AVIF saved with SVT-AV1), GIF (load built in, save with cgif and
  libimagequant), with ICC profiles (lcms2), EXIF (libexif) and SIMD (Highway; ORC, the
  other choice, only without Highway). No TIFF, SVG, PDF, JPEG XL, ImageMagick or
  GraphicsMagick, text, FFTW and the other official options; not the loaders of
  Analyze, Radiance, PPM and QOI, the deprecated vips7 API, the C++ API, the static
  library, the manual pages and the translations. mozjpeg, png, webp, libheif, lcms2 and expat
  of azbsd; glib, libexif, cgif, libimagequant and highway of their ports of this tree; zlib
  of the base system. For images of the web, `VIPS_BLOCK_UNTRUSTED=1` in the environment
  of nginx (`env VIPS_BLOCK_UNTRUSTED=1;` in the main context of nginx.conf; the message
  of the package says so) keeps libvips from its untrusted loaders. Updated here when
  libvips has a new release, not after the official port (aZ, 03.12.2026: as ImageMagick
  and FFmpeg): 8.19.0 (30.11.2026; the official port 8.18.7) with its DoS checks on by
  default (`VIPS_UNLIMITED` turns them off), APNG in pngload and pngsave, the overflow of
  `invert` and the margin check of `affine` fixed.
- **`net-im/rocketchat89`** (aZ, 18.11.2026; `net-im/rocketchat8` until 07.12.2026, named
  now after the line of Rocket.Chat it builds, as `rocketchat91`: [MOVED](MOVED)): Rocket.Chat
  8.9.2, the Meteor bundle of Rocket.Chat (`rocket.chat-8.9.2.tgz`) on `www/node24`, in
  `/usr/local/www/rocketchat89`, run by the rc script `rocketchat89` as the user `rocketchat`
  with the environment of `/usr/local/etc/rocketchat89.conf`, the log
  `/var/log/rocketchat89.log`; its database MongoDB 8.0 as a replica set. The npm modules at
  the versions 8.9.2 was built with, checked against the advisory database of npm, with
  the fixes aZ agreed (`Makefile.npm`). Every native module built here: argon2, bcrypt,
  isolated-vm, deasync, sodium-native (on libsodium 1.0.22), gc-stats, @napi-rs/pinyin
  (Rust), esbuild 0.28.1 and 0.28.2 (Go), sharp 0.35.5 on libvips 8.18.8 built in the port
  (with the fixes `graphics/vips` carried as patches on 8.18.7), static in sharp, with the
  formats of sharp-libvips 1.3.4 (JPEG, PNG, WebP, GIF, AVIF and HEIF, TIFF, SVG, text, ICC,
  EXIF, Ultra HDR, the C++ API) on the shared libraries of azbsd and of this tree;
  ThinLTO. No binary of another system in the package.
- **`graphics/tiff`**, **`print/harfbuzz`**, **`converters/fribidi`**, **`x11/pixman`**,
  **`graphics/cairo`**, **`x11-toolkits/pango`**, **`graphics/librsvg2-rust`**,
  **`graphics/libultrahdr`** (aZ, 18.11.2026 16:02): the libraries of the libvips of
  `rocketchat89` and `rocketchat91` that `graphics/vips` does not take, ours in the place of the official
  ports, shared, with the options of sharp-libvips 1.3.4 and LTO: libtiff 4.7.2 (JPEG,
  WebP, Deflate; no JBIG, LERC, libdeflate, LZMA, ZSTD, tools, C++); HarfBuzz 15.0.0
  (FreeType, GLib; no subset, raster, vector, GPU, Cairo, ICU, utilities); FriBidi
  1.0.18 and pixman 0.46.4 (the official ports, no OpenMP); Cairo 1.18.6 (FreeType,
  fontconfig, PNG, pixman, GLib; no zlib, so no PDF, PostScript and script surfaces,
  no X11); Pango 1.59.0 (Cairo, HarfBuzz, FriBidi, fontconfig; no Xft, libthai, tools);
  librsvg 2.63.4 (Cairo, Pango, libxml2; no GIF and WebP in an SVG, PDF, PostScript,
  AVIF, gdk-pixbuf, rsvg-convert); libultrahdr 2.0.2 (mozjpeg; no examples). FreeType,
  libpng, mozjpeg, WebP, libxml2 of azbsd and fontconfig of `x11-fonts/fontconfig`, by
  `LIB_DEPENDS` on their ports.
- **`x11-fonts/dejavu`** (aZ, 18.11.2026 16:35 and 19:58): the DejaVu fonts 2.37 of the
  official port as it is, with what `USES=fonts` adds to run it: fc-cache of
  `x11-fonts/fontconfig` (a port of this tree since the split of azbsd), fc-cache when it installs (without fontconfig the fonts of
  `openjdk21` failed: no libfontconfig). `rocketchat89` and `rocketchat91` need them (the sans-serif of the
  letters of its avatars). `USES=fonts:fc` since 26.11.2026: no mkfontscale, an X11 tool
  (the font index of an X server).
- **`www/youtrack`** (aZ, 08.12.2026): YouTrack Server of JetBrains, which ships it only as the
  Docker image `jetbrains/youtrack` since 2025.2; its application (`/opt/youtrack` of the image:
  Jetty, Hub and YouTrack, the database Xodus) is Java and runs as it is on the OpenJDK of FreeBSD
  (2026.3.21046 in a jail on our `openjdk21` and on the official `openjdk25`: the setup, a project,
  an issue, a workflow in JavaScript, a backup, a restart). No file of JetBrains is in the package
  (the YouTrack Server License Agreement lets no one hand YouTrack to others): the command
  `youtrack` fetches a version from Docker Hub on the server (`youtrack fetch [version]`: the
  layers that copy into `/opt/youtrack`, their sha256 checked against their digests, unpacked as
  they are into `/usr/local/youtrack/<version>`), switches to it (`youtrack upgrade [version]`:
  the service stopped, conf and data copied to `/var/db/youtrack/upgrade-backups`, the link
  `/usr/local/youtrack/current`, the service started; the version before stays, and the databases
  have no way back but the copy) and lists them (`youtrack versions`); the rc script `youtrack`
  runs it with daemon(8) as the user `youtrack` on the Java of `youtrack_java` (our `openjdk21` by
  default: the image runs on Java 21), the data in `/var/db/youtrack`, the logs in
  `/var/log/youtrack`. On FreeBSD the text recognition of images is off (Tesseract of JavaCPP is
  built for Linux and Windows only), and GraalJS runs the JavaScript of workflows in its
  interpreter.
- **`multimedia/qt-faststart`**: `bin/qt-faststart`, `tools/qt-faststart.c` of FFmpeg
  9.1 (public domain): the official port expired on 30.06.2022 (ffmpeg `-movflags
  +faststart` does the same); kept for compatibility until it is no longer needed (aZ,
  10.11.2026).
- These: tests after the install, `tools/servers-test.sh` (git
  grep -P, Apache with the modules of the servers on a port of its own, memcached,
  MariaDB on its default socket `/tmp/mysql.sock`, named with a zone of its own asked by
  dig over UDP and TCP and by an IDN name, rndc, vips with JPEG, WebP, PNG and GIF,
  vsftpd-ext and vsftpd-ext-openssl (what the fixes above close refused, uploads named
  `a.php.x.php` or through a link to a denied directory too; curl gets a file over FTP
  and FTPS and uploads one; the TLS 1.3 tickets live 7 days at most), the libraries of
  each).
- **`www/yt-dlp`**: the package `yt-dlp` in the place of the official one: the official
  port as it is, at a newer release of yt-dlp (the grabbers of the video sites need the
  extractors of the latest), depending on our `multimedia/ffmpeg` and, by the option
  IMPERSONATE (on by default, aZ, 16.11.2026), on our `ftp/py-curl-cffi` (`--impersonate`); its
  other Python packages ours too, on our `python312` and `py312-sqlite3` (the official ports
  as they are, aZ, 26.11.2026), and `www/py-yt-dlp-ejs` ours (the wheel of PyPI: its
  scripts built, no deno), whose scripts node of `node24` runs: yt-dlp enables deno alone
  by default, so `files/patch-yt__dlp_options.py` and `files/patch-yt__dlp_YoutubeDL.py`
  make node the default of `--js-runtimes` and of the API (not a configuration file:
  yt-dlp reads that of the system only from `/etc`). Its release follows those of
  GitHub, not the official port (aZ, 12.11.2026): a new one goes into the port, is built
  and is published by itself ([yt-dlp from GitHub](#yt-dlp-from-github)). Tests after the install:
  `tools/ytdlp-test.sh` (an HLS stream from a local server, fixed by
  our ffmpeg into MP4, as the grabbers download).
- **`www/gallery-dl`**: the package `gallery-dl` in the place of the official one: the
  official port as it is (aZ, 04.12.2026), at the latest release of gallery-dl (the
  extractors of the sites change with every release), on our `python312` with our
  `www/py-requests` and `databases/py-sqlite3`; its configuration file of the system is
  `/usr/local/etc/gallery-dl.conf` (the post-patch of the official port), its source the
  sdist of PyPI (the releases of GitHub have no files). Its release follows those of
  GitHub, not the official port: a new one goes into the port, is built and is published by
  itself ([gallery-dl from GitHub](#gallery-dl-from-github)). Tests after the install:
  `tools/gallerydl-test.sh` (a download from a local server into the directory of the
  configuration file of the system, the download archive of SQLite).
- **`lang/perl5.42`**: the package `perl5` (`/usr/local/bin/perl`) in the place of the
  official one (aZ, 11.11.2026: our Perl and Python under the package names of FreeBSD,
  so that the `p5-*` packages of the FreeBSD repository work with them): the official
  port as it is, Perl 5.42.3, the default version of the pinned tree (with the fix of
  CVE-2026-15534 of blead, which 5.42.3 lacks: `files/patch-CVE-2026-15534`), with its options
  (threads, MULTIPLICITY, 64-bit integers, the shared `libperl`; no GDBM) and the `-O3`
  of the builds, without DTrace (`OPTIONS_UNSET` of every build here): the probes of
  DTrace are compiled into the core of Perl only (`mydtrace.h`: `USE_DTRACE` and
  `PERL_CORE`), so an XS module takes nothing of DTrace, and those of FreeBSD's packages,
  built against its perl with DTrace, load and run with ours. Tests after the install:
  `tools/perl-test.sh` (the `Config` of ours against that of
  FreeBSD's `perl5`, the libraries, every XS module of Perl; official `p5-*` packages with
  XS installed over it as on a server: JSON::XS, DBI with DBD::SQLite, Text::CSV_XS,
  YAML::XS, Net::SSLeay and IO::Socket::SSL with TLS on 127.0.0.1 and others, their
  symbols against our `libperl`; an XS module built against it).
- **`lang/python312`**, **`databases/py-sqlite3`**, **`math/mpdecimal`** and **`lang/python3`**: Python 3.12,
  the `PYTHON_DEFAULT` of the pinned tree, as the official port with its options (LTO,
  PYMALLOC, IPV6 on; libmpdec of `math/mpdecimal`, the official port as it is) but NLS (off,
  as everywhere: aZ, 16.11.2026; the gettext module reads `.mo` files itself) and its
  files, so that the official `py312-*` packages install over our `python312` and use it
  (aZ, 11.11.2026); libffi (`_ctypes`), expat (`pyexpat`) and readline of azbsd (their
  library ports in `/usr/local`, until 14.12.2026 with the run path `/usr/local/azbsd/lib`),
  OpenSSL of `openssl`, ncurses, zlib, bzip2 and liblzma of the base system.
  `py312-sqlite3`, the official port with its
  flavours, on the SQLite of azbsd. No gdbm and tkinter (as the official package; aZ: not
  needed). Its version is that of the official port (`Mk/Uses/python.mk` reads it there).
  With gh-115627 as RHEL carries it for its Python 3.12 (00462, upstream in 3.13 only):
  `SSL_ERROR_SYSCALL` was taken by the return value of `SSL_read_ex()`, so with the
  OpenSSL 3.5 of the base system a connection reset under load came as an EOF, not as
  `OSError` (the HTTPS of yt-dlp goes through it); and gh-134100 as Gentoo carries it (a
  use-after-free on an error path of a relative import).
  `lang/python3`: the official meta port as it is (aZ, 11.11.2026), `bin/python3`,
  `bin/pydoc3`, `python3.pc` and the like as links to those of Python 3.12, depending on
  our `python312`. The build tools a port needs only to build (Python, Perl, meson: of
  the ports of azbsd, `ftp/curl`, `devel/glib20`, `graphics/vips`, `www/node24`) are the official
  packages, not ours (`tools/build.sh`); a port that runs with Python or is a module of
  it (`www/yt-dlp`, `www/npm-node24`, `databases/py-sqlite3`) takes ours.
  A switch of `PYTHON_DEFAULT` or `PERL5_DEFAULT` in `Mk/bsd.default-versions.mk` of
  freebsd-ports main opens an issue of the
  [upstream check](https://github.com/azsupport/php-src#upstream-check) of
  azsupport/php-src: the `py3XX-*` and `p5-*` packages of FreeBSD built after it need a
  Python or Perl of that version. Tests after the install:
  `tools/python-test.sh` (`python3` and `python3.12`, the
  libraries of each module, TLS with the CA store of the base system, hashlib, ctypes,
  decimal, expat, sqlite3, gettext, readline, the compressions; `py312-six` and
  `py312-markupsafe` of FreeBSD over our `python312`).
- **`java/openjdk21`**, **`devel/jna`** and **`devel/apache-ant`**: the JDK of
  `textproc/elasticsearch68`, `textproc/opensearch211`, `textproc/opensearch217` and
  `textproc/opensearch219`, and of OpenSearch 3.x later, and the JNA of the four, ours (aZ, 11.11.2026: a
  server with Elasticsearch gets nothing of a desktop; the official OpenJDK pulls
  about 50 packages of one, X11, fonts, ALSA, HarfBuzz with GLib and Python, giflib,
  PNG, javavmwrapper, the official `jna` libX11 and libXt; 12.11.2026: one JDK for
  them all: OpenSearch 2.x and Elasticsearch 6 do not run on JDK 24 and later, where
  the Security Manager is disabled for good, and OpenSearch 3.x needs 21 at least),
  with the names, origins, versions and paths of the official packages. `openjdk21`
  takes the version, distinfo and patches of the official port of the pinned commit
  as they are (a new version comes with the pin; of its patches the two that link
  fontconfig are left out, by name and SHA-256) and builds OpenJDK 21 headless
  (`--enable-headless-only`: `libawt_headless`, no `libawt_xawt` and
  `libsplashscreen`, so giflib and libpng stay bundled and unused; without the
  headers of X11 too, with the change of OpenJDK for that backported, JDK-8376684 of
  04.02.2026: 21u needs them headless, to compile and in its configure,
  `NEEDS_LIB_X11` of `make/autoconf/libraries.m4`), without sound (no ALSA and
  `libjsound` on FreeBSD, as on AIX and OpenBSD: `javax.sound` finds no devices) and
  without DTrace, on the libjpeg (mozjpeg), FreeType and Little CMS of azbsd (in
  `/usr/local/lib`, linked by three libraries of the JDK alone, no run path to them),
  the zlib of the base system and the HarfBuzz it bundles (no port of ours has it);
  no fonts and no javavmwrapper (no `/usr/local/bin/java`: Elasticsearch and
  OpenSearch take `JAVA_HOME`); CUPS and the headers of fontconfig (`x11-fonts/fontconfig`) only to
  build, no dependency on them to run (aZ, 26.11.2026). fontconfig is not linked: OpenJDK loads `libfontconfig.so.1` with dlopen by
  its name when it needs the fonts of the system, and the rtld of FreeBSD looks for
  it in `LD_LIBRARY_PATH`, the run path of `bin/java`, the ldconfig hints and `/lib`,
  `/usr/lib` (that of `/usr/local/lib` when another package installed it): with our packages only Java has no fonts
  at all (every use of a font throws `java.lang.InternalError` of
  `sun.font.FontManagerFactory`, a font file too; Elasticsearch draws no text), with
  `fontconfig` and fonts installed (`pkg install dejavu`, which brings `fontconfig`) it takes those
  (in `tools/java-test.sh`: the families of DejaVu, text
  drawn). `jna`: JNA of the official port the same way,
  without JAWT (`-DNO_JAWT` on FreeBSD, as JNA builds for Android and macOS) and X11,
  its `libjnidispatch.so` on the shared libffi of azbsd instead of the static copy it
  bundles, and installed as a file too, `lib/jna/libjnidispatch.so` (aZ, 11.11.2026:
  with `-Djna.boot.library.path=/usr/local/lib/jna` JNA loads it from there instead of
  extracting it from the jar into a temporary directory at every start;
  `elasticsearch68` does so since 12.11.2026, with `-Djna.nounpack=true` and a
  dependency on that file: its process maps it, and its system call filter, set
  through JNA, is on, `tools/elastic-test.sh`; `opensearch211`, `opensearch217`
  and `opensearch219` the same, `tools/opensearch-test.sh`); built with
  our `openjdk21` and `apache-ant` (aZ, 12.11.2026; Ant the official port with
  `JAVA_VERSION` 21, `bin/ant` on the `java` of `openjdk21`): one JDK in the build;
  JNA compiles for Java 8 (`javac --release 8`; the port checks the class file
  version, 52). The ports check
  what they build (every ELF of the JDK without the libraries of X11, ALSA, giflib,
  libpng, HarfBuzz and fontconfig; the libraries of azbsd in `/usr/local/lib`, no run path
  but `$ORIGIN`; the dependencies to run: the libraries of azbsd only). Tests after the install:
  `tools/java-test.sh` (`openjdk21`: headless, ImageIO with
  JPEG and PNG, an ICC conversion, text, `AudioSystem`, TLS 1.3 on 127.0.0.1, the
  libraries of azbsd in the process, `ldd` of every ELF file of the JDK (the libraries
  of the JDK, of the base system and of the library ports alone, nothing of X11),
  `getpid()` through JNA, from the jar and from `lib/jna`, a dot product through the
  Vector API of `jdk.incubator.vector`, a file mapped as a `MemorySegment` and
  `getpid()` through the `Linker` of FFM, as OpenSearch 2.19 and 3.x use them; the
  classes of `jna.jar` for Java 8; `bin/ant` on `openjdk21`, a jar it builds run on
  the JDK; the dependencies of the packages, those of `elasticsearch68` `bash`, `jna`
  and `openjdk21`).
- **`lang/phpXY`** and **`www/apache24-phpXY`** (5.6, 7.4, 8.1, 8.2, 8.3, 8.4, 8.5, 8.6): the core
  `phpXY` and the Apache module `libphpXY.so`, each from the official port of the commit
  of its version (the table above); PCRE2 is that of `devel/pcre2` (5.6: PCRE of
  `devel/pcre`), not the one the fork bundles (aZ, 10.11.2026).
- **The module ports** `phpXY-<module>` (59 per version, 61 for 7.4, 58 for 8.5, 56 for 8.6): the names without
  "pecl", the origins as the official ports or ours (`graphics/php74-gd`,
  `databases/php74-redis`), the ini `ext-NN-<module>.ini`, that of openswoole off.
- **The compiler of PHP** (every version, aZ 09.11.2026): GCC 16 of the ports
  (`lang/gcc16`) builds the cores, the Apache modules and the modules, a build dependency
  only: no file needs a library of GCC (`-static-libgcc`; a run path, if any, `/usr/local/lib`
  alone, where the libraries of the ports are). The Zend VM of PHP 7 and later keeps its registers in global register variables
  with GCC, not with clang: the CLI of 7.4 is 33–44% faster than with the base clang 19,
  that of 8.3 36–38% without OPcache and 5–15% with OPcache and its JIT
  ([bench.sh](https://github.com/azsupport/php-src/blob/master/tools/bench.sh) of php-src).
  The modules with C++ (intl, swoole, openswoole) and imagick and gmagick (they link the
  OpenMP runtime of the compiler) keep the base clang. The annotation `azbsd_cc` of each
  package says which (`pkg info -A php74`); [`Mk/Uses/azgcc.mk`](Mk/Uses/azgcc.mk).

## The layout of PHP on a server

The versions side by side, nothing shared between them; for 7.4 (the others the same
with their own number, and the API of their modules: 5.6 `20131226`, 8.1 `20210902`,
8.2 `20220829`, 8.3 `20230831`, 8.4 `20240924`, 8.5 `20250925`, 8.6 `20261112`; 8.5 and 8.6 have OPcache in
their core, no module `php85-opcache` or `php86-opcache`):

| What | For 7.4 |
|---|---|
| Programs | `bin/php74`, `bin/phpize74`, `bin/php-config74`; `sbin/php74-fpm` (`php74-fpm`), `bin/php74-cgi` (`php74-cgi`) |
| Configuration | `etc/php74/`: `php.ini` (from `php.ini-production`, kept when changed), `php.ini-production`, `php.ini-development`, `php-fpm.conf` of `php74-fpm` (pid `/var/run/php74-fpm.pid`, log `/var/log/php74-fpm.log`), `php-fpm.d/www.conf` (`listen /var/run/php74-fpm.sock`, owner and group `www`, mode 0660) |
| Modules | `lib/php/20190902/<module>.so`, loaded by `etc/php74/conf.d/ext-<NN>-<module>.ini` (from its `.ini.sample`, kept when changed; `NN`: 10 OPcache, 18 session, 20 json and a module that needs no other, 30 one that does) |
| Headers | `include/php74/php/...`; those of a module in `include/php74/php/ext/<module>/` |
| Build files | `lib/php74/build` |
| php-fpm | `etc/rc.d/php74_fpm` of `php74-fpm` (`php74_fpm_enable`), so that the php-fpm of several versions run at once |
| Apache | `libexec/apache24/libphp74.so`, `etc/apache24/modules.d/280_mod_php74.conf` |
| Data | `share/php74`, the manual pages with the suffix in `share/man` |

## A server and the repository azbsd

The repository is the files of the release `azbsd15.1-amd64v3` of this repository
(`azbsd15.1-amd64v2` for a CPU without AVX2): the release of the FreeBSD of a server, which
its url names by the variables of pkg, `azbsd${VERSION_MAJOR}.${VERSION_MINOR}`: on 15.1 pkg reads
`azbsd15.1-amd64v3`, and once the server runs 15.2, `azbsd15.2-amd64v3` (that release is published
before the servers move to 15.2). Its catalog is signed with the key of
aZ; [`keys/azbsd.pub`](keys/azbsd.pub) is its public key (the same key as
[`freebsd/azbsd.pub`](https://github.com/azsupport/php-src/blob/master/freebsd/azbsd.pub) of
azsupport/php-src; SHA-256
`2620217e69f7bf680f4e78d51fd2135bb55dbd8709fa0b78cd217975a801c4e6`).

On a server, as root, for x86-64-v3 (for x86-64-v2: `amd64v2` in the address); `sha256`
must print the SHA-256 above:

```sh
mkdir -p /usr/local/etc/pkg/repos /usr/local/etc/pkg/keys
fetch -o /usr/local/etc/pkg/keys/azbsd.pub https://raw.githubusercontent.com/azsupport/ports/main/keys/azbsd.pub
sha256 /usr/local/etc/pkg/keys/azbsd.pub
printf '%s\n' 'azbsd: { url: "https://github.com/azsupport/ports/releases/download/azbsd${VERSION_MAJOR}.${VERSION_MINOR}-amd64v3", signature_type: "pubkey", pubkey: "/usr/local/etc/pkg/keys/azbsd.pub", priority: 100, enabled: yes }' > /usr/local/etc/pkg/repos/azbsd.conf
grep -qs '^PKG_RWHICH_DATABASE' /usr/local/etc/pkg.conf || echo 'PKG_RWHICH_DATABASE = NO;' >> /usr/local/etc/pkg.conf
pkg update -r azbsd
```

The line in `/usr/local/etc/pkg.conf` (`PKG_RWHICH_DATABASE = NO`): pkg 2.9 does not fetch the list of all the files
of the packages of each repository at each update of its catalog, nor compress it with zstd at level 19 ("Compressing
files", a minute or two for FreeBSD-ports); that list serves `pkg rwhich` only.

### A server with ImageMagick, GraphicsMagick or p5-SNMP_Session

The ports of this tree are named in lower case since 17.12.2026 (aZ, 08.12.2026), as most systems
name the packages of this software: `ImageMagick6`, `ImageMagick7` and `ImageMagick67` are
`imagemagick6`, `imagemagick7` and `imagemagick67` (`graphics/imagemagick6`, `-7`, `-67`),
`GraphicsMagick` is `graphicsmagick` (`graphics/graphicsmagick`) and `p5-SNMP_Session` is
`p5-snmp_session` (`net-mgmt/p5-snmp_session`; the module of Perl is `SNMP_Session` as it was). The
programs, the configuration (`etc/ImageMagick-6`, `etc/ImageMagick-7` with our policy) and the
libraries (`libimagemagick6`, `libimagemagick7`, which keep their names; those of `graphicsmagick`)
are those of before. The repository has the new names only, and pkg moves to them only when it is
told: a server renames its packages in the database of pkg, then upgrades them in place. Each line
renames one package only where it is installed (`pkg info -e`), so the block may run again;
`ImageMagick67` comes before `ImageMagick6`, whose name is a part of its own:

```sh
pkg query -g '%n-%v %o %R' '*ImageMagick*' '*GraphicsMagick*' '*SNMP_Session*'
pkg update -r azbsd
pkg info -e ImageMagick67 && pkg set -y -p -o graphics/ImageMagick67:graphics/imagemagick67 && pkg set -y -p -n ImageMagick67:imagemagick67
pkg info -e ImageMagick6 && pkg set -y -p -o graphics/ImageMagick6:graphics/imagemagick6 && pkg set -y -p -n ImageMagick6:imagemagick6
pkg info -e ImageMagick7 && pkg set -y -p -o graphics/ImageMagick7:graphics/imagemagick7 && pkg set -y -p -n ImageMagick7:imagemagick7
pkg info -e GraphicsMagick && pkg set -y -p -o graphics/GraphicsMagick:graphics/graphicsmagick && pkg set -y -p -n GraphicsMagick:graphicsmagick
pkg info -e p5-SNMP_Session && pkg set -y -p -o net-mgmt/p5-SNMP_Session:net-mgmt/p5-snmp_session && pkg set -y -p -n p5-SNMP_Session:p5-snmp_session
pkg upgrade -y -r azbsd
pkg query -g '%n-%v %o %R' 'imagemagick*' 'graphicsmagick' 'p5-snmp_session'
```

The first command lists what is renamed: every line must name the repository `azbsd` (the packages
of FreeBSD have the old names: `ImageMagick7` of the repository `FreeBSD`, or a package of another
repository with such a name, would be renamed as well: stop then). `pkg set -p -o` replaces the old
origin with the new one, `pkg set -p -n` the old name with the new one, in the package and in the
dependencies of others (`mrtg` on `p5-snmp_session`, the modules gmagick of PHP on
`graphicsmagick`); nothing is installed or removed. `pkg upgrade -r azbsd` then upgrades them from
the repository, with the same files, an edited policy kept (`@config`); nothing is restarted for
it. [`tools/azbsd-renames.sh`](tools/azbsd-renames.sh) does the same, the repository of each
package checked. A server that is not moved keeps the old packages, no longer upgraded, until the
packages of FreeBSD of these names are newer than ours: `pkg upgrade` then puts those in their
place, without our policy and options.

### A server of the libraries of before 14.12.2026

Since 14.12.2026 the libraries of azbsd are packages of the official names, their files in
`/usr/local` (`libxml2`, `icu`, `png`, ...: [The ports](#the-ports)), not `azbsd-<library>` in
`/usr/local/azbsd`, and the package `azbsd` (the static tree) is no longer published.
`pkg upgrade -r azbsd` takes the packages built since, which depend on the new library
packages; the packages `azbsd-<library>` of before stay, needed by nothing, until
`pkg autoremove` (they came as dependencies), and the services keep the libraries of before
until they restart. A server with an official package that has files of these (`jpeg-turbo`:
`libjpeg.so.8`, as `mozjpeg`) is to look at the upgrade first, `pkg upgrade -n -r azbsd`.
The package `azbsd` stays until `pkg delete azbsd`.

### A server of the names before 14.12.2026

From 13.12.2026 to 14.12.2026 the releases were `azbsd-15-amd64v3` and `azbsd-15-amd64v2`;
since 14.12.2026 they are `azbsd15.1-amd64v3` and `azbsd15.1-amd64v2`, the version of FreeBSD in
the name, and a server reads its release by the variables of pkg (aZ). The releases of the names
before stay as they were and are not published any more. A server moves to the new name so (the
url of the release; one pinned to a snapshot keeps it):

```sh
sed -i '' -E 's#/releases/download/azbsd-15-amd64(v[0-9])"#/releases/download/azbsd${VERSION_MAJOR}.${VERSION_MINOR}-amd64\1"#' /usr/local/etc/pkg/repos/azbsd.conf
pkg update -f -r azbsd
```

### A server of the names before 07.12.2026

Until 07.12.2026 the releases were `azsupport-fbsd15-amd64-v3` and `azsupport-fbsd15-amd64-v2`;
since then the architecture and its level are one token, `amd64v3` and `amd64v2`, as Ubuntu
names its variants (aZ, 07.12.2026). The releases of the old names stay as they were and are
not published any more. A server moves to the new name so (the url of the release; one pinned
to a snapshot keeps it):

```sh
sed -i '' -E 's#/releases/download/(azsupport|az)-fbsd15-amd64-?(v[0-9])"#/releases/download/azbsd${VERSION_MAJOR}.${VERSION_MINOR}-amd64\2"#' /usr/local/etc/pkg/repos/azbsd.conf
pkg update -f -r azbsd
```

The sed reads `azbsd.conf`; a server that still has `azsupport.conf` or `az.conf` takes the new name from
the sed of its section below.

The same day the versions that are dates took a year of two digits (`azbsd` 20261108 is
261108, `procmail` 3.24.20260812 is 3.24.260812, `yt-dlp` 2026.11.23 is 261123, the others in the
table of the ports): pkg sees them as lower versions, so a package of them that a server has is
installed again once, `pkg install -f -y <package>` (`pkg upgrade` does not take a lower version).

### A server with nginx-devel

The nginx of this tree was `www/nginx-devel`, with the packages `nginx-devel` and
`nginx-devel-<module>`; it is `www/nginx` now, with `nginx` and `nginx-<module>` (aZ): the same
nginx, the mainline, there being no other branch of it here. The repository has no `nginx-devel*`
any more, and pkg moves to new names only when it is told: a server renames its packages in the
database of pkg, then upgrades them in place, nginx running, with the service, the configuration
files, the user and the logs as they were:

```sh
pkg query -g '%n-%v %o %R' '*nginx-devel*'
pkg update
pkg set -y -p -n nginx-devel:nginx
pkg set -y -p -o www/nginx-devel:www/nginx
pkg upgrade -y -g 'nginx*'
pkg query -g '%n-%v %o %R' 'nginx*'
```

The first command lists what is renamed: every line must name the repository `azbsd` (a
package of another repository with `nginx-devel` in its name would be renamed as well: stop
then). `pkg set -p -n` replaces `nginx-devel` with `nginx` in the names of the installed packages
and of their dependencies (`nginx-devel-lua` is `nginx-lua`, and its dependency `nginx`), and
`pkg set -p -o` the same in their origins (`www/nginx-devel-lua` is `www/nginx-lua`); nothing is
installed or removed. `pkg upgrade` then finds the packages of these names in `azbsd`, the
repository each was installed from, newer (`nginx` with the epoch 4), and upgrades them: the same
files, an edited `nginx.conf` kept (an `@sample` file). nginx takes the new binary without a
stop: a new master with it, the old one leaving when its connections end:

```sh
service nginx configtest
service nginx upgrade
```

A server that is not moved keeps the old packages only until the official `nginx-devel` of
FreeBSD is newer than ours: `pkg upgrade` then puts that one in its place, without our patches
and modules, and our module packages of the old version do not load into it.

### A server with elasticsearch6, kibana6 or phpMyAdmin

Elasticsearch, Kibana and phpMyAdmin of this tree are named after the line they build since
07.12.2026 (aZ): the packages `elasticsearch6` and `kibana6` are `elasticsearch68` and `kibana68`
(`textproc/elasticsearch68`, `textproc/kibana68`), `php56-phpmyadmin` is `php56-phpmyadmin49`
(`databases/php56-phpmyadmin49`) and `phpXY-phpmyadmin` is `phpXY-phpmyadmin52`
(`databases/phpXY-phpmyadmin52`). The services `elasticsearch` and `kibana`, their users and
groups, the paths of the configurations, data, logs and pid files are those of before (Kibana in
`www/kibana6`, phpMyAdmin in `www/phpMyAdmin` with its `config.inc.php`). The repository has the
new names only, and pkg moves to them only when it is told: a server renames its packages in the
database of pkg, then upgrades them in place, the services running. Each line renames one package
only where it is installed (`pkg info -e`), so the block may run again; one phpMyAdmin is on a
server:

```sh
pkg query -g '%n-%v %o %R' '*elasticsearch6*' '*kibana6*' '*-phpmyadmin*'
pkg update
pkg info -e elasticsearch6 && pkg set -y -p -o textproc/elasticsearch6:textproc/elasticsearch68 && pkg set -y -p -n elasticsearch6:elasticsearch68
pkg info -e kibana6 && pkg set -y -p -o textproc/kibana6:textproc/kibana68 && pkg set -y -p -n kibana6:kibana68
pkg info -e php56-phpmyadmin && pkg set -y -p -o databases/phpmyadmin:databases/php56-phpmyadmin49 && pkg set -y -p -n php56-phpmyadmin:php56-phpmyadmin49
pkg info -e php74-phpmyadmin && pkg set -y -p -o databases/phpmyadmin5-php74:databases/php74-phpmyadmin52 && pkg set -y -p -n php74-phpmyadmin:php74-phpmyadmin52
pkg info -e php81-phpmyadmin && pkg set -y -p -o databases/phpmyadmin5-php81:databases/php81-phpmyadmin52 && pkg set -y -p -n php81-phpmyadmin:php81-phpmyadmin52
pkg info -e php82-phpmyadmin && pkg set -y -p -o databases/phpmyadmin5-php82:databases/php82-phpmyadmin52 && pkg set -y -p -n php82-phpmyadmin:php82-phpmyadmin52
pkg info -e php83-phpmyadmin && pkg set -y -p -o databases/phpmyadmin5-php83:databases/php83-phpmyadmin52 && pkg set -y -p -n php83-phpmyadmin:php83-phpmyadmin52
pkg info -e php84-phpmyadmin && pkg set -y -p -o databases/phpmyadmin5:databases/php84-phpmyadmin52 && pkg set -y -p -n php84-phpmyadmin:php84-phpmyadmin52
pkg info -e php85-phpmyadmin && pkg set -y -p -o databases/phpmyadmin5-php85:databases/php85-phpmyadmin52 && pkg set -y -p -n php85-phpmyadmin:php85-phpmyadmin52
pkg upgrade -y -r azbsd
pkg query -g '%n-%v %o %R' 'elasticsearch68' 'kibana68' '*-phpmyadmin*'
```

The first command lists what is renamed: every line must name the repository `azbsd` (a
package of another repository with such a name would be renamed as well: stop then). `pkg set -p
-o` replaces the old origin with the new one, `pkg set -p -n` the old name with the new one, in
the package and in the dependencies of others; nothing is installed or removed. `pkg upgrade -r
azbsd` then upgrades them from the repository they came from, with the same files, the edited
configuration files kept (`@sample`); Elasticsearch and Kibana go on running and take the files of
the new packages at their next start, which this move does not need. A server that is not moved
keeps the old packages, no longer upgraded.

The Apache modules of PHP (`apache24-phpXY`) and VirtualBox (`virtualbox72`, `-kmod`,
`-additions`) keep their names; only their directories are new (`www/apache24-phpXY`, before
`www/mod_phpXY`; `emulators/virtualbox72`, `-kmod`, `-additions`, before
`emulators/virtualbox-ose-72`, `-kmod-72`, `-additions-72`). Their next upgrade writes the new
origin; these commands write it at once:

```sh
pkg set -y -p -o www/mod_php:www/apache24-php
pkg set -y -p -o emulators/virtualbox-ose-72:emulators/virtualbox72
pkg set -y -p -o emulators/virtualbox-ose-kmod-72:emulators/virtualbox72-kmod
pkg set -y -p -o emulators/virtualbox-ose-additions-72:emulators/virtualbox72-additions
```

### A server of the repository az

Until 25.11.2026 the repository, its package of libraries and its releases were named
az: `/usr/local/etc/pkg/repos/az.conf` with `keys/az.pub`, the package `az` in
`/usr/local/az`, the releases `az-fbsd15-amd64-v3` and `-v2` (aZ, 25.11.2026: «надо бренд
продвигать»). The key is the same. A server of az moves to azbsd so (its `az.conf`
with the url of the release, not of a snapshot; `-v2` goes to `amd64v2`):

```sh
fetch -o /usr/local/etc/pkg/keys/azbsd.pub https://raw.githubusercontent.com/azsupport/ports/main/keys/azbsd.pub
sha256 /usr/local/etc/pkg/keys/azbsd.pub
sed -e 's#^az:#azbsd:#' -e 's#/az-fbsd15-amd64-\(v[0-9]\)#/azbsd${VERSION_MAJOR}.${VERSION_MINOR}-amd64\1#' -e 's#keys/az\.pub#keys/azbsd.pub#' /usr/local/etc/pkg/repos/az.conf > /usr/local/etc/pkg/repos/azbsd.conf
rm /usr/local/etc/pkg/repos/az.conf /usr/local/etc/pkg/keys/az.pub
pkg update -f -r azbsd
pkg upgrade -r azbsd
pkg delete az
```

`pkg upgrade` takes each package of az from azbsd, where it depends on the package
`azbsd` (`/usr/local/azbsd`); `pkg delete az` then removes `/usr/local/az`, which
nothing needs any more (pkg says so if something still does).

### A server of the repository azsupport

From 25.11.2026 to 13.12.2026 the repository, its package of libraries and its releases were
named azsupport: `/usr/local/etc/pkg/repos/azsupport.conf` with `keys/azsupport.pub`, the package
`azsupport` in `/usr/local/azsupport`, the releases `azsupport-fbsd15-amd64v3` and `-v2`
(`-amd64-v3` and `-v2` before 07.12.2026); since, aZBSD, with azbsd in lower case for every
technical name (aZ, 12.12.2026). The key is the same. A server of azsupport moves to azbsd so (its
`azsupport.conf` with the url of the release, not of a snapshot):

```sh
fetch -o /usr/local/etc/pkg/keys/azbsd.pub https://raw.githubusercontent.com/azsupport/ports/main/keys/azbsd.pub
sha256 /usr/local/etc/pkg/keys/azbsd.pub
sed -e 's#^azsupport:#azbsd:#' -e 's#/azsupport-fbsd15-amd64-\{0,1\}\(v[0-9]\)#/azbsd${VERSION_MAJOR}.${VERSION_MINOR}-amd64\1#' -e 's#keys/azsupport\.pub#keys/azbsd.pub#' /usr/local/etc/pkg/repos/azsupport.conf > /usr/local/etc/pkg/repos/azbsd.conf
sed -i '' 's/enabled[[:space:]]*:[[:space:]]*yes/enabled: no/' /usr/local/etc/pkg/repos/azsupport.conf
pkg update -f -r azbsd
pkg rquery -r azbsd %n | head -n 1
pkg upgrade -r azbsd pkg
pkg upgrade -r azbsd
```

The configuration `azsupport.conf` and the key `azsupport.pub` stay, the repository `azsupport`
disabled (`enabled: no`): the way back is `enabled: yes` and `pkg update -f -r azsupport`.
`sha256` gives `2620217e69f7bf680f4e78d51fd2135bb55dbd8709fa0b78cd217975a801c4e6`. `pkg update -f`
leaves with 0 also when the signature does not verify ("Invalid signature, removing
repository."): `pkg rquery` names a package only when the catalog is there. `pkg upgrade` takes
each package of azsupport from azbsd, where its libraries are the packages `azbsd-<library>` in
`/usr/local/azbsd` (below); the services keep the libraries of before until they restart.
`pkg delete azsupport` then removes `/usr/local/azsupport`, when nothing needs it: `ldd` of the
programs built on the server (and of every ELF file of the packages and under `/usr/local`), the run
paths (RPATH, RUNPATH) and the processes that have a file of it mapped (`procstat -v`) show first what
still does; a server that builds PHP with `azsupport-ports.sh` of azsupport/php-src (`phpXY-static`)
keeps `azsupport` until that script builds against `/usr/local/azbsd/static`:

```sh
pkg delete azsupport
```

### A server after the split of the libraries

From the split (aZ, 26.11.2026: every library of azbsd a port of its own) the shared
libraries of `/usr/local/azbsd` are packages of their own, `azbsd-<library>`
(`azbsd-libxml2`, `azbsd-icu`, ...), `azbsd-services` has the trigger of the services,
`azbsd` the static tree only, `fontconfig` is that of `x11-fonts/fontconfig` of this tree, and
`/usr/local/azbsd/bin/pkg-config` is no more (the builds make their own).

The package `azbsd` keeps the static tree only, which no package needs to run: a server
that builds PHP with `azbsd-ports.sh` (`phpXY-static`) keeps it from `pkg autoremove`
first:

```sh
pkg set -y -A 0 azbsd
```

Every server takes them with one upgrade:

```sh
pkg update -f -r azbsd
pkg upgrade -r azbsd
pkg autoremove -n
```

`pkg upgrade` upgrades our packages and installs the packages of the libraries they link and
`azbsd-services`; each file of the old package `azbsd` (a library, its headers, `.pc`
files, `*-config`, its manifest and licences, the trigger) moves to its new package in the same
transaction, and `bin/pkg-config` goes. `pkg autoremove -n` only says what nothing needs any more.

On a server that does not build PHP with `azbsd-ports.sh`, `pkg autoremove` then takes the
package `azbsd` (the static tree), with the rest it listed:

```sh
pkg autoremove
```

An official `fontconfig` already installed stays official (pkg keeps the repository of an
installed package, `CONSERVATIVE_UPGRADE`); ours in its place:

```sh
pkg install -y -r azbsd fontconfig
```

If pkg refuses the upgrade for a file of the old `azbsd` that a new package has, the
old package goes first (the packages that link its libraries stay, and the upgrade brings
the libraries back; a server with `azbsd-ports.sh` then takes the static tree again, `pkg install -y -r azbsd azbsd`):

```sh
pkg delete -f -y azbsd
pkg upgrade -y -r azbsd
```

Then the services the trigger names (at the end of the upgrade it prints the commands that
restart those rc.conf enables), and the checks of the dependencies and of the files:

```sh
pkg check -d -a
pkg check -s -a
```

Back to a snapshot from before the split (the name below is an example: take one of the
releases):

```sh
sed -i '' -E 's#/releases/download/[^"]*"#/releases/download/azsupport-fbsd15-amd64-v3-20261118-0412"#' /usr/local/etc/pkg/repos/azbsd.conf
pkg delete -f -y `pkg query -g '%n' 'azbsd-*'`
pkg update -f -r azbsd
pkg upgrade -f -r azbsd
```

The upgrade is to be tested in a FreeBSD VM by a workflow `upgrade-test.yml` (not in the tree
yet: a change of `.github/workflows/` waits for aZ) with
[`tools/upgrade-check.sh`](tools/upgrade-check.sh): the packages of a server installed from
the release, upgraded in one transaction to the repository of a branch and checked; once
more with the static tree kept.

Each publish also keeps the whole repository, its catalog and every package, as a
release of its own that does not change: `azbsd15.1-amd64v3-<YYMMDDHHMM>` (UTC,
the time of the publish; `amd64v2-` for x86-64-v2; those before 07.12.2026: `azsupport-fbsd15-amd64-v3-<YYYYMMDD>-<HHMM>`), <!--n:snapshots_last-->the newest 31<!--/n--> of each level
([releases](https://github.com/azsupport/ports/releases),
[`tools/release-snapshot.sh`](tools/release-snapshot.sh)); the release itself has only
the packages of its catalog, as GitHub keeps at most 1000 files in a release. A server
goes back to a snapshot by its url (the name below is an example: take one of the releases), `pkg upgrade -f`
taking the packages of azbsd as they are there, older versions too:

```sh
sed -i '' -E 's#/releases/download/[^"]*"#/releases/download/azbsd15.1-amd64v3-2612141200"#' /usr/local/etc/pkg/repos/azbsd.conf
pkg update -f -r azbsd
pkg upgrade -f -r azbsd
```

and to the release again:

```sh
sed -i '' -E 's#/releases/download/[^"]*"#/releases/download/azbsd${VERSION_MAJOR}.${VERSION_MINOR}-amd64v3"#' /usr/local/etc/pkg/repos/azbsd.conf
pkg update -f -r azbsd
pkg upgrade -r azbsd
```

`priority: 100`: for a package both have (`curl`), pkg prefers azbsd to the repository
of FreeBSD. `pkg update -r azbsd` refuses a catalog whose signature does not verify.
`ffmpeg` of azbsd does not have the shared libraries of the official package
(`libavcodec.so`, ... in `/usr/local/lib`): when another package needs them
(`pkg info -r ffmpeg`), keep the official package. The libraries of azbsd (`libxml2`,
`icu`, `png`, ...; `libimagemagick6`, `libimagemagick7`, `graphicsmagick`) have their files in
`/usr/local` since 14.12.2026, in the place of the official packages (the library ports under
their names; `graphicsmagick` under the name of its port in lower case since 17.12.2026),
with what our packages take (aZ, 14.12.2026: the official packages are no measure of them):
an official package that links `libicuuc.so.76`, `libgd.so.6`, `libasprintf`, `libgmpxx` or
`libturbojpeg` does not work with them.

PHP 7.4 with its modules:

```sh
pkg install -r azbsd php74 apache24-php74 php74-opcache php74-gd php74-mbstring php74-openssl-legacy
```

PHP 8.3 with its modules (installs side by side with 7.4: its own `etc/php83`, `lib/php/20230831`, `include/php83`):

```sh
pkg install -r azbsd php83 apache24-php83 php83-opcache php83-gd php83-mbstring php83-openssl-legacy
```

PHP 8.1 with its modules (side by side as well: `etc/php81`, `lib/php/20210902`, `include/php81`):

```sh
pkg install -r azbsd php81 apache24-php81 php81-opcache php81-gd php81-mbstring php81-openssl-legacy
```

PHP 5.6 with its modules (side by side as well: `etc/php56`, `lib/php/20131226`, `include/php56`):

```sh
pkg install -r azbsd php56 apache24-php56 php56-opcache php56-gd php56-mbstring php56-openssl-legacy
```

PHP 8.2 with its modules (side by side as well: `etc/php82`, `lib/php/20220829`, `include/php82`):

```sh
pkg install -r azbsd php82 apache24-php82 php82-opcache php82-gd php82-mbstring php82-openssl-legacy
```

PHP 8.4 with its modules (side by side as well: `etc/php84`, `lib/php/20240924`, `include/php84`):

```sh
pkg install -r azbsd php84 apache24-php84 php84-opcache php84-gd php84-mbstring php84-openssl-legacy
```

The programs:

```sh
pkg install -r azbsd curl ffmpeg imagemagick67 mc
```

yt-dlp: its Python packages and `node24` are in the repository too (aZ, 26.11.2026):

```sh
pkg install -r azbsd yt-dlp
```

gallery-dl, on Python packages of the repository too (aZ, 04.12.2026):

```sh
pkg install -r azbsd gallery-dl
```

`ffmpeg` is built with the AAC encoder `libfdk_aac` (`--enable-nonfree`, for the
formats of old sites with `-c:a libfdk_aac`; [`files/ffmpeg-nonfree.conf`](multimedia/ffmpeg/files/ffmpeg-nonfree.conf)).
FFmpeg calls such a build unredistributable; its package is in the repository on the
owner's responsibility, until the nonfree part goes (a move to open libraries).

php-fpm of 7.4:

```sh
pkg install -r azbsd php74-fpm
sysrc php74_fpm_enable=YES
service php74_fpm start
```

## The vulnerability database

`pkg audit` (and the daily `periodic security`, 410.pkg-audit) judges the installed packages by
the vulnerability database of FreeBSD, vuxml. For the packages of this repository it is not right
in two cases, so this repository publishes a database of its own, made every day from the vuxml of
FreeBSD by [`.github/workflows/vuxml.yml`](.github/workflows/vuxml.yml) with
[`tools/vuxml/build.py`](tools/vuxml/build.py):

- **Our version formats.** Some packages here carry a date in their version as YYMMDD where FreeBSD
  has YYYYMMDD or YYYY.MM.DD: yt-dlp `261123` for `2026.11.23`, cpu-microcode-amd `260926` for
  `20260926`, luajit-openresty `2.1.261117` for `2.1.20261117`, and the others whose version has a
  date. Each entry of such a package keeps the ranges of FreeBSD for the old format and gets the
  same ranges translated for the new one, the two split at one version (`100000` for yt-dlp,
  `10000000` for a date of 8 digits), so that a server is judged right before its packages move to
  the new format and after.
- **Our patches.** When every CVE of an entry is closed for one of our packages by a patch of this
  tree (in the `files/` of its port), the entry no longer flags our builds that have the patch: its
  range for that package ends below our first build with it, as in
  `<range><ge>0</ge><lt>3.12.16_26112621</lt></range>` (the revision of our packages is the time of
  their build, YYMMDDHH). A CVE counts as closed when a patch closes it (of this tree, of the
  fork azsupport/php-src, of the official port) or our review found the package not affected; the
  first build with a patch is taken from the publications. An entry with even one CVE that we have
  not closed stays as it is.
- **Our names.** A package named here otherwise than in FreeBSD gets the entries of its FreeBSD name
  ([`tools/vuxml/aliases.tsv`](tools/vuxml/aliases.tsv)): apache24-phpXY those of mod_phpXY,
  phpXY-fpm and phpXY-cgi those of phpXY, virtualbox72 those of virtualbox-ose-72, elasticsearch68
  and kibana68 those of elasticsearch6 and kibana6, and the others;
  our nginx, the mainline, those of nginx-devel at its epoch 4 (`<lt>1.31.10</lt>` is
  `<ge>0,4</ge><lt>1.31.10,4</lt>` for it), while those of the stable nginx of FreeBSD (epoch 3)
  judge the official package alone.
- **The libraries in azbsd.** An entry for a library bundled in the package azbsd (curl,
  libssh2, nghttp2, zstd, libxml2 and the rest of `files/deps.conf`) flags the azbsd builds
  whose bundled version of it is in the range: the versions of each published build are read from
  its `VERSIONS` ([`tools/vuxml/azbsd-libs.py`](tools/vuxml/azbsd-libs.py); the file
  `azbsd-libs.tsv` of the release).
- **Open for us.** FreeBSD fixes some entries with a revision of its port (`<lt>6.0_7</lt>`); our
  revision is the build stamp, so pkg never flags our builds of that version. When a CVE of such
  an entry is open for our package in our database, the entry flags all our builds of the version.

Every other entry is that of FreeBSD as it is, and every change has a comment `aZsupport.com: ...`
with its reason beside it in the file. Before it is published, the file is checked with pkg itself
([`tools/vuxml/check.sh`](tools/vuxml/check.sh)): `pkg version -t` on every comparison the
script made, and `pkg audit -f` of the versions of every changed package, in both formats, against
the original file. The links that `pkg audit` prints lead to the entries of FreeBSD.

The file: `https://github.com/azsupport/ports/releases/download/vuxml/vuln.xml.xz` (the release
[`vuxml`](https://github.com/azsupport/ports/releases/tag/vuxml)). A server takes it instead of
that of FreeBSD with one line of `/usr/local/etc/pkg.conf`, then `pkg audit -F` fetches it; with
`security_status_pkgaudit_expiry=0` in `/etc/periodic.conf` the daily `periodic security` fetches
it every day (by default when its copy is older than 2 days):

```sh
grep -q '^VULNXML_SITE' /usr/local/etc/pkg.conf || echo 'VULNXML_SITE = "https://github.com/azsupport/ports/releases/download/vuxml/vuln.xml.xz";' >> /usr/local/etc/pkg.conf
sysrc -f /etc/periodic.conf security_status_pkgaudit_expiry=0
pkg audit -F
```

### Our advisories in the OSV format

What our fixes close before upstream is published as advisories in the [OSV](https://ossf.github.io/osv-schema/)
format: a record per vulnerability that a patch of this tree or of the fork azsupport/php-src closes in our packages,
or that a module of a real ecosystem bundled in a package of ours no longer has because we put a fixed version in its
place (the npm modules of Rocket.Chat). Each record has the id `AZBSD-<year>-<number>`, given once and kept; the CVE
and GHSA ids it is about in `upstream`; our packages in the ecosystem `aZBSD` (their `pkg` names, our versions,
`fixed` at the lowest version of ours seen published with the fix) and a bundled module in its own ecosystem; and the
proof of the dates in `database_specific`: the patch files and where they come from, the day the fix came into this
public tree, the first snapshot of each level with it, the branch of upstream we package and its last release, and
the days Debian, Ubuntu and FreeBSD fixed it. A record stays when upstream fixes the vulnerability later; one whose
fix we no longer claim gets `withdrawn`. Every record is checked against the JSON schema of OSV before it is
published; the prefix `AZBSD` and the ecosystem `aZBSD` are not registered with OSV.

The release [`osv`](https://github.com/azsupport/ports/releases/tag/osv) of this repository has them every day:
`all.zip` (every record; stored, so it has the same bytes wherever it is made), `modified_id.csv` (the newest
changes first), `index.tsv` (a record, its ports and packages) and `README.md` (the fields). The site
[azsupport.com](https://azsupport.com/osv) has the same `all.zip` and each record at `/osv/<ID>.json`, linked from the
page of each port. The job `osv` of [`.github/workflows/vuxml.yml`](.github/workflows/vuxml.yml) packs and publishes
them.

## How it is built

### tools/build.sh

[`tools/build.sh`](tools/build.sh) builds the packages with the ports framework of
the machine it runs on, as root on FreeBSD: in the FreeBSD 15.1 VM of the workflow,
or on a FreeBSD build server.

```sh
git clone https://github.com/azsupport/ports.git
cd ports
sh tools/build.sh
sh tools/install-php.sh 7.4
sh tools/check-php.sh 7.4
```

Some ports only (with the ports of this tree they need), again also when their
package is there, another level, the ports tree of the build server:

```sh
sh tools/build.sh lang/php74 www/apache24-php74
sh tools/build.sh --force lang/php74
env AZBSD_CPUTYPE=x86-64-v2 sh tools/build.sh
env AZBSD_PORTSDIR=/usr/ports sh tools/build.sh
env AZBSD_JOBS=1 sh tools/build.sh
env AZBSD_DRYRUN=1 sh tools/build.sh
env AZBSD_PLAN=1 sh tools/build.sh
env AZBSD_CONFIGURE_CHECK=1 sh tools/build.sh --force
```

What it does, with the logic of poudriere:

- the official tree at the pinned commit (git, depth 1) in `work/freebsd-ports`, reused
  when it is at that commit (`AZBSD_PORTSDIR`: a tree taken as it is, with a warning when
  it is at another commit), this tree as `OVERLAYS` over it;
- `work/make.conf` from [`tools/make.conf.in`](tools/make.conf.in), the make.conf of
  aZ's servers and of aZBSD in the style of style.Makefile(5), in three parts
  (`tools/make-conf.sh`): 1, the world, the kernel and the ports; 2, the world and the
  kernel only; 3, the ports only, read by `AZBSD_BUILD` (`ports` here; a change of part 3
  builds the ports again and not the world, of part 2 the world and no port) (`CPUTYPE` of the level,
  `CFLAGS=-O3 -pipe -fno-strict-aliasing`; the protections of the framework, as the base
  system of FreeBSD 15.1 has them and more (aZ, 25.11.2026): `SSP_CFLAGS=-fstack-protector-strong
  -fstack-clash-protection` (in part 1: the world has it too), `WITH_PIE`, `WITH_RELRO`, `WITH_BIND_NOW`, `WITH_FORTIFY`
  (`-D_FORTIFY_SOURCE=2`), and the same flags in `tools/*-build.sh`; no `-fcf-protection`:
  FreeBSD has no CET for programs;
  `COPTFLAGS=-O3 -pipe` and `KERNCONF=az.st` for the kernel of the servers;
  `JPEG_PORT=graphics/mozjpeg`; `DEFAULT_VERSIONS+=mysql=10.11m perl5=5.42 php=8.3
  python=3.12 ruby=3.4 ssl=base`: the client of `mariadb1011-client` for the ports with
  `USES=mysql`, and neither a default of the pinned tree nor what is installed on a
  machine changes a port; `OPTIONS_SET=GSSAPI_NONE` with `GSSAPI_BASE` unset: no
  Kerberos of the base, which the servers do not have; `OPTIONS_UNSET` of X11, Wayland,
  GUI, DBus, CUPS, debug, DTrace, tests, documentation, manual pages and translations
  (NLS, from 16.11.2026)) with the paths of the run, given to make as
  `__MAKE_CONF`: the `/etc/make.conf` of a build server is neither read nor changed,
  and the options saved by `make config` there do not change a build (`PORT_DBDIR` of
  its own);
- the queue: the ports and the ports of this tree they need (the origins of their
  `*_DEPENDS` that are ours), each after those it needs;
- a port whose origin has a package with the same `azbsd_hash` in the repository is not
  built again (an incremental build; [Versions and rebuilds](#versions-and-rebuilds))
  unless `--force`; a port that fails stops the ports that need it (skipped, with the
  reason);
- each port in a chroot of its own (`work/ch/<key>`, aZ 11.11.2026), made for it in
  seconds and torn down after it, whatever its result: the base system of the machine
  read only (nullfs of `/bin`, `/sbin`, `/lib`, `/libexec`, `/usr/bin`, `/usr/sbin`,
  `/usr/lib`, `/usr/lib32`, `/usr/libexec`, `/usr/include`, `/usr/share`,
  `/usr/libdata`), a copy of its `/etc` (pkg, `resolv.conf`, the users the packages
  add; not `/etc/ssh`), devfs, `/tmp`, an empty `/usr/local` and a pkg database of its
  own; this tree, the official tree, `packages/` and the repository read only at their
  paths; the distfiles, the work directories (`WRKDIRPREFIX`), the packages directory
  of the port and `results/azbsd-results` read-write. The catalogs of pkg are those of the
  run (the machine's, updated once at the start; `pkg -U` in a chroot) and the cache of
  pkg is that of the machine, shared: the official packages of the ports to build are
  fetched at the start, later fetches one chroot at a time. In the chroot the official
  packages of the port's dependencies (and those our packages it gets need to run) come
  by `pkg -c <chroot> install` from the FreeBSD repositories of the machine (never ours,
  `azbsd` or `azbuild`), ours by `pkg -c <chroot> add` of the packages built before or of
  the repository, in the order of the queue (`-f` in the place of an official package
  of the same name); then `make clean package` in it (`chroot`, the environment of a
  login of root with the make.conf of the run and `AZBSD_CPUTYPE`) with
  `USE_PACKAGE_DEPENDS_ONLY=yes` (nothing is built from source but the port itself);
  its log and its time, with those of its chroot and of its dependencies (a line
  `chroots:` in the summary). No build touches the `/usr/local` of the machine: the
  checks after the run see only what they install;
- the build tools of `AZBSD_TOOLS_OFFICIAL` in `tools/build.sh` (`lang/python3`,
  `lang/python312`, `lang/perl5.42`, `devel/meson`, `devel/ninja`, `devel/gmake`, `devel/pkgconf`,
  `lang/rust`, `devel/autoconf`, `devel/autoconf-switch`, `devel/m4`, `devel/binutils`,
  `www/py-requests`) come from the official packages of
  FreeBSD also when this tree has the origin (aZ, 11.11.2026: our Python and Perl link
  libraries of azbsd, which needs them to build): a port that needs one only to build it
  (`FETCH_`, `EXTRACT_`, `PATCH_`, `BUILD_` or `PKG_DEPENDS`) gets the official package
  in its chroot, and the hash of our port is not in its `azbsd_hash`; a port that runs
  with it (`LIB_` or `RUN_DEPENDS`) or builds an extension for it (a `FLAVOR` `py*`)
  gets ours (`results/hashes.txt` names the tools a port gets official); automake
  (`devel/automake`) is ours, the official port as it is: the `Mk/Uses/autoreconf.mk`
  of a new pin can want an automake the official packages do not have yet (19.11.2026:
  `automake>=1.20`, azbsd failed without it), and runs with our autoconf;
- up to `AZBSD_JOBS` ports at once (default 4), in waves: the ports whose ports of this
  tree they need are done form a wave, the biggest first, each in its chroot with its
  log and its own packages directory (two packages with the same files, `php84-mysqlnd`
  and `php84-mysqlnd-openssl`, build side by side); the summary in the order of the
  queue; `results/waves.txt`. `AZBSD_JOBS=1`: one port after another, as before;
  `AZBSD_DRYRUN=1`: the waves of the run said, nothing built (the ports that need a library of
  azbsd are decided after its port is built, when it is to be built);
- `AZBSD_PLAN=1` (the input `plan` of the workflow), the plan of a run, to check its
  decisions cheaply: the library ports (`AZBSD_LIB`, `x11-fonts/fontconfig` among them) and the ports
  they need are built when they are to be (the ports that need a library are decided by the
  interface of its new package), every other port only
  decided, kept from the repository or to be built and why (`PLAN` lines of the
  summary, `results/plan.txt`), not built; the repository gets what was built (the libraries,
  so that the next run keeps them); no checks, never published;
- the static tree of azbsd (`/usr/local/azbsd/static`, the package `azbsd`) is frozen since
  14.12.2026 and no port depends on it; the rules for it stay: only a port whose dependencies
  name a file of it (on `azbsd/azbsd`) would have it in its chroot, and only one that says
  `AZBSD_STATIC_LIBS` could link its archives into its package
  ([Versions and rebuilds](#versions-and-rebuilds));
- a library port builds for `/usr/local`, where the packages of the libraries it needs are
  installed, into a stage of its work (`DESTDIR`), as any port (until 14.12.2026 as root,
  `NEED_ROOT`, into the `/usr/local/azbsd` of its chroot);
- `AZBSD_CONFIGURE_CHECK=1`, the configure check: after the build of each PHP port (the
  cores, `apache24-phpXY`, every module, the PECL ones and those of clang too), also when
  the build fails after its configure, `make configure` once more in a work directory
  of its own, with the same compiler and the errors of C of GCC 14+ and clang 16+ as
  warnings (`-Wno-error=implicit-function-declaration` and the like, as many as the
  compiler knows, in `CFLAGS_<arch>`, which the framework appends to the `CFLAGS` of
  the port: nothing of `Mk/` or of a hash changes), and
  [`tools/configure-check.sh`](tools/configure-check.sh) compares the two: the result
  of each `checking` of `config.log` (with the error of the compiler of the test in
  the strict one), `main/php_config.h` or the `config.h` of a module, the variables of
  the generated `Makefile`. A difference is a test of configure whose result depends
  on those errors (printf without `<stdio.h>` in the test "if using GNU libiconv" of
  `ext/iconv`: `php74-iconv` without `-liconv` and `ICONV_SUPPORTS_ERRNO`), the
  package has the strict result; `results/configure-check.txt` and a section of the
  report; the ports a run keeps from the repository are not configured (`--force`:
  every PHP port);
- the repository (`--repo <dir>`, default `work/repo`): one package per origin, the new
  ones in the place of the old ones, `pkg repo`, signed with the key of
  `AZBSD_PKG_KEY_FILE` and checked ([`tools/pkg-repo-sign.sh`](tools/pkg-repo-sign.sh));
- the results in `results/`: `summary.txt` (a line per port, `result: OK` or
  `result: FAIL (...)` at the end), `queue.txt`, `hashes.txt`, `waves.txt`, `logs/`
  (`logs/chroots.log`: the catalogs and the official packages fetched at the start),
  `azbsd-interface.txt` and `abi-check.txt` (the libraries), `plan.txt` (`AZBSD_PLAN`),
  `configure-check.txt` (`AZBSD_CONFIGURE_CHECK`).

### Versions and rebuilds

As poudriere: each port that a run builds gets `AZBSD_STAMP` (the hour of the start of
the run, `yymmddhh` UTC) as its `PORTREVISION`, so that each build is an upgrade for
pkg (`php74-7.4.33_26110817`), and `AZBSD_HASH`, which goes into the package as the
annotation `azbsd_hash` (`pkg info -A php74`): the SHA-256 of the files of the port (with
those of its `MASTERDIR`, of its `EXTRA_PATCHES` and `AZBSD_HASH_FILES` in this tree: the
files of the directory of another port its build reads, `graphics/imagemagick6` the
`imagemagick.conf` and `policy.xml` of `graphics/imagemagick7`), of the makefiles of
`Mk/` of this tree it reads
(`Mk/bsd.overlay.mk`; `Mk/Uses/php.mk` only for the PHP ports), of the official commit,
the level, parts 1 and 3 and the paths of `tools/make.conf.in` (not part 2, the world
and the kernel only, nor the comments) and the way the builder builds (`builder chroot`: each
port in a chroot of its own; every port was built again once for it, 11.11.2026), and
of the `azbsd_hash` of each port of this tree it needs (not of a build tool it gets
official, `AZBSD_TOOLS_OFFICIAL`: the official commit is in its hash already). A port
whose package in the repository has the same `azbsd_hash` is not built again; a change of
a port builds it and every port that needs it again (a change of the port of a library: the
ports that use it, when its interface changed: below). The files a port lists in `AZBSD_HASH_NOT_FOR_DEPENDENTS` (installed and used
at run time only) count in its own `azbsd_hash` but not in that of the ports that need it
or of its slaves: a change of the php.ini block, the profile script, the rc.d script or
the pkg-message of `lang/php74` builds `php74` again, not the modules and `apache24-php74`
(pkg takes a dependency by its name, not its version). No revisions bumped by hand.

Each library of azbsd is a port of its own (aZ, 26.11.2026), built again when anything of
it changes: its Makefile (with its lines of `deps.conf` as they are), `Makefile.lib` and
`Makefile.common` of `azbsd/azbsd`, `Mk/bsd.overlay.mk`, the tools it names, its
`files/deps/<library>-*` and the files of `files/curl` of that library alone, the files of
its official port (`AZBSD_HASH_OFFICIAL`) and the interface hashes of the libraries it
needs. A port that depends on the port of a library takes into its `azbsd_hash` not the
hash of that port but the interface of the library and of those it needs (aZ, 12.11.2026: as
FreeBSD and Debian, which do not build again the dependents of a shared library for a fix
inside it). The interface of a library comes out of the build of its port:
[`tools/azbsd-build.sh`](tools/azbsd-build.sh) `--lib` writes its manifest into its
package (`/usr/local/share/azbsd/interface/<library>.txt`) from what its build
installed into its stage: its headers, `.pc` files,
`*-config` scripts, cmake and other files with their SHA-256, the SONAMEs of its shared
libraries, its version, the hash of its build function (`s_` of `tools/azbsd-build.sh`,
`lib_` of `files/curl/build-libcurl.sh`: its configure and cmake options) and the libraries
of azbsd it requires (the `NEEDED` of its shared libraries, `Requires` and `-l` of its
`.pc` files, the `#include` lines of its headers), which are to be those of its `needs` line
and what they need (else its build fails); each has the line `prefix /usr/local` (until
14.12.2026 only that of `x11-fonts/fontconfig`, the others `prefix /usr/local/azbsd`). [`tools/azbsd-interface.sh`](tools/azbsd-interface.sh) makes of a
manifest the interface hash (the hashes of the archives left out) and the content hash, and
the closure of what a library requires. A port takes the interface hash of each library of
the closure of those whose ports it depends on to build
(`libxml2.so:textproc/libxml2`: libxml2, and libiconv, which libxml2
needs); one it needs only to run counts by the name of its package. So a fix inside the code of
a library (the same headers, `.pc` files, SONAMEs, version and options) builds again only its
port; a new version, a changed header or `.pc` file, a new SONAME or a changed option builds
again the ports that use that library. The hashes of the ports that need a library are made
once its port is done: at once when its package in the repository has the same
`azbsd_hash`, after its build when it is built (the ports of the libraries are
the first stage); a package of a library without its manifest is built again.

Static use: the static tree (`/usr/local/azbsd/static`) is the package `azbsd`, with
manifests of its own (`static/share/azbsd/interface`), frozen since 14.12.2026: no port of
this tree depends on it (until then `graphics/libimagemagick7` and `graphics/GraphicsMagick`
built their own static libraries against it, for PHP built on a server). A port that would
build against it names the libraries of the static tree whose interfaces its hash takes in
`AZBSD_HASH_LIBS`, and a port that would link them names them in
`AZBSD_STATIC_LIBS` (the content hash of those libraries, archives too, goes into its
`azbsd_hash`); [`tools/check-tree.sh`](tools/check-tree.sh) asks for `AZBSD_STATIC_LIBS`
of a port whose dependencies name a file of the static tree, and only such a port has that
tree in its chroot.

The files of the directory of another port that a build reads:
[`tools/check-tree.sh`](tools/check-tree.sh) evaluates with `make` the paths the
makefiles of this tree a port reads name from its directory upward (`${.CURDIR:H}...`,
`${.CURDIR}/..`: the value of the variable of such a line, so that a branch not taken does
not count, or the expression of a line of a target); one outside its directory, `Mk/`
and `tools/`, and not in its hash (its `MASTERDIR`, `FILESDIR`, `PATCHDIR`, `PKGDIR`,
`DISTINFO_FILE`, `EXTRA_PATCHES`, the makefiles it reads, `AZBSD_HASH_FILES`) is a FAIL: the
port names it in `AZBSD_HASH_FILES`. Two such reads go into no package and stay out of the
hashes: `azbsd/azbsd/files/deps.conf` (`AZBSD_DEPS_CONF` of `azbsd/azbsd/Makefile.common`: its line
`ports` only, the official commit, in the base of every hash) and the `pkg-plist` of
`databases/mariadb1011-client`, which the server takes as `@comment` lines; and the files of
`azbsd/azbsd/files` a library port reads (its lines of `deps.conf`, its patches): they are in its
Makefile (`AZBSD_LIB_CONF`, `AZBSD_LIB_FILES`), which its build checks. A path a script
of `tools/` makes itself is not seen there (the `policy.xml` next to the conf of
`imagemagick-build.sh`): the port names it too.

Nothing slips by unseen:

- after the port of a library is built in a run, before the tests, the ABI check of every
  package of the repository that needs that library
  ([`tools/azbsd-abi-check.sh`](tools/azbsd-abi-check.sh)): each SONAME of it their files
  need (`shlibs_required` of pkg) is in its new package, and each undefined dynamic symbol
  they bind from it is defined there (the symbols the new package lost against that of the
  repository, `nm -D`; the ELF files only of the packages that need a SONAME that lost some,
  `readelf -d`, `nm -D`); a package that fails is built again in the same run, one not built
  goes from the repository (`results/abi-check.txt`, a part per library); so does a package
  of before the split of azbsd (it needs a library of a library port but depends on
  `azbsd/azbsd` alone), whether the library was built again in the run or not;
- a package of the repository whose dependency of this tree has no package in it any more
  (gone as above, or of a port gone) goes too, and in turn those that need it: pkg would
  not install them ("has a missing dependency"); a run with their ports builds them again;
- a package of the repository that needs a shared library of a library port which no
  package of the repository has (its `shlibs_required` against the `shlibs_provided` of the
  packages of the library ports and the manifests of their libraries,
  [`tools/azbsd-shlibs-check.sh`](tools/azbsd-shlibs-check.sh): a library port that
  failed, when the package `azbsd` of before the split is gone) goes from the repository,
  a line `shlibs:` each in the summary of the run: before the builds, so that its port is built
  in the same run, and the run fails when its port is not in it or not in this tree; after
  the builds, with what its port did, and the run fails;
- the tests of all the programs run in every run (`tools/test-programs.sh`), with the
  packages kept against the new libraries;
- a package that links a library of azbsd (its `shlibs_required`) whose port is not among
  its dependencies to run and what they need fails the run: pkg 2 refuses to install it (a
  missing shlib), its Makefile is to depend on the port of that library;
- `results/azbsd-interface.txt` (a section of the report): a line per library (its port,
  built or kept, its interface hash and closure), the interfaces that changed against the
  packages of the repository, the ABI check, and the ports kept by interface while a library
  was built again (a line `libraries:` of the summary).

[`tools/install-php.sh`](tools/install-php.sh) `<version>` installs the PHP packages of
a version from that repository, as a server does (the core, `apache24-php74` and the
modules, with `php74-openssl`), and [`tools/check-php.sh`](tools/check-php.sh)
`<version>` checks them (`results/check-php-<version>.txt`); `install-php.sh --openssl`
puts the variants with OpenSSL in the places of their modules, for
`CHECK_TAG=openssl check-php.sh` (`check-php-<version>-openssl.txt`), and
[`tools/check-variants.sh`](tools/check-variants.sh) `<version>` puts the other packages
of a module with the same files in, one by one, and checks each: redis with compression,
gd of 5.6 with T1lib, `php74-openssl-legacy` (RC4 with ssh2 in the same process)
(`check-variants-<version>.txt`).

### The workflow

[`build.yml`](.github/workflows/build.yml), "Build the packages of the repository azbsd":
https://github.com/azsupport/ports/actions/workflows/build.yml, the button
**Run workflow**.

| Input | What it does |
|---|---|
| `release` | the FreeBSD release of the VM, `15.1` |
| `cputype` | `x86-64-v3` (default), `x86-64-v2` or `both` (a job each); one job of a level and a branch at a time, the levels side by side (each has its own release and cache) |
| `ports` | the ports to build, separated by spaces; empty: all |
| `force` | build them also when their package with the same `azbsd_hash` is in the release already |
| `jobs` | the ports built at once (`AZBSD_JOBS`, default 4; `1`: one after another) |
| `configure_check` | the configure check (`AZBSD_CONFIGURE_CHECK`, off by default): each PHP port built configured once more, permissive, and compared; with `force` every PHP port |
| `plan` | the plan only (`AZBSD_PLAN`, off by default): the ports of azbsd (`azbsd/*`, `x11-fonts/fontconfig`) and the ports they need built when they are to be, every other port decided, kept or to be built and why (`results/plan.txt`, a section of the report), not built; no checks, never published |
| `compare_release` | (to come: the input is not in the workflows yet) compare the packages of azbsd of the release with those of the run (off by default; [`tools/split-compare.sh`](tools/split-compare.sh): `results/split-compare.txt`, a check of the run): the files of the shared and of the static tree the same in the new packages (but `bin/pkg-config` of the shared tree, no package since, and the SBOM `share/sbom/pc/<package>.pc` of each package), the same headers and `.pc` files (SHA-256), `*-config` scripts the same but the directories of their builds, each shared library with the same SONAME, run path (each directory once) and exported symbols and no NEEDED new (one of before only when none of its symbols is needed: the `.la` files of the one tree of before), the programs of the static tree with the same NEEDED and dynamic symbols, every port built again with the same `shlibs_required`, no package of the queue on `azbsd/azbsd` but GraphicsMagick and libimagemagick7 |
| `fork_ref` | the branch of azsupport/php-src the curl of azbsd is compared with (`FORK_REF` of `tools/curl-sync-check.sh`, default `master`): a change of curl and its libraries goes to a branch of the fork first, a run of the branch here that carries it names that branch, and both go into their main branches at the same moment |
| `publish` | publish the repository when everything built and every check passed (off by default: the repository the servers read is published on aZ's word) |
| `publish_only` | with `publish`: publish only when the repository differs from the release by packages of these ports alone (`category/port`, separated by spaces: the runs of [yt-dlp from GitHub](#yt-dlp-from-github)), else nothing; empty: whatever differs |
| `continuation` | set by a run whose time was over for the run it starts (its number in a row; `0` by hand). The job has 350 minutes: no port starts after about 245 of them, the builds still going stop at about 285 (`AZBSD_TIME_SOFT`, `AZBSD_TIME_HARD` of `tools/build.sh`); what was built is kept in the cache, and so is the cache of a port with `AZBSD_PORT_CACHE` whose build stopped (MongoDB: the disk cache of Bazel; a draft release `portcache-<level>-<key>-<run>`, which the next run unpacks into `portcache/`, so that the build goes on from what it did), checks and publishing wait, and the last step starts the next run with the same inputs (not `force`), at most 6 in a row; with `both`, `x86-64-v2` starts only after `x86-64-v3` is done |

It takes the repository of the last run (an actions/cache, saved also when a run
fails, so that a run that fails in PHP keeps the libraries) and the files of
the release `azbsd15.1-amd64<level>`, checks the ports with `make -V` against a sparse
official tree on the runner ([`tools/check-tree.sh`](tools/check-tree.sh), bmake: a
FAIL stops the run there), compares the curl of azbsd with that of the PHP of
azsupport/php-src ([`tools/curl-sync-check.sh`](tools/curl-sync-check.sh): the data
lines of `azbsd/azbsd/files/curl.conf` and `curl-deps.conf` and the patches of `curl/` against
those of `freebsd/` on its master, or on the branch of the fork that the input `fork_ref` names; a difference stops the run there too), runs
`tools/build.sh` in a FreeBSD VM
([vmactions/freebsd-vm](https://github.com/vmactions/freebsd-vm)), checks that every run
dependency of a package of the new repository is a package of it, `pkg` too
(`ports-mgmt/pkg`, a port of this tree since 13.12.2026), and that no package links
the OpenSSL of the base system
([`tools/repo-deps-check.sh`](tools/repo-deps-check.sh); aZ, 26.11.2026: a warning for
now, `results/repo-deps.txt`, a line in `results/checks.txt`), then, for each PHP
version a package of which was built, installs its packages from the new repository and
checks them (`tools/install-php.sh`, `tools/check-php.sh`; a line each in
`results/checks.txt`), reports
([`tools/report.sh`](tools/report.sh): the summary of the run, an annotation per port
that failed; [`tools/runs-report.sh`](tools/runs-report.sh): the report into the
branch `runs` of azsupport/azsupport) and publishes: the packages first, the catalog
last, then away with what the repository has no more. Only a signed catalog is
published. Before that the release as it is is kept in full as a snapshot: one counts only
with every file of the release (its name and sha256), what it lacks goes up first, and nothing
is published until it has them all; after it the repository just published becomes the snapshot
`azbsd15.1-amd64<level>-<YYMMDDHHMM>` (a file the limits of GitHub leave out of it is an
error of the run, and the next publish tops it up), <!--n:snapshots_last-->the newest 31<!--/n--> of each level kept
([`tools/release-snapshot.sh`](tools/release-snapshot.sh); a server and the repository
azbsd, above). The packages each run built are saved as they come into the draft release
`wip-<level>-<branch>-<run>-<attempt>` ([`tools/runs-save.sh`](tools/runs-save.sh)); the
next run of the branch takes what its cache lacks from those drafts, and they go once a
publish has their packages (those of a branch with it, `delete-branches.yml`): a cache
alone is lost when GitHub pushes it out past the 10 GB of the caches of the repository.
A build that ran on another runner and saved its packages as drafts is published as soon
as it ends by a `repository_dispatch` of type `publish` (a token with Contents write of
this repository; `client_payload`: `drafts`, the branches whose drafts the publish takes,
and `cputype`): [`publish-request.yml`](.github/workflows/publish-request.yml) starts
this workflow on main with `publish` on, as a dispatch by hand does.

The secrets (https://github.com/azsupport/ports/settings/secrets/actions, the button
**New repository secret**):

| Secret | What it is for |
|---|---|
| `PKG_SIGNING_KEY` | the RSA private key (PEM) of `keys/azbsd.pub`: it goes into the VM as a file only, is used by `pkg repo` and removed |
| `RUNS_TOKEN` | a fine-grained token with Contents read and write on azsupport/azsupport, for the reports |

### The merged branches

[`delete-branches.yml`](.github/workflows/delete-branches.yml), "Delete merged branches":
deletes the branches given (separated by spaces) whose every commit is in main by its patch
(`git cherry`); `force` skips that check, for a branch whose commits went into main changed by
a rebase, compared by hand first. It runs on GitHub with the token of the workflow, because the
sandbox the branches are made in cannot delete a branch of GitHub (aZ, 12.11.2026: the merged
branches are deleted without him).

### yt-dlp from GitHub

**Browser impersonation.** `--impersonate` (the option `IMPERSONATE` of `www/yt-dlp`, on by
default) works out of the box: yt-dlp takes `py312-curl-cffi`
([`ftp/py-curl-cffi`](ftp/py-curl-cffi), curl_cffi 0.17) on the `libcurl-impersonate.so.4` of our
[`ftp/curl-impersonate`](ftp/curl-impersonate) (curl-impersonate 2.4.2, built from source), which
makes the TLS, HTTP/2 and HTTP/3 handshakes of Chrome, Edge, Firefox and Safari, for the sites
that refuse a client by its handshake. Our curl-impersonate carries our fix of CVE-2026-144579
([`files/bundled-curl-ssrf.patch`](ftp/curl-impersonate/files/bundled-curl-ssrf.patch): the check of
the internal addresses in its patch of curl let 0.0.0.0/8 and the IPv4 inside IPv6 addresses
through), which curl-impersonate and curl_cffi did not have on 04.12.2026. The tests of every
publication check it: the extension of curl_cffi loads our library, a GET as Chrome, yt-dlp lists
curl_cffi among its request handlers and `--list-impersonate-targets` shows no target unavailable.

[`yt-dlp-update.yml`](.github/workflows/yt-dlp-update.yml), "yt-dlp at the latest release
of GitHub": every 6 hours on main, and by hand at
https://github.com/azsupport/ports/actions/workflows/yt-dlp-update.yml, the button **Run
workflow**. yt-dlp follows the releases of github.com/yt-dlp/yt-dlp, not the version of
the official port (aZ, 12.11.2026); [`tools/ytdlp-update.sh`](tools/ytdlp-update.sh):

- the latest release (not a draft, not a pre-release) against `DISTVERSION` of
  `www/yt-dlp`;
- a newer one: its `yt-dlp.tar.gz` with the SHA-256 the API of GitHub and the
  `SHA2-256SUMS` of the release give; the patches of the port applied to it as the ports
  framework applies them, without fuzz (one that applies only with fuzz is made again,
  as `make makepatch` makes it; one that does not apply stops the update: no commit, the
  report shows why); `DISTVERSION` and `distinfo`;
- `yt-dlp-ejs`: yt-dlp takes its scripts only of the version it pins (the major.minor, and
  their SHA3-512), so a pin newer than `www/py-yt-dlp-ejs` (ours: the wheel of PyPI, run by
  node of `node24`; aZ, 26.11.2026) updates it: `DISTVERSION` and `distinfo`, the wheel of
  PyPI whose SHA-256 is the `EJS_WHEEL_HASH` of yt-dlp; a warning when `node24` is older
  than the oldest node yt-dlp runs;
- the ports checked with `make -V` ([`tools/check-tree-ci.sh`](tools/check-tree-ci.sh),
  the check of `build.yml`), one commit of aZ pushed to main with the token of the run;
- the build, when the releases do not have that yt-dlp: `build.yml` of main for
  `www/yt-dlp`, both levels, `publish` with `publish_only`; not while a run of `build.yml`
  of main is queued or running (the next check starts it), not again after one it started
  succeeded, nor after three failed.

`publish_only` ([`tools/publish-gate.sh`](tools/publish-gate.sh)): the repository of a run of
main is the release with the cache of the last run, published or not, so it can carry
packages aZ has not published. With `publish_only` the release takes it only when its
packages differ from those of the release (by name and SHA-256) by packages of those ports
alone; else nothing is published, the report says so, and the new yt-dlp goes out with the
next publish of aZ (the cache of the run keeps it).

| Input | What it does |
|---|---|
| `dry_run` | the update with its checks, the diff of its commit and the build it would start: nothing pushed or started (a run of another branch is always one) |
| `pretend` | a test, with `dry_run`: `www/yt-dlp` taken as at this version, so that the latest release is an update |
| `pretend_ejs` | a test, with `dry_run` and `pretend`: `www/py-yt-dlp-ejs` taken as at this version, so that the pin of the release is an update |

The report: the summary of the run, and the branch `runs` of azsupport/azsupport
(`ports-yt-dlp-update/`) when it did something, waits or failed. No secret of its own: the
push and the build with the token of the run.

### gallery-dl from GitHub

[`gallery-dl-update.yml`](.github/workflows/gallery-dl-update.yml), "gallery-dl at the
latest release of GitHub": every 6 hours on main (03:23, 09:23, 15:23 and 21:23 UTC), and by
hand at https://github.com/azsupport/ports/actions/workflows/gallery-dl-update.yml, the button
**Run workflow**. gallery-dl follows the releases of github.com/mikf/gallery-dl (which mirror
those of its home, codeberg.org/mikf/gallery-dl), not the version of the official port (aZ,
04.12.2026); [`tools/gallerydl-update.sh`](tools/gallerydl-update.sh):

- the latest release (not a draft, not a pre-release) against `DISTVERSION` of
  `www/gallery-dl`; a warning when PyPI has a version newer than that release;
- a newer one: its sdist of PyPI, `gallery_dl-<version>.tar.gz` (the releases of GitHub have
  no files), with the SHA-256 and the size the JSON of PyPI gives for that version, checked
  after the download; in it the version, the build with setuptools, what the post-patch of
  the port edits (the configuration file of the system into `/usr/local/etc`) and the
  dependencies it declares against those of the port: what the port cannot take stops the
  update (no commit, the report shows why); `DISTVERSION` and `distinfo`;
- the ports checked with `make -V` ([`tools/check-tree-ci.sh`](tools/check-tree-ci.sh)), one
  commit of aZ pushed to main with the token of the run;
- the build, when the releases do not have that gallery-dl: `build-jail.yml` of main for
  `www/gallery-dl`, both levels, `publish` with `publish_only` (as for yt-dlp above); not
  while a run of `build-jail.yml` of main is queued or running (the next check starts it),
  not again after one it started succeeded, nor after three failed. It tells the runs it
  started by their time: those of the bot of GitHub Actions created while a run of
  `gallery-dl-update.yml` went (the runs of `yt-dlp-update.yml` are of the same bot).

| Input | What it does |
|---|---|
| `dry_run` | the update with its checks, the diff of its commit and the build it would start: nothing pushed or started (a run of another branch is always one) |
| `pretend` | a test, with `dry_run`: `www/gallery-dl` taken as at this version, so that the latest release is an update |

The report: the summary of the run, and the branch `runs` of azsupport/azsupport
(`ports-gallery-dl-update/`) when it did something, waits, warns or failed. No secret of its
own: the push and the build with the token of the run.

### The libraries and programs with GCC

Which C libraries of `azbsd` are built with GCC 16 instead of the base clang, and why (a
library goes to GCC 16 when it is at least 2% faster through what the sites do: aZ,
09.11.2026), is in the head of `tools/azbsd-build.sh`. The benchmark that measured it is kept
in the private repository with the tests of the build.

The programs measured the same way, from the sources of our ports, by
[`tools/prog-bench.sh`](tools/prog-bench.sh) ([`prog-bench.yml`](.github/workflows/prog-bench.yml);
the medians of five rounds, each build against the other on one machine of GitHub
Actions), with GCC 16 (aZ, 17.11.2026):

- Python 3.12 (`lang/python312`): pyperformance, 25 benchmarks: faster in all of them, by
  1.3% to 22.3%, the median 14.9%; sysconfig names the compilers of the base system, so
  that pip builds an extension with the base clang;
- Redis 8.2 (`databases/redis82`): redis-benchmark, the median 6.3% and 5.9% faster on
  two CPUs; no C++ runtime (its one C++ file needs none);
- xxhash of azbsd (the checksums of rsync): XXH3 and XXH128 about 30% faster.

With the base clang, as they are faster or the same with it: ImageMagick 7, vips, zstd,
lz4, brotli and PostgreSQL 18 (2% at best); GraphicsMagick and ImageMagick 6 are faster
with GCC on some CPUs and not on others, and stay with clang until they are measured on
the CPUs of the servers.

## The rules of the ports

- A port of this tree starts from the official port of the right commit and changes only
  what is needed; the Makefile says why it differs from the official one.
- Makefiles in the style of the ports tree (tabs, the order of the variables as portlint
  wants); scripts for FreeBSD `/bin/sh` with the base tools.
- A dependency on a library of azbsd is on its port at the official origin, as the official
  ports have it (aZ, 14.12.2026): `LIB_DEPENDS+= libxml2.so:textproc/libxml2`; its `.pc`
  files by the pkgconf of the ports (`USES=pkgconfig`). Never a file of `/usr/local/azbsd`
  (`tools/check-tree.sh` fails such a dependency) and no run path to the libraries: they are
  in `/usr/local/lib` with the hints of ldconfig. The static tree `azbsd/azbsd` is frozen.
- Our ports take `PORTREVISION= ${AZBSD_STAMP}`: a change of a port is a new build by
  itself ([Versions and rebuilds](#versions-and-rebuilds)).
- Packages built with `make package` in a VM now; [poudriere](https://github.com/freebsd/poudriere)
  later, on a FreeBSD build server: it builds an overlay of its own, and parts 1, 2 and 3
  of `tools/make.conf.in` (`tools/make-conf.sh conf <level>`) are its make.conf.

## Credits and licenses

- This tree (the ports of the overlay, its tools and workflows, the packages built from it and their
  tests): [aZBSD.com](https://azbsd.com): aZBSD, the system based on FreeBSD these packages make up;
  [aZsupport.com](https://azsupport.com): lease, setup and administration of FreeBSD and Linux
  dedicated web servers since 2004, with monthly managed support (24/7 monitoring, security patching,
  backups) for projects where downtime costs money.
- The FreeBSD ports framework and the official ports this tree starts from: the FreeBSD ports
  maintainers, BSD-2-Clause.
- The vulnerability database: the vuxml of FreeBSD, Copyright 2003-2026 Jacques Vidrine and
  contributors (its licence stays at the top of the file); the changes of aZBSD.com and aZsupport.com:
  BSD-2-Clause.
- Each program and library: its own licence, in its package (`/usr/local/share/licenses/<package>/`);
  FFmpeg with x264: GPL version 2 or later, and nonfree with
  `libfdk_aac` (see `ffmpeg` above).
- The MIBs of `bsnmp-ucd` (`share/snmp/mibs/`), from net-snmp 5.9.5.2: `UCD-SNMP-MIB.txt` and
  `UCD-DISKIO-MIB.txt`, Copyright 1989, 1991, 1992 by Carnegie Mellon University, Derivative Work,
  Copyright 1996, 1998-2000 The Regents of the University of California, under part 1 of the COPYING of
  net-snmp (the CMU License, MIT-CMU), in the package as `share/licenses/bsnmp-ucd/net-snmp-COPYING`;
  `HOST-RESOURCES-MIB.txt`, the module of RFC 2790, Copyright (C) The Internet Society (2000), a Code
  Component of an IETF document under the Revised BSD License of the IETF Trust (section 4.c of its Legal
  Provisions), its notice in the package as `share/licenses/bsnmp-ucd/IETF-MIB-LICENSE.txt`.
- YouTrack Server: JetBrains, its [YouTrack Server License Agreement](https://www.jetbrains.com/legal/docs/youtrack/license/)
  (free for up to 10 users and 3 agents); none of its files is in this tree or its packages: `youtrack fetch`
  takes them from Docker Hub on the server.
- The files of this tree written for it: BSD-2-Clause, see [LICENSE](LICENSE).
