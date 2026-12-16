#!/bin/sh
# tools/ubuntu/manticore-deb.sh - the Debian packages of Manticore Search for Ubuntu 24.04 or
# 22.04 or Debian 13 or 12 (amd64) from the stage of tools/ubuntu/manticore.sh, as
# tools/ubuntu/deb.sh makes azsupport-ffmpeg (the layout, the preinst of the level, the
# version and revision, the doc of the package):
#
#   azsupport-manticore<line>           /usr/local/bin/searchd, indexer, indextool, spelldump,
#                                       wordbreaker, index_converter;
#                                       /usr/local/etc/manticore.conf.sample;
#                                       /usr/local/include/manticore/sphinxudf.h;
#                                       /usr/local/share/manticore/ (stopwords, the dictionaries of
#                                       cppjieba, icu/icudt79l.dat, tzdata, modules/libgalera_manticore.so);
#                                       the manual pages of searchd, indexer and indextool;
#                                       /usr/local/lib/systemd/system/manticore.service and
#                                       manticore@.service (tools/ubuntu/manticore/);
#                                       /usr/local/etc/logrotate.d/manticore (a conffile) and
#                                       manticore-logrotate.service and .timer: every day at
#                                       00:00, 14 kept, USR1 to searchd (tools/ubuntu/manticore/);
#                                       /usr/local/share/licenses/manticore<line>/
#   azsupport-manticore<line>-columnar  /usr/local/share/manticore/modules/lib_manticore_columnar,
#                                       _secondary, _knn (each plain and _avx2, the line 32
#                                       also _avx512) and _knn_embeddings;
#                                       /usr/local/share/licenses/manticore<line>-columnar/
#   azsupport-manticore-lemmatizer      /usr/local/share/manticore/de.pak, en.pak, ru.pak, uk.pak
#                                       and lemmatizer.conf.sample (textproc/manticore-lemmatizer,
#                                       the same for both lines: Architecture all, no Depends);
#                                       its postinst makes /usr/local/etc/manticore.d/lemmatizer.conf
#                                       (the section common, lemmatizer_base) as pkg-post-install
#                                       of the port, its prerm removes it unchanged;
#                                       /usr/local/share/licenses/manticore-lemmatizer/
#
# each with /usr/local/share/doc/<package>/ (VERSIONS of the build, copyright, and the
# licences of the libraries inside its files). Every file of the stage goes into one of them
# (a file of none fails). The names are not those of the packages of Manticore (manticore,
# manticore-server, manticore-server-core...), which they conflict with: the unit
# manticore.service, the ports 9306, 9308 and 9312, the user manticore and
# /var/lib/manticore are the same; and with the other lines of ours (one of the two, as on
# FreeBSD). Depends: what dpkg-shlibdeps finds the files link (glibc, libstdc++, libgcc_s,
# zlib, OpenSSL), tzdata (share/manticore/tzdata) and passwd (useradd); the columnar
# libraries depend on searchd of the same build (their API). Recommends: the packages of the
# libraries that searchd and indexer load when used (libcurl: Buddy; the client of MariaDB:
# the MySQL sources of indexer), by the sonames cmake found. The maintainer scripts and the
# units: tools/ubuntu/manticore/; postinst and postrm of azsupport-manticore<line> get the text of
# tools/ubuntu/manticore/sysctl.conf in the place of the line @MAPCOUNT_CONF@ (the file
# /etc/sysctl.d/70-azsupport-manticore.conf that postinst writes when the sysctl files of the
# system give vm.max_map_count less than 262144 at a boot, not a file of the package, and postrm
# compares on a purge). Version: that of the port (14.7.6, columnar 9.0.0, the last of
# the line 14) and the UTC time of the build, yymmddHHMM, as revision, with ~<system>
# (14.7.6-2612042130~ubuntu24.04).
#
# Usage: sh tools/ubuntu/manticore-deb.sh <stage> <x86-64-v3|x86-64-v2> <out> <results> <system>
#            <line> <version> <version of columnar> <CMakeCache.txt of Manticore>
#   <system>: ubuntu24.04, ubuntu22.04, debian13 or debian12 (ID and VERSION_ID of os-release)
# Environment: AZSUPPORT_COLUMNAR_CMAKE_ARGS, the cmake options of the columnar libraries
# (MC_CMAKE_ARGS of the port -columnar; -DEMBEDDINGS_ONNX=OFF: said in the description)
# Files: <out>/azsupport-manticore<line>-<rel>-amd64<v3|v2>.deb and
# azsupport-manticore<line>-columnar-<rel>-amd64<v3|v2>.deb (rel: ubuntu24, ubuntu22, debian13,
# debian12) and a .sha256 of each; <results>/debs.txt (dpkg-deb --info of each).
# Exit status: 0 built, 1 a package failed, 2 usage.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
here="$(cd "$(dirname "$0")" && pwd)"
u="usage: sh tools/ubuntu/manticore-deb.sh <stage> <level> <out> <results> <system> <line> <version> <columnar version> <CMakeCache.txt>"
[ $# -eq 9 ] || { echo "$u" >&2; exit 2; }
stage="$1" cputype="$2" out="$3" res="$4" sys="$5" line="$6" mver="$7" cver="$8" cache="$9"
case "$cputype" in x86-64-v2|x86-64-v3) ;; *) echo "ubuntu/manticore-deb: the level is x86-64-v3 or x86-64-v2, not $cputype" >&2; exit 2 ;; esac
level="${cputype#x86-64-}"
case "$sys" in
    ubuntu24.04|ubuntu22.04) os_name="Ubuntu ${sys#ubuntu}" ;;
    debian13|debian12) os_name="Debian ${sys#debian}" ;;
    *) echo "ubuntu/manticore-deb: the system is ubuntu24.04, ubuntu22.04, debian13 or debian12, not $sys" >&2; exit 2 ;;
esac
rel="${sys%%.*}"
F=/usr/local
L="$stage$F"
files="$here/manticore"
main="azsupport-manticore$line"
col="$main-columnar"
[ -x "$L/bin/searchd" ] && [ -f "$L/share/manticore/modules/lib_manticore_columnar.so" ] ||
    { echo "ubuntu/manticore-deb: no $L/bin/searchd or modules/lib_manticore_columnar.so (tools/ubuntu/manticore.sh first)" >&2; exit 2; }
for f in manticore.service manticore@.service manticore-logrotate.service manticore-logrotate.timer logrotate.conf postinst prerm postrm postinst-columnar postinst-lemmatizer prerm-lemmatizer sysctl.conf; do
    [ -f "$files/$f" ] || { echo "ubuntu/manticore-deb: no $files/$f" >&2; exit 2; }
    grep -q 'aZsupport\.com, https://azsupport\.com' "$files/$f" || { echo "ubuntu/manticore-deb: no line of aZsupport.com in $files/$f" >&2; exit 2; }
done
[ -f "$cache" ] || { echo "ubuntu/manticore-deb: no $cache" >&2; exit 2; }
work="$(mktemp -d "${TMPDIR:-/tmp}/azsupport-manticore-deb.XXXXXX")" || exit 1
rev="${AZSUPPORT_DEB_REVISION:-$(date -u +%y%m%d%H%M)}"
# the other lines (one installed)
others="$(for l in 14 32; do [ "$l" = "$line" ] || echo "azsupport-manticore$l"; done)"

# the flags of /proc/cpuinfo each level needs (as tools/ubuntu/deb.sh)
v2flags="cx16 lahf_lm popcnt sse4_1 sse4_2 ssse3"
v3flags="$v2flags avx avx2 bmi1 bmi2 f16c fma abm movbe xsave"
if [ "$level" = v3 ]; then need="$v3flags"; else need="$v2flags"; fi

# shdeps <file>...: the Depends of what the files link, by dpkg-shlibdeps (as tools/ubuntu/deb.sh)
shdeps() {
    d="$work/shlibdeps"
    rm -rf "$d" && mkdir -p "$d/debian" &&
        printf 'Source: azsupport\n\nPackage: azsupport\nArchitecture: amd64\n' > "$d/debian/control" &&
        (cd "$d" && LD_LIBRARY_PATH=/lib/x86_64-linux-gnu:/usr/lib/x86_64-linux-gnu dpkg-shlibdeps -O "$@" 2>> "$res/shlibdeps.log") |
        sed -n 's/^shlibs:Depends=//p'
}
# dl_pkg <soname>: the package of the system with the library that cmake found for dlopen
# (dpkg knows it by one of the two paths: /lib is /usr/lib where /usr is merged)
dl_pkg() {
    for d_ in /usr/lib/x86_64-linux-gnu /lib/x86_64-linux-gnu; do
        [ -e "$d_/$1" ] || continue
        p_="$(dpkg -S "$d_/$1" 2> /dev/null | sed -n 's/^\([^:]*\):[^:]*: .*/\1/p' | head -n 1)"
        [ -z "$p_" ] || { echo "$p_"; return; }
    done
}
recs=""
for v in CURL_LIB MYSQL_LIB; do
    so="$(sed -n "s/^$v:FILEPATH=//p" "$cache")"
    [ -n "$so" ] || { echo "ubuntu/manticore-deb: no $v in $cache (dlopen of libcurl and of the MySQL client)" >&2; exit 1; }
    p="$(dl_pkg "$so")"
    [ -n "$p" ] || { echo "ubuntu/manticore-deb: no package of the system has $so ($v)" >&2; exit 1; }
    recs="${recs:+$recs, }$p"
done

# pkg <name> <version> <depends add> <recommends> <conflicts> <scripts> <libraries> <summary>
#     <description file> <files...>: one package from the stage (the files relative to it)
pkg() {
    n="$1" v="$2" dadd="$3" rec="$4" con="$5" scripts="$6" libs="$7" sum="$8" desc="$9"; shift 9
    r="$work/$n"
    rm -rf "$r" && mkdir -p "$r/DEBIAN" "$r$F/share/doc/$n/licenses" || return 1
    (cd "$stage" && tar -cf - "$@") | (cd "$r" && tar -xpf -) || { echo "== $n: the files of the stage"; return 1; }
    for f in "$@"; do echo "$f"; done >> "$work/packaged"
    if [ "$n" = "$main" ]; then
        mkdir -p "$r$F/lib/systemd/system" || return 1
        for u_ in manticore.service manticore@.service manticore-logrotate.service manticore-logrotate.timer; do
            sed "s|@PKG@|$main|g" "$files/$u_" > "$r$F/lib/systemd/system/$u_" && chmod 644 "$r$F/lib/systemd/system/$u_" || return 1
        done
        mkdir -p "$r$F/etc/logrotate.d" "$r$F/etc/manticore.d" && chmod 750 "$r$F/etc/manticore.d" || return 1
        sed "s|@PKG@|$main|g" "$files/logrotate.conf" > "$r$F/etc/logrotate.d/manticore" && chmod 644 "$r$F/etc/logrotate.d/manticore" || return 1
        echo "$F/etc/logrotate.d/manticore" > "$r/DEBIAN/conffiles" || return 1
    fi
    cp "$res/VERSIONS" "$r$F/share/doc/$n/VERSIONS" || return 1
    for l in $libs; do
        [ -d "$L/share/licenses/azsupport-$rel/$l" ] || { echo "== $n: no licence of $l in the stage"; return 1; }
        cp -R "$L/share/licenses/azsupport-$rel/$l" "$r$F/share/doc/$n/licenses/$l" || return 1
        echo "usr/local/share/licenses/azsupport-$rel/$l" >> "$work/packaged"
    done
    {
        echo "Copyright (c) aZsupport.com, https://azsupport.com: the build and the packaging (BSD-2-Clause)."
        echo "$sum, of azsupport/ports (tools/ubuntu/manticore.sh, https://github.com/azsupport/ports)"
        echo
        echo "The licence of the program: in $F/share/licenses (its directory); those of the"
        echo "libraries inside it: in $F/share/doc/$n/licenses/<library>. What it was built from:"
        echo "$F/share/doc/$n/VERSIONS."
    } > "$r$F/share/doc/$n/copyright"
    elfs="$(cd "$r" && find usr -type f | while read -r f; do [ "$(head -c 4 "$f" | od -An -c | tr -d ' ')" = '177ELF' ] && echo "$r/$f"; done)"
    # a package of data (the dictionaries): no ELF file, no Depends of dpkg-shlibdeps, Architecture all
    arch=amd64
    if [ -z "$elfs" ]; then
        arch=all; dep="$dadd"
    else
        # shellcheck disable=SC2086
        dep="$(shdeps $elfs)"
        [ -n "$dep" ] || { echo "== $n: dpkg-shlibdeps gave no Depends ($(tail -n 3 "$res/shlibdeps.log" | tr '\n' ' '))"; return 1; }
        [ -z "$dadd" ] || dep="$dep, $dadd"
    fi
    {
        printf '%s\n' "Package: $n" "Version: $v-$rev~$sys" "Architecture: $arch" \
            "Maintainer: aZ <github@azsupport.com>" "Installed-Size: $(du -sk "$r/usr" | cut -f 1)"
        [ -z "$dep" ] || echo "Depends: $dep"
        [ -z "$rec" ] || echo "Recommends: $rec"
        [ -z "$con" ] || echo "Conflicts: $con"
        printf '%s\n' "Section: database" "Priority: optional" "Homepage: https://github.com/azsupport/ports" \
            "Description: $sum ($([ "$arch" = all ] || printf '%s, ' "$cputype")$os_name)"
        sed -e 's/^$/./' -e 's/^/ /' "$desc"
        printf ' .\n %s\n' "Built by aZsupport.com, https://azsupport.com."
    } > "$r/DEBIAN/control"
    [ "$arch" = all ] || cat > "$r/DEBIAN/preinst" <<EOF
#!/bin/sh
# $n of $cputype: a CPU without $cputype would die on the first instruction of it
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
set -e
case "\$1" in
    install|upgrade)
        have=" \$(grep -m 1 '^flags' /proc/cpuinfo 2>/dev/null) "
        miss=""
        for f in $need; do
            case "\$have" in *" \$f "*) ;; *) miss="\$miss \$f" ;; esac
        done
        if [ -n "\$miss" ]; then
            echo "$n: this CPU lacks\$miss of $cputype: take the package of x86-64-v2" >&2
            exit 1
        fi
        ;;
esac
exit 0
EOF
    for s in $scripts; do
        t_="${s%%=*}"
        sed -e "s|@PKG@|$main|g" -e "s|@LINE@|$line|g" -e "/^@MAPCOUNT_CONF@\$/{r $files/sysctl.conf" -e 'd' -e '}' \
            "$files/${s#*=}" > "$r/DEBIAN/$t_" || return 1
        if grep -q '^@MAPCOUNT_CONF@$' "$files/${s#*=}"; then
            grep -qxF "$(tail -n 1 "$files/sysctl.conf")" "$r/DEBIAN/$t_" && ! grep -q '@MAPCOUNT_CONF@' "$r/DEBIAN/$t_" ||
                { echo "== $n: $t_ without the text of sysctl.conf"; return 1; }
        fi
    done
    for s in "$r"/DEBIAN/p*; do
        [ -f "$s" ] || continue
        chmod 755 "$s" && sh -n "$s" || { echo "== $n: ${s##*/} is not sh"; return 1; }
    done
    (cd "$r" && find usr -type f ! -path usr/local/etc/logrotate.d/manticore -exec md5sum {} + | LC_ALL=C sort -k 2) > "$r/DEBIAN/md5sums" || return 1
    f="$n-$rel-amd64$level.deb"
    dpkg-deb --root-owner-group -Zxz --build "$r" "$out/$f" > /dev/null || { echo "== $n: dpkg-deb --build failed"; return 1; }
    (cd "$out" && sha256sum "$f" > "$f.sha256") || return 1
    {
        echo "== $f: $(du -k "$out/$f" | cut -f 1) KB, sha256 $(cut -d ' ' -f 1 "$out/$f.sha256")"
        dpkg-deb --info "$out/$f" | sed -n '/^ Package:/,$p'
        echo "   files: $(dpkg-deb --contents "$out/$f" | wc -l | tr -d ' ')"
    } >> "$res/debs.txt"
}

mkdir -p "$out" "$res" || exit 1
: > "$res/debs.txt"
: > "$res/shlibdeps.log"
: > "$work/packaged"

cat > "$work/main.desc" <<EOF
searchd, indexer, indextool, spelldump, wordbreaker and index_converter in
$F/bin, with what textproc/manticore$line of azsupport/ports builds: Galera
(replication, CREATE CLUSTER: the module libgalera_manticore.so), RE2, the
Snowball stemmers, ICU and cppjieba (Chinese), expat (xmlpipe2 of indexer), zstd,
the OpenSSL of the system; the MySQL sources of indexer and Buddy load the client
of MariaDB and the libcurl of the system when used. No ODBC and PostgreSQL
sources, no Buddy.

The config $F/etc/manticore.conf is made from manticore.conf.sample on
install: a script printing searchd, indexer and the tables of
$F/etc/manticore.d/*.conf (root:manticore, the directory 750, the files 640;
RT mode: see its comment), on 127.0.0.1 only (9312, 9306 MySQL, 9308 HTTP), binlog
/var/lib/manticore, logs /var/log/manticore, the user manticore. The service:
systemctl enable --now manticore; more searchd, each with a config of its own:
manticore@<name>. The columnar storage, secondary indexes and vector search:
$col. vm.max_map_count, 262144 or more: when the sysctl files of the system
give less at a boot, the install writes /etc/sysctl.d/70-azsupport-manticore.conf
with 262144 (a purge removes it when unchanged), and a value less than that now
is set at once; 262144 or more, as the 1048576 of Ubuntu 24.04, is left as it is.

Its libraries are inside the programs; built for $cputype.
EOF
# the builds of the libraries (the line 32 has _avx512 too), and the embeddings without ONNX
# Runtime (the line 32: -DEMBEDDINGS_ONNX=OFF of the port)
if [ -f "$L/share/manticore/modules/lib_manticore_columnar_avx512.so" ]; then
    builds="each plain (built for $cputype), _avx2 and _avx512, which
searchd takes on a CPU with AVX2 and on one with AVX-512 (F and VPOPCNTDQ)"
else
    builds="each plain (built for $cputype) and _avx2, which
searchd takes on a CPU with AVX2"
fi
onnx=""
case " ${AZSUPPORT_COLUMNAR_CMAKE_ARGS:-} " in
    *" -DEMBEDDINGS_ONNX=OFF "*) onnx=" (safetensors and GGUF; no ONNX
Runtime: a model with ONNX weights only gives an error)" ;;
esac
cat > "$work/col.desc" <<EOF
The modules that searchd of $main loads from
$F/share/manticore/modules: columnar storage (lib_manticore_columnar),
secondary indexes (lib_manticore_secondary), vector search (lib_manticore_knn)
and auto embeddings (lib_manticore_knn_embeddings: models of HuggingFace,
Sentence Transformers, downloaded on first use$onnx, or the APIs of
OpenAI, Voyage and Jina over HTTPS, with rustls), $builds:
textproc/manticore$line-columnar of azsupport/ports.
EOF

rc=0
mfiles="usr/local/bin usr/local/etc/manticore.conf.sample usr/local/etc/manticore.d/indexer.conf.sample usr/local/include/manticore usr/local/share/man/man1
usr/local/share/manticore/stopwords usr/local/share/manticore/jieba usr/local/share/manticore/icu
usr/local/share/manticore/tzdata usr/local/share/manticore/modules/libgalera_manticore.so
usr/local/share/licenses/manticore$line"
# shellcheck disable=SC2086
pkg "$main" "$mver" "tzdata, passwd" "${recs:+$recs, }logrotate" "manticore, manticore-server, manticore-server-core, manticore-tools, manticore-bin, sphinxsearch$(for o in $others; do printf ', %s' "$o"; done)" \
    "postinst=postinst prerm=prerm postrm=postrm" \
    "icu xxhash zstd expat re2 snowball cctz CRoaring uni-algo nlohmann-json cppjieba limonp galera wsrep-API boost" \
    "Manticore Search $mver, with Galera" "$work/main.desc" $mfiles || rc=1
cfiles="$(cd "$stage" && ls -d usr/local/share/manticore/modules/lib_manticore_*.so) usr/local/share/licenses/manticore$line-columnar"
# shellcheck disable=SC2086
[ "$rc" = 0 ] && pkg "$col" "$cver" "$main (= $mver-$rev~$sys)" "" "$(for o in $others; do printf '%s-columnar, ' "$o"; done | sed 's/, $//')" \
    "postinst=postinst-columnar" "FastPFor streamvbyte PGM-index hnswlib oniguruma" \
    "Manticore Columnar $cver, the libraries of Manticore Search $mver" \
    "$work/col.desc" $cfiles || rc=1
cat > "$work/lem.desc" <<EOF
The dictionaries of the lemmatizers of Manticore Search, the same files for
azsupport-manticore14 and azsupport-manticore32: de.pak, en.pak and ru.pak (AOT:
morphology lemmatize_de, lemmatize_en, lemmatize_ru and their _all), uk.pak
(lemmatize_uk of the line 32), in $F/share/manticore, where searchd looks by
default; $F/etc/manticore.d/lemmatizer.conf (the section common with
lemmatizer_base) made on install when Manticore is installed and no section
common is in its config: textproc/manticore-lemmatizer of azsupport/ports.
EOF
lfiles="$(cd "$stage" && ls -d usr/local/share/manticore/*.pak usr/local/share/manticore/lemmatizer.conf.sample usr/local/share/licenses/manticore-lemmatizer 2> /dev/null | tr '\n' ' ')"
if [ "$rc" = 0 ]; then
    if [ -n "$lfiles" ] && [ -n "${AZSUPPORT_LEMMATIZER_VERSION:-}" ]; then
        # shellcheck disable=SC2086
        pkg azsupport-manticore-lemmatizer "$AZSUPPORT_LEMMATIZER_VERSION" "" "" "" "postinst=postinst-lemmatizer prerm=prerm-lemmatizer" "" \
            "The dictionaries of the lemmatizers of Manticore Search" "$work/lem.desc" $lfiles || rc=1
    else
        echo "== no dictionaries in the stage (or no AZSUPPORT_LEMMATIZER_VERSION): no azsupport-manticore-lemmatizer"
        rc=1
    fi
fi
# every file of the stage in a package (share/licenses/azsupport-<rel>: into the doc of each)
if [ "$rc" = 0 ]; then
    left="$(cd "$stage" && find usr \( -type f -o -type l \) | while read -r f; do
        k=""
        while read -r p; do case "$f" in "$p"|"$p"/*) k=1; break ;; esac; done < "$work/packaged"
        [ -n "$k" ] || echo "$f"
    done)"
    if [ -n "$left" ]; then
        echo "== files of the stage in no package:"
        echo "$left" | sed 's/^/   /'
        rc=1
    fi
fi
cat "$res/debs.txt"
rm -rf "$work"
exit "$rc"
