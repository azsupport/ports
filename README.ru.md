# azsupport/ports

[English](README.md) · **Русский**

**Пакеты FreeBSD 15 для боевых серверов: свежие, защищённые, проверенные и собранные под процессор.**
PHP с 5.6 по 8.6 со всеми расширениями, nginx с Lua и модулями, FFmpeg, ImageMagick, OpenSearch, Elasticsearch,
Rocket.Chat, Node.js, Python, Ruby, curl и остальное: <!--n:packages-->851 пакет<!--/n--> в подписанном репозитории pkg **azbsd**,
собранные из этого дерева, — на сервере ничего собирать не нужно.

Не связано с проектом FreeBSD. Предоставляется как есть, без гарантий, — [aZBSD.com](https://azbsd.com) и [aZsupport.com](https://azsupport.com).

## Содержание

- [Зачем](#зачем)
- [Что вы получаете](#что-вы-получаете)
- [Быстрый старт](#быстрый-старт)
- [Что это](#что-это)
- [Пакеты](#пакеты)
- [Порты](#порты)
- [Раскладка PHP на сервере](#раскладка-php-на-сервере)
- [Сервер и репозиторий azbsd](#сервер-и-репозиторий-azbsd)
- [База уязвимостей](#база-уязвимостей)
- [Как собирается](#как-собирается)
- [Правила портов](#правила-портов)
- [Авторы и лицензии](#авторы-и-лицензии)

## Зачем

Официальные пакеты FreeBSD собраны для любой машины: под базовый процессор amd64, из квартальной ветки, с опциями по
умолчанию. Боевому серверу нужно больше:

- **Версии, на которых работают его приложения.** PHP 5.6, 7.4 и 8.1 из портов FreeBSD ушли (в дереве на 03.12.2026 —
  PHP 8.2–8.6), как и Elasticsearch 6, Kibana 6, OpenSearch 2.11 и 2.17, Node.js 18 и Rocket.Chat.
- **Исправления уязвимостей сразу после выхода** — и для версий, которые апстрим больше не поддерживает.
- **Все защиты, какие даёт компилятор.** Фреймворк портов по умолчанию включает только защиту стека
  (`_DEFAULT_WITH_FEATURES= ssp` в [`Mk/bsd.port.mk`](https://github.com/freebsd/freebsd-ports/blob/main/Mk/bsd.port.mk));
  PIE, RELRO, BIND_NOW и `_FORTIFY_SOURCE` — на усмотрение того, кто собирает.
- **Скорость** — от процессора сервера и от компилятора, который лучше подходит коду.
- **Проверка пакетов вместе**, установленных как на сервере, до того как обновление до него дойдёт.

## Что вы получаете

| Что | Подробно |
|---|---|
| **<!--n:packages-->851 пакет<!--/n-->, два уровня процессора** | каждый пакет — для x86-64-v3 (AVX2, BMI2, FMA) и для x86-64-v2; у <!--n:ours_only-->404<!--/n--> нет аналога в официальных портах, <!--n:newer-->31<!--/n--> новее официального порта |
| **PHP 5.6, 7.4, 8.1, 8.2, 8.3, 8.4, 8.5 и 8.6 рядом** | пакет на каждое расширение, у каждой версии свои каталоги и свой php-fpm, все на одном сервере ([раскладка](#раскладка-php-на-сервере)); исходники [azsupport/php-src](https://github.com/azsupport/php-src) с исправлениями безопасности каждой версии, для версий после конца поддержки — бэкпорты Remi Collet |
| **Быстрее PHP** | сборка GCC 16: `Zend/bench.php` и `micro_bench.php` на 33–44% быстрее, чем с clang базовой системы, у PHP 7.4 и на 36–38% у 8.3 без OPcache ([как](#библиотеки-и-программы-с-gcc)) |
| **Исправления сверх версии** | <!--n:cves_patched-->293 CVE закрыто<!--/n--> патчами поверх выпусков, из которых собраны пакеты; <!--n:foreign_seen-->51 778 патчей<!--/n--> <!--n:foreign_systems-->30 других систем<!--/n--> к <!--n:foreign_ports-->304 нашим портам<!--/n--> (Debian, Ubuntu, Fedora и пересборки RHEL, SUSE, Gentoo, Alpine, Arch, Void, OpenBSD, pkgsrc и другие) сверены с нашими |
| **Защищены** | каждый порт — с PIE, RELRO, BIND_NOW, `_FORTIFY_SOURCE=2`, `-fstack-protector-strong` и `-fstack-clash-protection`: из <!--n:elf_files-->2661 ELF-файла<!--/n--> репозитория у <!--n:relro_pct-->98%<!--/n--> есть RELRO и у <!--n:bind_now_pct-->96%<!--/n--> BIND_NOW, <!--n:pie_pct-->95%<!--/n--> программ — PIE |
| **Проверено до публикации** | публикация ставит свои пакеты так, как их поставит сервер, и прогоняет <!--n:test_suites-->41 набор тестов<!--/n-->; один набор серверов — <!--n:servers_checks-->582 проверки<!--/n--> (nginx с модулями и Lua, PHP, базы данных, почта, поиск, Rocket.Chat); один провал — и ничего не публикуется |
| **Под присмотром каждый день** | выпуски апстримов, трекеры уязвимостей и патчи дистрибутивов — по каждому порту |
| **Свои библиотеки** | разделяемые библиотеки сборок — порты этого дерева в origin официальных портов, под именами их пакетов, в `/usr/local` (aZ, 14.12.2026): одна копия каждой библиотеки, собранная так, как собираем мы |
| **Путь назад** | каждая публикация сохраняет снимок всего репозитория (<!--n:snapshots-->31 последний<!--/n-->), и сервер возвращается на него одной строкой своего `azbsd.conf` ([как](#сервер-и-репозиторий-azbsd)) |
| **Легче картинки, верные цвета** | FFmpeg 9.1 и ImageMagick 7.1.2 на mozjpeg: при том же качестве JPEG на 6,5% меньше, чем с libjpeg-turbo (медиана по 24 фото); точный DCT; превью прямо из кадра видео и в его цветах; строгая политика ImageMagick и только нужные форматы |

Цифры — из <!--n:asof-->нашей базы портов на 19.12.2026, тестов публикации 19.12.2026 и проверки ELF-файлов пакетов на 19.12.2026<!--/n-->; они считаются заново с каждой публикацией и каждым разбором портов.

## Быстрый старт

От root на сервере с FreeBSD 15 (amd64):

```sh
fetch https://github.com/azsupport/php-src/releases/download/azbsd-ports/azbsd-ports.sh
sh azbsd-ports.sh --repo
pkg install -r azbsd php84 php84-fpm nginx
```

`azbsd-ports.sh --repo` сам выбирает уровень процессора, ставит ключ репозитория, пишет
`/usr/local/etc/pkg/repos/azbsd.conf`, добавляет `PKG_RWHICH_DATABASE = NO;` в `/usr/local/etc/pkg.conf`, если такой строки
в нём нет, и выполняет `pkg update -r azbsd`; то же [вручную](#сервер-и-репозиторий-azbsd).

## Что это

- **Оверлей**: только наши порты, поверх официального дерева
  [freebsd-ports](https://github.com/freebsd/freebsd-ports) на закреплённом коммите
  [`f8c5246e24`](https://github.com/freebsd/freebsd-ports/tree/f8c5246e242d8f7e119ad25c88342d6ce9957d93)
  (main от 02.12.2026; `ports_commit` в [`tools/build.sh`](tools/build.sh), перед сборкой
  переводится на последний main: последние версии портов, aZ). Фреймворк
  портов берёт его как `OVERLAYS`: `bsd.port.mk` включает
  [`Mk/bsd.overlay.mk`](Mk/bsd.overlay.mk), берёт `Mk/Uses/<имя>.mk` оверлея раньше
  официального, а порт оверлея встаёт на место официального порта с тем же origin.
- **Минимальные хаки официальных портов**: каждый порт начинается с официального порта
  нужного коммита и меняет только то, что нужно; его Makefile говорит, чем он отличается
  и почему.
- **База каждой версии PHP**: порты её собственного коммита (как
  [`freebsd/targets.conf`](https://github.com/azsupport/php-src/blob/master/freebsd/targets.conf)
  в azsupport/php-src); порт, которого на этом коммите нет, берётся из портов ближайшей
  более новой версии, где он есть, или пишется нами:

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

- **Исходники PHP**: релизные тарболы форка
  [azsupport/php-src](https://github.com/azsupport/php-src) (для 7.4:
  [`php-7.4.33-fbsd-20261104-397aa202.tar.xz`](https://github.com/azsupport/php-src/releases/download/freebsd-7.4-20261104-397aa202/php-7.4.33-fbsd-20261104-397aa202.tar.xz)),
  в которых уже есть патчи порта FreeBSD и PCRE2, которую форк вкладывает в себя: наши
  порты PHP и его модулей своих патчей не накладывают. Расширений PECL в них нет (aZ,
  07.12.2026): каждое — порт архива своего релиза на GitHub, `<категория>/phpXY-<имя>`
  с версией в `Makefile.pecl`, своим `distinfo` и патчами в `files/`, и новый релиз
  одного пересобирает только его пакеты; сборки PHP форка со встроенными расширениями
  PECL берут их из этих портов
  ([`tools/pecl.sh`](https://github.com/azsupport/php-src/blob/master/tools/pecl.sh)). Что форк
  добавляет к PHP: исправления безопасности для каждой версии в тот же день (релизы
  php-src для 8.2–8.6; для 5.6, 7.4 и 8.1 — их последний выпуск и исправления после
  него патчами, у каждого — откуда его код, среди них бэкпорты Remi Collet, для 5.6 —
  и свои),
  патчи, с которыми старые версии собираются и работают с компиляторами и библиотеками
  FreeBSD 15 (GCC 14+, clang 16+, OpenSSL 3, libxml2 2.12+, bison 3), встроенный
  OPcache и запрет загрузки расширений как опции
  ([его README](https://github.com/azsupport/php-src/blob/master/README.ru.md)).
- **Быстрее PHP**: ядра, модули Apache и модули на C собираются GCC 16 — с ним Zend VM
  держит свои регистры в глобальных регистровых переменных (у clang базовой системы их
  нет) — и с `-fno-semantic-interposition`: `Zend/bench.php` и `micro_bench.php` идут на
  33–44% быстрее, чем с clang 19, у PHP 7.4 и на 36–38% у 8.3 без OPcache (5–15% с его
  JIT), и mod_php получает столько же
  ([замер](https://github.com/azsupport/php-src/blob/master/README.ru.md#что-это), строка «Скорость»);
  sqlite3, expat, lcms2 и xxhash из azbsd, Python 3.12 и Redis 8.2 — тоже на GCC
  ([Библиотеки и программы с GCC](#библиотеки-и-программы-с-gcc)).
- PHP 5.6, 7.4, 8.1, 8.2, 8.3, 8.4, 8.5 и 8.6, под x86-64-v3 и x86-64-v2 (процессор без AVX2 —
  релиз `azbsd15.1-amd64v2`).

## Пакеты

Имена и origin как у портов, файлы по путям портов:

| Пакет и origin | Что |
|---|---|
| `<пакет библиотеки>`<br>её официальный origin | разделяемые библиотеки сборок, по порту на каждую (aZ, 26.11.2026), в origin официальных портов и под именами их пакетов, с их эпохами, в `/usr/local` вместо официальных пакетов (aZ, 14.12.2026; до того — пакеты `azbsd-<библиотека>` из `azbsd/<библиотека>` в `/usr/local/azbsd`), 43: `apr` (`devel/apr1`), `libargon2` (`security/libargon2`), `c-ares` (`dns/c-ares`), `dav1d` (`multimedia/dav1d`), `expat` (`textproc/expat2`), `libfmt` (`devel/libfmt`), `freetype2` (`print/freetype2`), `libgd` (`graphics/gd`), `gettext-runtime` (`devel/gettext-runtime`), `gmp` (`math/gmp`), `icu` (`devel/icu`), `lcms2` (`graphics/lcms2`), `libde265` (`multimedia/libde265`), `libevent` (`devel/libevent`), `libffi` (`devel/libffi`), `libheif` (`graphics/libheif`), `libiconv` (`converters/libiconv`), `libidn2` (`dns/libidn2`), `libltdl` (`devel/libltdl`), `libmaxminddb` (`net/libmaxminddb`), `libmcrypt` (`security/libmcrypt`), `libmemcached` (`databases/libmemcached`), `libpsl` (`dns/libpsl`), `libsodium` (`security/libsodium`), `libssh2` (`security/libssh2`), `liburcu` (`sysutils/liburcu`), `libuv` (`devel/libuv`), `libxml2` (`textproc/libxml2`), `libxslt` (`textproc/libxslt`), `libyaml` (`textproc/libyaml`), `libzip` (`archivers/libzip`), `mozjpeg` (`graphics/mozjpeg`), `libnghttp2` (`www/libnghttp2`), `oniguruma` (`devel/oniguruma`), `png` (`graphics/png`), `readline` (`devel/readline`), `libslang2` (`devel/libslang2`), `sqlite3` (`databases/sqlite3`), `svt-av1` (`multimedia/svt-av1`), `tidy-html5` (`www/tidy-html5`), `webp` (`graphics/webp`), `libx264` (`multimedia/libx264`), `xxhash` (`devel/xxhash`): её `lib` (разделяемые, по подсказкам ldconfig, без run path), `libdata/pkgconfig`, `include`, `bin/*-config`, её манифест `share/azbsd/interface/<библиотека>.txt`, её лицензии в `share/licenses/<пакет>/`, `share/azbsd/versions/<библиотека>.txt`; то из библиотеки, что берут наши пакеты, а не весь официальный пакет (без libasprintf из gettext, libgmpxx из gmp, libturbojpeg из mozjpeg), с SONAME наших сборок (`libgd.so.3` апстрима, ICU 79, где у официальных пакетов `libgd.so.6` и ICU 76); пакет зависит от тех, с которыми линкуется, каждая из них — от нужных ей и от `azbsd-services`. zlib и bzip2 — из базовой системы; OpenSSL — из `openssl` (libssh2, libzip, libevent); brotli, zstd и lz4 — порты `brotli`, `zstd` и `liblz4` (libzip берёт `zstd`) |
| `azbsd-services`<br>`azbsd/services` | триггер служб, `share/pkg/triggers/azbsd-services.ucl` (в конце `pkg upgrade` — команды, которые перезапускают затронутые им службы), от него зависит пакет каждой библиотеки |
| `azbsd`<br>`azbsd/azbsd` | статические библиотеки сборок, `/usr/local/azbsd/static`, для особых сборок `azbsd-ports.sh` из azsupport/php-src: заморожен (aZ, 14.12.2026), не собирается и не публикуется, `azbsd/azbsd/Makefile.frozen`; его конфиги (`files/deps.conf`, `files/deps/`, `files/curl*`) — те, по которым собираются порты библиотек и `ftp/curl` (сервер, где пакет стоит, может удалить его: `pkg delete azbsd`) |
| `fontconfig`<br>`x11-fonts/fontconfig` | fontconfig 2.18.4 вместо официального пакета, с его именем и файлами в `/usr/local` (aZ, 26.11.2026), на `expat` и `freetype2` этого дерева: для ImageMagick, cairo, pango и librsvg2 (`openjdk21` берёт только его заголовки для сборки) |
| `curl`<br>`ftp/curl` | `bin/curl` и `libcurl.so.4`, вместо пакета порта, с SCP и SFTP (libssh2 из azbsd, без старых алгоритмов SSH: MAC на MD5, 3DES, RC4, Blowfish, CAST; так же у `ssh2` PHP и SFTP в `mc`); его `libcurl.so.4` — libcurl всех пакетов (модуль curl PHP, git) |
| `curl-impersonate`<br>`ftp/curl-impersonate` | curl-impersonate 2.4.2, сборка из исходников: `curl-impersonate` и обёртки `curl_<браузер>` (рукопожатия TLS, HTTP/2 и HTTP/3 Chrome, Edge, Firefox, Safari и Tor Browser), `libcurl-impersonate.so` (для `py-curl-cffi`; не libcurl остальных пакетов); BoringSSL, nghttp2 1.63.0, nghttp3 и ngtcp2 внутри неё (с патчами апстрима под браузеры), c-ares, libidn2 (IDN) и libpsl (PSL) из azbsd, brotli и zstd из `brotli` и `zstd`, zlib базы |
| `py312-curl-cffi`<br>`ftp/py-curl-cffi` | curl_cffi 0.17.0 для нашего `python312`, на `libcurl-impersonate.so` из `curl-impersonate`: имперсонация `yt-dlp` (`--impersonate`); официальный порт как есть, с `py312-cffi` и `py312-certifi` этого дерева (ниже) |
| `ffmpeg`<br>`multimedia/ffmpeg` | `ffmpeg` и `ffprobe` только с теми форматами, что нужны видеосайтам; JPEG — ещё и кодером `libjpeg` на `mozjpeg` (`files/ffmpeg/libjpeg-encoder.patch`): форматы скриншота прямо из кадра ролика, одно сжатие вместо скриншота и его пересжатия ImageMagick, те же байты, что пишет ImageMagick из той же картинки, точный DCT, цвета ролика |
| `imagemagick6`<br>`graphics/imagemagick6` | программы ImageMagick 6 под обычными именами (`convert`, `identify`, ...); конфликтует с `imagemagick7` и `imagemagick67` (до 17.12.2026 — `ImageMagick6` и `graphics/ImageMagick6`: [сервер с ImageMagick, GraphicsMagick или p5-SNMP_Session](#сервер-с-imagemagick-graphicsmagick-или-p5-snmp_session)) |
| `imagemagick7`<br>`graphics/imagemagick7` | программы ImageMagick 7 (`magick` и обычные имена ссылками на него); конфликтует с `imagemagick6` и `imagemagick67` (до 17.12.2026 — `ImageMagick7` и `graphics/ImageMagick7`: [сервер с ImageMagick, GraphicsMagick или p5-SNMP_Session](#сервер-с-imagemagick-graphicsmagick-или-p5-snmp_session)) |
| `imagemagick67`<br>`graphics/imagemagick67` | программы обоих: ImageMagick 7 как в `imagemagick7` и ImageMagick 6 с 6 на конце (`convert6`, `identify6`, ...); конфликтует с `imagemagick6` и `imagemagick7` (до 17.12.2026 — `ImageMagick67` и `graphics/ImageMagick67`: [сервер с ImageMagick, GraphicsMagick или p5-SNMP_Session](#сервер-с-imagemagick-graphicsmagick-или-p5-snmp_session)) |
| `libimagemagick6`<br>`graphics/libimagemagick6` | библиотеки ImageMagick 6 (`libMagickCore-6`, `libMagickWand-6` в `/usr/local/lib`), их заголовки, `.pc`, `MagickWand-config` (`/usr/local/libexec/ImageMagick-6/bin`) и `etc/ImageMagick-6` с нашей политикой; зависимость `imagemagick6`, `imagemagick67` и модуля imagick6 |
| `libimagemagick7`<br>`graphics/libimagemagick7` | библиотеки ImageMagick 7 (`libMagickCore-7.so`, `libMagickWand-7.so` в `/usr/local/lib`), их заголовки, `.pc` и `MagickWand-config`, и `etc/ImageMagick-7` с нашей политикой; зависимость `imagemagick7`, `imagemagick67` и модуля imagick7 |
| `graphicsmagick`<br>`graphics/graphicsmagick` | GraphicsMagick (`gm`) с форматами нашего ImageMagick; его библиотеки в `/usr/local/lib`, с ними линкуются `gm` и модуль gmagick (до 17.12.2026 — `GraphicsMagick` и `graphics/GraphicsMagick`: [сервер с ImageMagick, GraphicsMagick или p5-SNMP_Session](#сервер-с-imagemagick-graphicsmagick-или-p5-snmp_session)) |
| `mc`<br>`misc/mc` | Midnight Commander: редактор, subshell, кодировки, SFTP; экран — S-Lang из azbsd (умолчание mc; без 200 мс ESCDELAY ncurses на каждый Esc), GLib из `glib`, libssh2 из azbsd, PCRE2 из `pcre2`; zip, 7z, rar и образы ISO — через `tar` базовой системы (имена zip из Windows — в CP866); исправления mc после 4.8.33 ([`misc/mc/files/*.patch`](misc/mc/files), у каждого — источник): переполнение `%cd` длинным именем в архиве, Reget, портивший следующие файлы копирования, мышь при `TERM=xterm` (Gentoo) и падение при протаскивании, выход из subshell на FreeBSD (NetBSD), своё приглашение tcsh, приглашение с байтами не UTF-8, дескриптор канала subshell (Debian), строки «ls -l» с именами в один байт (Alpine), ftp: переподключение после простоя, пароль из `~/.netrc`; копии, клонирующие блоки на ZFS (`copy_file_range`, upstream #5082); наши: ни одной своей строки mc (его cd, инициализация, меню пользователя) в истории subshell на tcsh |
| `pcre2`, `pcre`<br>`devel/pcre2`, `devel/pcre` | PCRE2 10.49 и PCRE 8.45, официальные порты: PCRE всех пакетов (PHP, Apache, git, wget, mc, MariaDB; потом nginx) |
| `modsecurity3`, `yajl`<br>`security/modsecurity3`, `devel/yajl` | libmodsecurity 3.0.18 для `nginx-modsecurity3` (aZ, 03.12.2026; коннектор ModSecurity-nginx 1.0.5: где `modsecurity` включён, nginx не отвечает на запросы Range, а правила не видят сжатое тело ответа — как пишут сообщения пакетов) на `libxml2` и `libmaxminddb` этого дерева (по одной копии каждой в процессе nginx), libcurl из `ftp/curl` и PCRE2 из `devel/pcre2`, без LMDB, ssdeep, Lua и GeoIP 1; YAJL 2.1.0 (его JSON-тела) с исправлением CVE-2023-33460, которого нет в официальном порту |
| `modsecurity-crs`<br>`security/modsecurity-crs` | OWASP CRS 4.31.0 — набор правил Core Rule Set для `modsecurity3` и `nginx-modsecurity3` (aZ, 03.12.2026; порта во FreeBSD нет): правила, `crs-setup.conf` и файлы исключений в `/usr/local/etc/modsecurity/crs` (настройки и исключения сохраняются при обновлениях), подключаются из `modsecurity.conf`, как пишет сообщение пакета; его выпуски отслеживает `freebsd/upstream.conf` форка `azsupport/php-src` |
| `git`<br>`devel/git` | git без Perl, Python, Tcl/Tk, gettext, man-страниц и git daemon; HTTPS через наш `curl`, `git grep -P` с `pcre2` |
| `apache24`, `apache24-mod_maxminddb`<br>`www/apache24`, `www/mod_maxminddb` | Apache 2.4 только с prefork и модулями серверов (и cgi, env, headers), без SSL; APR и libmaxminddb из azbsd |
| `apache24-mod_fastcgi`<br>`www/mod_fastcgi` | модуль FastCGI нашего Apache 2.4 (aZ, 19.11.2026): официальный порт как есть ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)) |
| `apache24-suexec`<br>`www/apache24-suexec` | suexec нашего Apache 2.4 отдельным пакетом, для одного сервера, где CGI и FastCGI сайтов работают от их пользователей (aZ, 19.11.2026): `libexec/apache24/mod_suexec.so` и `sbin/suexec` (setuid root, запускать может только `www`) того же Apache, собранного с SUEXEC, к httpd пакета `apache24`; каталог `/var/www`, остальное — умолчания портов |
| `memcached`, `memcached-openssl`<br>`databases/memcached`, `databases/memcached-openssl` | memcached без TLS, SASL и DTrace, libevent из azbsd; вариант с TLS; ставится один из двух |
| `gearmand`, `gearmand-openssl`, `libgearman`<br>`devel/gearmand`, `devel/gearmand-openssl`, `devel/libgearman` | Gearman 2.2.0 с исправлениями master после него: сервер очереди задач gearmand (постоянная очередь — в SQLite из azbsd; libevent из azbsd), его вариант с TLS, ставится один из двух; libgearman (клиентская библиотека, с TLS) и утилиты gearman и gearadmin — их берут оба сервера и модули `phpXY-gearman` |
| `manticore14`, `manticore14-columnar`, `manticore32`, `manticore32-columnar`, `manticore-lemmatizer`<br>`textproc/manticore14`, `textproc/manticore14-columnar`, `textproc/manticore32`, `textproc/manticore32-columnar`, `textproc/manticore-lemmatizer` | Manticore Search 14.7.6 (последний выпуск линии 14) и 32.2.25 (текущая линия), ставится один из двух: searchd с Galera (репликация), indexer и утилиты, скрипт rc.d с профилями; ICU из azbsd; их библиотеки columnar, secondary и векторного поиска (KNN, embeddings); словари лемматизаторов обеих линий (de, en, ru, uk) — отдельным пакетом |
| `mariadb1011-server`, `mariadb1011-client`<br>`databases/mariadb1011-server`, `databases/mariadb1011-client` | MariaDB 10.11.20 (новее официальной 10.11.19): из движков опций только InnoDB, без GSSAPI; сокет `/tmp/mysql.sock` вкомпилирован и прописан в `my.cnf` |
| `postgresql18-server`, `postgresql18-client`, `postgresql18-contrib` и их `-openssl`<br>`databases/postgresql18-server`, `-server-openssl`, `-client`, `-client-openssl`, `-contrib`, `-contrib-openssl` | PostgreSQL 18.7 двумя цепочками, ставится одна каждого компонента: без OpenSSL и `-openssl` с OpenSSL базовой системы (pgcrypto и sslinfo — только в `contrib-openssl`); JIT на LLVM (`devel/llvm19`), ICU, LZ4, ZSTD, XML, `-O3 -funroll-loops`; без PAM, LDAP, GSSAPI, pl*, NLS, DTrace; часовые пояса базовой системы; ICU, libxml2 и libxslt из azbsd, lz4 из `liblz4`, zstd из `zstd`, readline из azbsd для psql (`readline`, не libedit базовой системы) |
| `llvm23`<br>`devel/llvm23` | LLVM 23.1.6 — компилятор портов, которые не собирает GCC (clang и lld вместо clang 19 базовой системы), и LLVM для JIT PostgreSQL: только бэкенд X86, clang и lld (без lldb, MLIR, OpenMP, Polly, Flang, compiler-rt, доп. утилит), libLLVM целиком со всей оптимизацией, Release; без zstd |
| `gcc16`, `gcc16-libs`<br>`lang/gcc16`, `lang/gcc16-libs` | GCC 16.2.0 (в официальном порту 16.1.0), только C и C++, двумя пакетами: `gcc16-libs` — одни библиотеки времени выполнения (`libgcc_s`, `libstdc++`, `libatomic`, `libgomp` в `lib/gcc16`, для `arcconf`), `gcc16` — компилятор (нужны `gcc16-libs` и `binutils`, ниже): profiledbootstrap с LTO (bootstrap-lto-lean), Graphite, встроенные gmp, mpfr, mpc и isl; без Fortran, Objective-C, libgccjit, multilib, санитайзеров, libitm, libquadmath, плагинов, NLS; CFLAGS сборки во всех стадиях и библиотеках; порты, собираемые GCC (PHP, Redis, Python, GCC-библиотеки azbsd), собираются им (до 26.11.2026 — официальным `gcc16`) |
| `vsftpd-ext`, `vsftpd-ext-openssl`<br>`ftp/vsftpd-ext`, `ftp/vsftpd-ext-openssl` | vsftpd-ext со своим скриптом rc.d, исправлением CVE-2021-3618 (ALPACA) из vsftpd 3.0.5, нашими — CVE-2026-119567, CVE-2026-119568 и `deny_file`, и из Debian: `deny_file` по реальному пути (CVE-2015-1419), модули PAM, запускающие процессы, и из openSUSE: stderr сеанса не на соединении FTP; вариант с SSL; ставится один из двух |
| `3proxy`, `3proxy-openssl`<br>`net/3proxy`, `net/3proxy-openssl` | 3proxy 0.9.9.3 LTS-линии, новее официальной 0.9.5 ради исправлений безопасности, с именами и путями официального порта; PAM, PCRE2 из `pcre2`, без TLS; вариант с TLS; ставится один из двух |
| `postfix`, `postfix-mysql`<br>`mail/postfix`, `mail/postfix-mysql` | Postfix 3.11.7 с опциями aZ: EAI (SMTPUTF8, ICU из azbsd), PCRE2 из `pcre2`, TLS (OpenSSL из `openssl`) и TLSRPT (`libtlsrpt`); без LMDB, CDB, blocklistd, LDAP, Cyrus SASL; вариант с таблицами MySQL (клиент из `mariadb1011-client`); ставится один из двух; пакет ставит `/usr/local/etc/mail/mailer.conf` (Postfix вместо `sendmail`, `mailq` и `newaliases` у mailwrapper), если его нет, а существующий не трогает (aZ, 19.11.2026) |
| `dovecot`, `dovecot-mysql`<br>`mail/dovecot`, `mail/dovecot-mysql` | Dovecot 2.3.21.1, ветка 2.3, пока её поддерживает апстрим, с опциями aZ: без GSSAPI, LDAP, libwrap, FTS, Lua, LZ4; zstd из `zstd`; вариант с драйвером SQL для MySQL; ставится один из двух; исправления безопасности после 2.3.21.1 из Ubuntu noble и RHEL 10 |
| `redis82`, `redis82-openssl`<br>`databases/redis82`, `databases/redis82-openssl` | Redis 8.2.11 (ветка 8.x с долгой поддержкой апстрима), без модулей: JEMALLOC включён (свой jemalloc: активная дефрагментация), без TLS; вариант с TLS (OpenSSL из `openssl`); ставится один из двух; конфиги aZ: `redis.conf.sample` (основной кеш), `redis-session.conf.sample` (сессии PHP), на 127.0.0.1, без снимков |
| `mongodb80`<br>`databases/mongodb80` | MongoDB 8.0.40 Community (база Rocket.Chat 8.9 и 9.1; в официальном порту 8.0.38, без исправлений 25 CVE MongoDB Server): ThinLTO, `-O3` и `-march` уровня, AVX2 SpiderMonkey по уровню (без NOAVX), без отладочных символов; аллокатор системы, без libunwind; OpenSSL из `openssl`, curl из `ftp/curl`; сборка, которую остановило время прогона, продолжается в следующем прогоне (дисковый кэш Bazel) |
| `nginx`, `nginx-stream`, `nginx-image-filter`, `nginx-lua`, `nginx-stream-lua`, `nginx-vts`, `nginx-cache-purge`, `nginx-testcookie`, `nginx-dav`, `nginx-dav-ext`, `nginx-vod`, `nginx-passenger`, `nginx-modsecurity3`<br>`www/nginx`, `www/nginx-stream`, `www/nginx-image-filter`, `www/nginx-lua`, `www/nginx-stream-lua`, `www/nginx-vts`, `www/nginx-cache-purge`, `www/nginx-testcookie`, `www/nginx-dav`, `www/nginx-dav-ext`, `www/nginx-vod`, `www/nginx-passenger`, `www/nginx-modsecurity3` | nginx 1.31.11, ветка mainline (до 07.12.2026 — `nginx-devel*` и `www/nginx-devel*`: [сервер с nginx-devel](#сервер-с-nginx-devel)), вкомпилены brotli, headers-more и geoip2 (`--with-compat`); stream, image_filter, Lua (LuaJIT), VTS, cache_purge, testcookie, WebDAV (DAV, dav-ext), VOD (nginx-vod-module 1.11.3, HLS и DASH на лету, без FFmpeg) и Phusion Passenger 6.3.0 (его агент — из `ruby34-passenger-nginx`) — отдельными пакетами (`load_module`) |
| `lua51-vips`, `lua51-base64`<br>`graphics/lua51-vips`, `converters/lua51-base64` | lua-vips 1.1-12 и lbase64 1.5.3 для LuaJIT nginx (`share/lua/5.1`) |
| `aria2`, `aria2-ssh2`<br>`www/aria2`, `www/aria2-ssh2` | aria2 1.37.0: Metalink и XML-RPC (libxml2 из azbsd), асинхронный DNS (c-ares из azbsd), BitTorrent, HTTPS (OpenSSL из `openssl`), опрос событий kqueue; без libuv, без SQLite (cookies браузеров), без NLS и статической сборки; SFTP (libssh2 из azbsd) — только в `aria2-ssh2`, ставится один из двух |
| `php56-composer` … `php86-composer`<br>`devel/php56-composer` … `devel/php86-composer` | Composer 2.11.4 (для PHP 5.6 — 2.2.34, его LTS-линия) как `bin/composerXY`, который запускает его через `bin/phpXY`: по одному на каждый PHP, рядом друг с другом |
| `bind920`, `bind-tools`<br>`dns/bind920`, `dns/bind-tools` | BIND 9.20: DNS-сервер `named` с TCP Fast Open, без GSSAPI, DNSTAP, LMDB и каналов статистики; dig, host, nslookup, delv, nsupdate и утилиты DNSSEC, с IDN |
| `unbound`<br>`dns/unbound` | Unbound 1.26.3 — валидирующий рекурсивный кеширующий DNS-резолвер, вместо local_unbound базы (aZ, 20.11.2026): резолвер самого сервера, с ECDSA, libevent, потоками и TCP Fast Open; скрипт rc.d unbound |
| `vips`<br>`graphics/vips` | libvips 8.19 для скриптов Lua в nginx, перекодирующих картинки на лету: JPEG (mozjpeg), PNG, WebP, HEIC (чтение), AVIF (чтение и запись), GIF, с ICC-профилями, EXIF и SIMD (Highway); `vips`, `vipsthumbnail`, `vipsheader`, `vipsedit` |
| `glib`, `libexif`, `cgif`, `libimagequant`, `highway`<br>`devel/glib20`, `graphics/libexif`, `graphics/cgif`, `graphics/libimagequant`, `devel/highway` | библиотеки `vips` (GLib — и `mc`, libimagequant — и libgd из azbsd: LIQ, палитра `imagegif()` и `imagetruecolortopalette()` PHP 5.6–8.4; GPLv3 или новее): GLib 2.90 разделяемая, без introspection, NLS, документации и man-страниц, на libffi, libintl и libiconv из azbsd и PCRE2 из `pcre2`; остальные — официальные порты как есть (libexif без NLS). Пакеты на GLib (`vips`, `cairo`, `harfbuzz`, `pango`, `librsvg2-rust`, `fusefs-sshfs`) — без официального `gettext-runtime`, который добавляет `USE_GNOME=glib20` (aZ, 26.11.2026: никто из них, кроме `vips`, не линкует libintl, а `vips` — тот, что из azbsd) |
| `rocketchat89`<br>`net-im/rocketchat89` | Rocket.Chat 8.9.2 — бандл Meteor на нашем node24 (`/usr/local/www/rocketchat89`, скрипт rc `rocketchat89`, пользователь `rocketchat`; до 07.12.2026 — `rocketchat8`), его модули npm сверены с базой уязвимостей npm и исправлены, как согласовал aZ, все нативные модули собраны здесь (sharp на своей libvips 8.18.8, статически в нём) |
| `rocketchat91`<br>`net-im/rocketchat91` | Rocket.Chat 9.1.0, как `rocketchat89` (aZ, 03.12.2026): бандл Meteor на нашем node24 (`/usr/local/www/rocketchat91`, скрипт rc `rocketchat91`, пользователь `rocketchat`), его модули npm сверены с базой уязвимостей npm и исправлены в пределах диапазонов модулей, которым они нужны, все нативные модули собраны здесь (argon2, bcrypt, isolated-vm, deasync, sodium-native, gc-stats, pinyin, esbuild 0.28.2, sharp на статической libvips 8.18.8); MongoDB 8.0 как набор реплик |
| `youtrack`<br>`www/youtrack` | YouTrack Server от JetBrains, который они выпускают только образом Docker: файлов JetBrains в пакете нет, только команда `youtrack` (`fetch`, `upgrade`, `versions`: версия с Docker Hub на самом сервере, со сверкой sha256, как есть в `/usr/local/youtrack/<версия>`) и скрипт rc `youtrack` (пользователь `youtrack`, Java из `youtrack_java`: наш `openjdk21`), данные в `/var/db/youtrack`; распознавания текста на FreeBSD нет |
| `tiff`, `harfbuzz`, `fribidi`, `pixman`, `cairo`, `pango`, `librsvg2-rust`, `libultrahdr`<br>`graphics/tiff`, `print/harfbuzz`, `converters/fribidi`, `x11/pixman`, `graphics/cairo`, `x11-toolkits/pango`, `graphics/librsvg2-rust`, `graphics/libultrahdr` | библиотеки libvips из sharp в `rocketchat89` и `rocketchat91`, которых не берёт `vips` (TIFF, текст, SVG, Ultra HDR), разделяемые, с опциями sharp-libvips: без X11, документации, NLS, тестов, интроспекции, утилит |
| `dejavu`<br>`x11-fonts/dejavu` | шрифты DejaVu 2.37 (буквы аватаров `rocketchat89` и `rocketchat91`, текст ImageMagick и Java), официальный порт с `USES=fonts:fc` (aZ, 26.11.2026): fc-cache из fontconfig для работы и при установке, без mkfontscale (X11) |
| `qt-faststart`<br>`multimedia/qt-faststart` | qt-faststart (атом moov в начало MP4), возвращён для совместимости: официальный порт удалён 30.06.2022 |
| `yt-dlp`<br>`www/yt-dlp` | yt-dlp последнего релиза GitHub, а не версии официального порта (aZ, 12.11.2026): [`yt-dlp-update.yml`](.github/workflows/yt-dlp-update.yml) смотрит раз в 6 часов, сам берёт новый релиз в порт (и его `yt-dlp-ejs`), собирает и публикует, когда больше ничего не отличается от релиза ([yt-dlp из GitHub](#yt-dlp-из-github)); с нашим `ffmpeg` и, опцией IMPERSONATE (включена по умолчанию, aZ, 16.11.2026), нашим `py312-curl-cffi` для `--impersonate`; JavaScript-рантайм по умолчанию — node из `node24` (два наших патча: yt-dlp включает только deno; aZ, 26.11.2026), его пакеты Python — из этого дерева (ниже) |
| `py312-yt-dlp-ejs`, `py312-brotli`, `py312-certifi`, `py312-mutagen`, `py312-pycryptodomex`, `py312-requests`, `py312-charset-normalizer`, `py312-idna`, `py312-pysocks`, `py312-urllib3`, `py312-websockets`, `py312-cffi`, `py312-pycparser`<br>`www/py-yt-dlp-ejs`, `archivers/py-brotli`, `security/py-certifi`, `audio/py-mutagen`, `security/py-pycryptodomex`, `www/py-requests`, `textproc/py-charset-normalizer`, `dns/py-idna`, `net/py-pysocks`, `net/py-urllib3`, `devel/py-websockets`, `devel/py-cffi`, `devel/py-pycparser` | пакеты Python для `yt-dlp` и `py312-curl-cffi` на нашем `python312` (aZ, 26.11.2026: «Делаем его самодостаточным — лишние зависимости убираем, нужные собираем у нас.»): официальные порты как есть ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), `py312-brotli` — на brotli из `brotli`, `py312-cffi` — на libffi из azbsd, requests и urllib3 — с SOCKS (PySocks); `py312-yt-dlp-ejs` — наш: скрипты yt-dlp-ejs 0.8.0 уже собранными, как они лежат в wheel на PyPI (официальный порт собирает их с deno и выполняет им же; aZ, 26.11.2026 13:40), выполняет их node из `node24` |
| `gallery-dl`<br>`www/gallery-dl` | gallery-dl последнего релиза GitHub, а не версии официального порта (aZ, 04.12.2026), как `yt-dlp`: [`gallery-dl-update.yml`](.github/workflows/gallery-dl-update.yml) смотрит раз в 6 часов, сам берёт новый релиз в порт (его sdist с PyPI, с SHA-256, которую даёт PyPI), собирает и публикует, когда больше ничего не отличается от релиза ([gallery-dl из GitHub](#gallery-dl-из-github)); в остальном — официальный порт как есть, системный файл конфигурации — `/usr/local/etc/gallery-dl.conf`, на наших `py312-requests` (выше), `python312` и `py312-sqlite3` (ниже) |
| `node24`, `node24-npm`, `node24-yarn`, `node24-corepack`<br>`www/node24`, `www/npm-node24`, `www/yarn-node24`, `www/corepack-node24` | Node.js 24.22.3 (для yt-dlp, Kibana 6 и OpenSearch Dashboards 2.17 и 2.19; выпуск безопасности от 11.11.2026, новее официального порта с 24.22.2) с npm, Yarn 1 и corepack: `node` на c-ares, ICU, nghttp2, libuv и SQLite из azbsd, brotli и zstd из `brotli` и `zstd`, OpenSSL из `openssl` (с хранилищем сертификатов базы) и zlib базы и библиотеках ниже; без DTrace; npm и Yarn — официальные порты как есть, corepack — наш (node24-corepack: 0.37 работает только на Node 22 и 24, у Node 18 — node18-corepack; один из двух) |
| `node18`, `node18-npm`, `node18-yarn`, `node18-corepack`<br>`www/node18`, `www/npm-node18`, `www/yarn-node18`, `www/corepack-node18` | Node.js 18.20.8, последний 18.x (конец поддержки 30.04.2025), для старого проекта, снова в портах (официальный порт удалён 2025-09-03), с npm 10.9.10 и corepack 0.33.0 (последние для Node 18) и Yarn 1.22.19 (тот же, что `node24-yarn`): `node` на c-ares, ICU, nghttp2 и libuv из azbsd, brotli из `brotli`, llhttp 9.4.3 из `www/llhttp`, OpenSSL из `openssl` и zlib базы; исправления уязвимостей после конца поддержки — как их несёт SUSE для своего nodejs18 18.20.8 (SLE 15 SP4 LTSS; с llhttp 9) и, перенесённые на 18, исправления из выпусков безопасности Node.js 22 и 24 за октябрь и ноябрь 2026 (dns, http.Agent, tls.checkServerIdentity, https.Agent, zlib, crypto в снимках запуска; исправления кода TLS и HTTP/2, в том числе серверного; промежуточные сертификаты eMudhra/emSign со скомпрометированными ключами отвергаются в любой цепочке), с undici 6.29.1 из Node.js 22.23.4 вместо 5.29.0 (список, а также что не взято и почему, — в `www/node18/Makefile`); у npm — исправление CVE-2026-9496 (из pacote 21.5.1) в обоих его pacote и brace-expansion 2.1.8, ip-address 10.7.6, picomatch 4.0.7 и postcss-selector-parser 7.1.8 из реестра npm вместо встроенных в него 2.0.2, 10.1.0, 4.0.3 и 7.1.1 (их 17 CVE, а также не взятые CVE glob, minimatch и sigstore, исправленные только в новой основной версии, — в `www/npm-node18/Makefile`); один из `node18` и `node24`, вместе с их npm, yarn и corepack (`pkg install node18 node18-npm node18-yarn` убирает те, что от node24; не вместе с `kibana68`, которому нужен node24) |
| `libada`, `llhttp`, `nbytes`, `libnghttp3`, `libngtcp2`, `simdjson`, `uvwasi`, `hdr_histogram`<br>`devel/libada`, `www/llhttp`, `www/nbytes`, `www/libnghttp3`, `net/libngtcp2`, `devel/simdjson`, `devel/uvwasi`, `graphics/hdr_histogram` | библиотеки, которые Node.js встраивает, портами этого дерева (aZ, 11.11.2026): официальные порты как есть, `uvwasi` — наш, на libuv из azbsd, `libada` — наш: ada 4.1.1, новее официальной 3.4.4 (aZ, 16.11.2026: 4.0.0, та, что в Node.js 24.22.3; 22.11.2026: 4.1.1, её исправления памяти) |
| `python312`, `py312-sqlite3`, `mpdecimal`, `python3`<br>`lang/python312`, `databases/py-sqlite3`, `math/mpdecimal`, `lang/python3` | Python 3.12 — версия Python по умолчанию дерева портов — под именами официальных пакетов (aZ, 11.11.2026), чтобы пакеты `py312-*` репозитория FreeBSD ставились поверх него и работали с ним: опции официального пакета (LTO, PYMALLOC, IPV6), кроме NLS (выключен, как везде: 16.11.2026), libffi, expat и readline из azbsd, OpenSSL из `openssl`, ncurses, zlib, bzip2 и liblzma базы, libmpdec из `mpdecimal` (официальный порт как есть); его модуль sqlite3 — `py312-sqlite3` — на SQLite из azbsd; без gdbm и tkinter; `python3` — официальный метапорт как есть (`bin/python3` и другие ссылки на Python 3.12) |
| `ruby34`, `ruby34-gems`, `ruby34-bundler`, `ruby34-rake`, `ruby34-etc`, `ruby34-logger`, `ruby34-rack`, `ruby34-rackup`, `ruby34-passenger-nginx`<br>`lang/ruby34`, `devel/ruby-gems`, `sysutils/rubygem-bundler`, `devel/rubygem-rake`, `devel/rubygem-etc`, `devel/rubygem-logger`, `www/rubygem-rack`, `www/rubygem-rackup`, `www/rubygem-passenger` | Ruby 3.4.13 (исправления Regexp и String от 18.11.2026, раньше дерева портов) — версия Ruby по умолчанию дерева портов, под именами официальных пакетов (aZ, 20.11.2026), наш: GMP и YJIT вкл., RDOC выкл., libffi, GMP и libyaml из azbsd, без libunwind; RubyGems 4.0.24, Bundler 4.0.24 (`bundle`; порт Ruby его не ставит) и гемы, нужные Passenger, — официальные порты как есть; Phusion Passenger 6.3.0 для nginx (агент `nginx-passenger`), наш: только вкус nginx, без APR, на libcurl нашего `curl`, анонимная телеметрия его агента выключена, пока её не включит конфигурация (`passenger_disable_anonymous_telemetry off;` в nginx.conf; патч официального порта меняет лишь значение по умолчанию, которое показывает конфигурация), так же — его ежедневная проверка обновлений безопасности, которая шлёт Phusion версии Passenger и nginx (`passenger_disable_security_update_check off;`; официальный порт её не выключает) |
| `gmake`, `pkgconf`, `rust`<br>`devel/gmake`, `devel/pkgconf`, `lang/rust` | GNU make 4.4.1, pkgconf 3.0.9 и Rust 1.99.1 для серверов — ими там собираются расширения гемов (aZ, 20.11.2026): официальные порты как есть ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), gmake без NLS, pkgconf без документации, Rust с LTO (ThinLTO rustc и его LLVM), без SOURCES, WASM, документации, GDB и PORT_LLVM; сборки дерева берут официальные пакеты этих трёх как инструменты сборки (`AZBSD_TOOLS_OFFICIAL` в [`tools/build.sh`](tools/build.sh)) |
| `meson`, `ninja`<br>`devel/meson`, `devel/ninja` | Meson 1.12.1 и Ninja 1.13.2 для серверов и Python (aZ, 16.12.2026): официальные порты как есть ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), meson на нашем `python312`, ninja — то, что он запускает (с дополнениями bash и zsh, без документации); distfile meson — тот же, что берут сборки [`tools/ubuntu`](tools/ubuntu), с `https://src.azbsd.com`; сборки дерева берут официальные пакеты этих двух как инструменты сборки (`AZBSD_TOOLS_OFFICIAL` в [`tools/build.sh`](tools/build.sh): `USES=meson`, `USES=ninja`) |
| `automake`, `autoconf`, `autoconf-switch`, `m4`<br>`devel/automake`, `devel/autoconf`, `devel/autoconf-switch`, `devel/m4` | GNU automake 1.20, autoconf 2.73 (со скриптами autoconf-switch) и m4 1.4.21: официальные порты как есть ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), без INFO и NLS; automake наш с тех пор, как `Mk/Uses/autoreconf.mk` пина потребовал automake, которого в официальных пакетах ещё не было (19.11.2026), autoconf, autoconf-switch и m4 — то, с чем он работает (aZ, 26.11.2026: «Делаем его самодостаточным — лишние зависимости убираем, нужные собираем у нас.»); сборки дерева берут официальные пакеты этих трёх как инструменты сборки (`AZBSD_TOOLS_OFFICIAL` в [`tools/build.sh`](tools/build.sh): phpize каждого модуля PHP, `USES=autoreconf`), automake — наш |
| `binutils`<br>`devel/binutils` | GNU binutils 2.44 (с gold) — `as` и `ld` для `gcc16` (aZ, 26.11.2026): официальный порт ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)) во флейворе native, без INFO, ELFU и RELRO, без zstd (сжатие отладочных секций, которых в наших сборках нет), zlib базы; сборки дерева берут официальный пакет как инструмент сборки (`AZBSD_TOOLS_OFFICIAL`: `USE_BINUTILS` из `USES=azgcc`) |
| `erlang-runtime28`, `rabbitmq`<br>`lang/erlang-runtime28`, `net/rabbitmq` | RabbitMQ 4.4.1 на Erlang/OTP 28.5 (aZ, 20.11.2026): официальные порты как есть ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), Erlang 28.5.0.10 раньше пина (порт этого дерева с официальным Makefile e700b9a6ca, ради его исправлений безопасности) с KQUEUE, OPENSSL (crypto из `openssl`) и SHARING, без CHUNKS, CORBA, SCTP, DTrace, Java, ODBC и WX |
| `procmail`<br>`mail/procmail` | procmail с master апстрима (BuGlessRB/procmail на 8b379c4, 12.08.2026: v3.24 и 13 коммитов после него, среди них укрепление работы с памятью 2026 года; 3.24.260812) — локальная доставка с фильтрами (aZ, 20.11.2026; master — aZ, 21.11.2026), наш: из патчей официального порта для 3.22 — только нужные 3.24 (пути, сборка) |
| `py312-pip`, `py312-wheel`, `py312-packaging`, `py312-supervisor`<br>`devel/py-pip`, `devel/py-wheel`, `devel/py-packaging`, `sysutils/py-supervisor` | для нашего `python312`: pip 26.3.1, новее официальной 23.3.2 (CVE-2025-8869: её собственная распаковка tar-архивов не проверяет, куда ведут символические ссылки); wheel, packaging и supervisor — официальные порты как есть |
| `py312-spf-engine`, `py312-pyspf`, `py312-authres`, `py312-pymilter`, `py312-dnspython`, `libmilter`<br>`mail/py-spf-engine`, `mail/py-pyspf`, `mail/py-authres`, `mail/py-pymilter`, `dns/py-dnspython`, `mail/libmilter` | SPF-сервер политик Postfix (`policyd-spf`) и `pyspf-milter` со всем, что им нужно, на нашем `python312` (aZ, 19.11.2026): официальные порты как есть ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), `py312-pymilter` — на libmilter из `mail/libmilter` (его умолчание), а не из базы, которая может быть собрана без sendmail; `py312-dnspython` — с IDNA (IDNA 2008 для интернационализованных доменов в проверках SPF, на `py312-idna`), без DNSSEC, DOH, DOQ и TRIO (26.11.2026: pyspf спрашивает системный резолвер, который сам проверяет DNSSEC, а DNS поверх HTTPS и QUIC и trio ему не нужны, но потянули бы py-cryptography, aioquic и стек httpx) |
| `opendkim`<br>`mail/opendkim` | DKIM-milter Postfix (aZ, 19.11.2026): официальный порт ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)) с FILTER (milter, rc.d `milter-opendkim`) на libmilter из `mail/libmilter`, резолвер базы вместо UNBOUND (без `unbound`), без LUA; остальные опции выключены, как в официальном умолчании |
| `opendmarc`, `public_suffix_list`<br>`mail/opendmarc`, `dns/public_suffix_list` | DMARC-milter Postfix (aZ, 16.12.2026): официальные порты ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)); `opendmarc` 1.4.2 с выключенными опциями SPF и DOCS: без своей проверки SPF и без libspf2 (результат SPF — первое поле `Received-SPF`, которое ставит `policyd-spf`), на libmilter из `mail/libmilter`, без Perl-скриптов сводных отчётов, а значит, без Perl и клиента MySQL при работе, с исправлениями develop апстрима после 1.4.2 (CVE-2024-25768 и другие, разбор полей ARC, запись DMARC, поле From, строгое выравнивание) и нашим (границы разбора полей `Authentication-Results`); входящие поля `Authentication-Results` до него снимает Postfix (`header_checks`, RFC 8601, раздел 5); `public_suffix_list` — список Mozilla для организационного домена (RFC 7489, 6.6.3), версия — его дата (261031) |
| `proxychains-ng`<br>`net/proxychains-ng` | программы через цепочку SOCKS- и HTTP-прокси (`proxychains`; aZ, 19.11.2026): официальный порт как есть |
| `rtorrent`, `libtorrent`<br>`net-p2p/rtorrent`, `net-p2p/libtorrent` | BitTorrent-клиент в консоли и его библиотека (aZ, 19.11.2026): официальные порты как есть ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), XML-RPC на tinyxml2 внутри rtorrent, kqueue, OpenSSL из `openssl`, libcurl нашего `curl` |
| `vm-bhyve`, `bhyve-firmware`, `edk2-bhyve`, `grub2-bhyve`<br>`sysutils/vm-bhyve`, `sysutils/bhyve-firmware`, `sysutils/edk2`, `sysutils/grub2-bhyve` | управление ВМ bhyve, vm-bhyve 1.7.5 (aZ, 19.11.2026): официальные порты ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), vm-bhyve с BHYVE_FIRMWARE (UEFI-гости: edk2-bhyve из `sysutils/edk2`), GRUB2_BHYVE (гости с загрузкой через grub: `grub2-bhyve`), TMUX (консоли гостей в tmux) и EXAMPLES (шаблоны гостей: `vm init` кладёт их `default.conf` в `.templates`) |
| `amnezia-tools`, `amnezia-kmod`<br>`net/amnezia-tools`, `net/amnezia-kmod` | `awg`, `awg-quick` и rc.d-скрипт `amnezia` AmneziaWG (WireGuard с защитой от распознавания; aZ, 19.11.2026) и его модуль ядра `if_amn`: официальные порты как есть; модуль собирается по исходникам ядра выпуска (gitup `releng/15.1` в сборке), один на GENERIC и ядро aZ; без `amneziawg-go` — `awg-quick` зовёт его только без модуля |
| `virtualbox72`, `virtualbox72-kmod`, `virtualbox72-additions`<br>`emulators/virtualbox72` (флейвор nox11), `emulators/virtualbox72-kmod`, `emulators/virtualbox72-additions` (флейвор nox11) | VirtualBox 7.2.22 без рабочего стола (aZ, 20.11.2026): официальные порты `emulators/virtualbox-ose-72`, `-kmod-72` и `-additions-72` ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk); до 07.12.2026 так назывались и наши каталоги); VirtualBox (`VBoxManage`, `VBoxHeadless`, `VBoxSVC`, rc.d-скрипты `vboxheadless` и `vboxwatchdog`) с AIO, TPM, UDPTUNNEL и VNC (пакет расширения VNC), без PYTHON, R0LOGGING, VBOXIMG, VDE и WEBSERVICE (ALSA, DBUS, DEBUG, DOCS, GUESTADDITIONS, NLS, PULSEAUDIO, QT6 и X11 в флейвор nox11 не входят), на libjpeg (mozjpeg), libpng и libxml2 из azbsd и libcurl нашего `curl`, libvpx, libogg, libvorbis, libtpms и libvncserver — из этого дерева (ниже; aZ, 26.11.2026, до того — официальные пакеты); модули ядра `vboxdrv`, `vboxnetflt` и `vboxnetadp` (rc.d-скрипт `vboxnet`) с VIMAGE, без DEBUG и INVARIANTS, собираются по исходникам ядра выпуска (gitup `releng/15.1` в сборке), один на GENERIC и ядро aZ; Guest Additions для гостя FreeBSD (`vboxguest`, `vboxvfs`, `VBoxService`, `VBoxControl`), без X11, DBUS и DEBUG |
| `libogg`, `libvorbis`, `libvpx`, `libtpms`, `libvncserver`, `lzo2`, `libgcrypt`, `libgpg-error`<br>`audio/libogg`, `audio/libvorbis`, `multimedia/libvpx`, `sysutils/libtpms`, `net/libvncserver`, `archivers/lzo2`, `security/libgcrypt`, `security/libgpg-error` | библиотеки `virtualbox72` (aZ, 26.11.2026: «Делаем его самодостаточным — лишние зависимости убираем, нужные собираем у нас.»): libogg 1.3.6, libvorbis 1.3.7 и libvpx 1.17.0 (его запись), libtpms 0.10.3 (TPM, на OpenSSL из `openssl`; раньше пина: порт этого дерева с официальным Makefile 3c9affb17b35, ради его уязвимостей), LibVNCServer 0.9.15 (VNC: с Libgcrypt 1.12.5 (раньше пина: порт этого дерева с официальным Makefile cb0eeb70ab, ради исправлений его случайных чисел), libgpg-error 1.61 и LZO 2.10, OpenSSL из `openssl`, libpng и libjpeg из azbsd); официальные порты как есть ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), без документации |
| `axel`, `dmidecode`, `smartmontools`<br>`ftp/axel`, `sysutils/dmidecode`, `sysutils/smartmontools` | axel 2.17.14 (загрузка в несколько соединений), dmidecode 3.7 (таблицы SMBIOS), smartmontools 7.5 (`smartctl`, `smartd`; aZ, 19.11.2026): официальные порты как есть, без NLS и DOCS |
| `stunnel`<br>`security/stunnel` | stunnel 5.82 — TLS-обёртка для сетевых служб без шифрования (aZ, 19.11.2026): официальный порт ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)) с IPV6 и моделью потоков PTHREAD, без FIPS, LIBWRAP (TCP wrappers), моделей FORK и UCONTEXT и документации (aZ, 23.11.2026); OpenSSL из `openssl`, rc.d-скрипт `stunnel`; без `bin/stunnel3` — обёртки синтаксиса stunnel 3.x на Perl (Perl нужен только для сборки; aZ, 23.11.2026) |
| `openssl`<br>`security/openssl` | OpenSSL 3.5.10 — ветка долгой поддержки (у апстрима — до 08.04.2030), для пакетов этого дерева вместо OpenSSL базы (aZ, 12.12.2026): его берут порты этого дерева, которым нужен SSL (`USES=ssl`, `DEFAULT_VERSIONS ssl=openssl`), и `azbsd` с `curl`; сжатие сертификатов (RFC 8879) — `brotli` и `zstd` этого дерева и zlib базы, KTLS, `ec_nistp_64_gcc_128`, провайдер legacy (RC4 сайтов на PHP), в остальном опции базы (без ARIA, IDEA, MDC2, SM2, SM3, SM4), без движка CAPI; меньше кода, чем у базы: без SCTP, TLS 1.0, TLS 1.1, DTLS 1.0, NPN, устаревших эллиптических кривых TLS, GOST и Certificate Transparency (aZ, 12.12.2026); библиотеки как у официального порта (`libcrypto.so.17`, `libssl.so.17`, версии символов апстрима — у базы они другие), OPENSSLDIR — `/etc/ssl` базы (её `openssl.cnf` и сертификаты certctl); без статических библиотек (они — в `openssl-static`, только для `pkg`); исправление openSUSE: чтение по NULL в `ocsp_find_signer_sk()` |
| `openssl-static`<br>`security/openssl-static` | статические `libssl.a` и `libcrypto.a` из `openssl` (тот же Makefile, версия, опции и патч) с заголовками, в `lib/openssl-static` и `include/openssl-static`, для `pkg`, который их вшивает (aZ, 14.12.2026): пакет для сборки, не для серверов |
| `libarchive`<br>`archivers/libarchive` | libarchive 3.8.11 — выпуск официального порта — для `pkg`, который вшивает его `libarchive.a` (aZ, 13.12.2026 и 14.12.2026): на OpenSSL из `openssl`, `zstd` и GNU libiconv из `libiconv`, liblzma, libbz2 и libz базы; без lz4, xar, LZO, Nettle, libb2 и без программ (tar, cpio и unzip — в базе); `libarchive.so.13` и `libarchive.a` (в libarchive 3.8.7 базы нет исправлений чтения tar из 3.8.8–3.8.11) |
| `libiconv-static`<br>`converters/libiconv-static` | GNU libiconv из `libiconv` (тот же выпуск и патчи) статическим `libiconv.a`, PIC, в `lib/libiconv-static`, для `libarchive.a` в `pkg` (aZ, 14.12.2026): пакет для сборки, не для серверов |
| `brotli`<br>`archivers/brotli` | Brotli 1.2.1 (тот же выпуск, что у curl в `azbsd`) — разделяемые `libbrotlicommon`, `libbrotlidec` и `libbrotlienc` для пакетов этого дерева вместо тех, что были в `azbsd` (там остались только статические; aZ, 12.12.2026): официальный порт с его опцией STATIC (и архивы `libbrotli*.a`, которые `pkg` вшивает под статическим OpenSSL из `openssl-static`), с программой `brotli` |
| `zstd`<br>`archivers/zstd` | Zstandard 1.6.0 (тот же выпуск, что у curl в `azbsd`) — разделяемая `libzstd` для пакетов этого дерева вместо той, что была в `azbsd` (там осталась только статическая; aZ, 12.12.2026): официальный порт 1.6.0, собранный clang 19 базы (распаковка быстрее, чем у clang 23 и GCC 16), с форматами 0.5–0.7, с `.lz4` в программе `zstd` (lz4 из `liblz4`) |
| `liblz4`<br>`archivers/liblz4` | LZ4 1.11.1 — разделяемая `liblz4` для пакетов этого дерева вместо той, что была в `azbsd` (там осталась только статическая; aZ, 12.12.2026): официальный порт как есть, собранный clang 19 базы (распаковка быстрее, чем у clang 23 и GCC 16), с программой `lz4` |
| `pkg`<br>`ports-mgmt/pkg` | pkg 2.9.4 — менеджер пакетов серверов (aZ, 12.12.2026: официальных пакетов на серверах нет, и pkg тоже), статический по назначению на OpenSSL и libarchive этого дерева (aZ, 14.12.2026): официальный порт ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)); в `pkg`, `pkg-static` и `libpkg.so.4` вшиты статический OpenSSL из `openssl-static`, `libarchive.a` из `libarchive`, `libiconv.a` из `libiconv-static`, `libzstd.a` из `zstd` и архивы `brotli`, их символы скрыты — пакет ни от чего не зависит, как официальный (pkg(7) ставит его одного, pkg обновляет себя первым и один), и в процессе pkg одна OpenSSL — наша; `pkg` и `libpkg.so.4` берут только библиотеки базы (liblzma, libbz2, libz, libmd, libutil, libelf), `pkg-static` — никаких; встроенные SQLite, libucl и Lua — как у официального пакета; на сервере с репозиторием `azbsd` `pkg upgrade` ставит его на место официального раньше всего остального (pkg сначала обновляет себя, потом запускается заново); сборки этого дерева упаковывают каждый порт официальным пакетом, как прежде (`AZBSD_TOOLS_OFFICIAL` в [`tools/build.sh`](tools/build.sh)) |
| `github-act-runner`, `gh`<br>`devel/github-act-runner`, `devel/gh` | self-hosted раннер GitHub Actions на Go, github-act-runner 0.13.0 от ChristopherHX (aZ, 20.11.2026: сборки в jail FreeBSD; у раннера GitHub, actions/runner, сборки под FreeBSD нет), и gh 2.103.3, утилита командной строки GitHub (шаги этих сборок зовут `gh api`): официальные порты как есть ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)); github-act-runner — с cgo, PIE (у официального порта — статический бинарник, CGO_ENABLED=0), оба собраны нашим `go127` (`Mk/Uses/azgo.mk`), gh — на git из `devel/git`, телеметрия выключена, пока её не включит сам пользователь (патч Fedora и значение `disabled` по умолчанию у её параметра конфигурации; включают `gh config set telemetry enabled` или `GH_TELEMETRY=1`); JavaScript-действия идут на `node` из `node24` |
| `go127`<br>`lang/go127` | Go 1.27.5, тулчейн программ Go этого дерева (aZ, 12.12.2026), впереди 1.27.4 пина официального дерева (выпуск безопасности: CVE-2026-97047, -97048, -97049, -97050, -97053), собран с уровнем CPU, и его GOAMD64 (`v2`, `v3`) — умолчание того, что он собирает (`go env GOAMD64`); `GOTOOLCHAIN=local` (по `go.mod` с более новым Go чужой тулчейн не скачивается и не запускается — как у Gentoo, Alpine и OpenBSD); C-компилятор cgo по умолчанию — `cc` базы. Программы Go дерева (`gh`, `github-act-runner`, `rclone`, `mongodb-tools`) берут его уровень и защиты портов через [`Mk/Uses/azgo.mk`](Mk/Uses/azgo.mk): PIE, RELRO и BIND_NOW, CFLAGS портов для C их cgo |
| `cvs`<br>`devel/cvs` | клиент CVS для workflow на наших раннерах (openbsd-fetch из azsupport/php-src: ветки -stable портов OpenBSD через anoncvs; aZ, 24.11.2026: наш порт с минимальной сборкой): официальный порт ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)) без KERBEROS (официальному пакету нужен Kerberos базы — libgssapi_krb5.so.122 и libkrb5.so.122, которых в наших мирах нет: он не запускался), INFO и EXAMPLES; IPV6 исключён, как в официальном |
| `php56-phpmyadmin49`, `php74-phpmyadmin52` … `php86-phpmyadmin52`<br>`databases/php56-phpmyadmin49`, `databases/php74-phpmyadmin52` … `databases/php86-phpmyadmin52` | phpMyAdmin на каждый PHP (aZ, 19.11.2026; до 07.12.2026 — `php56-phpmyadmin` и `phpXY-phpmyadmin`, `databases/phpmyadmin`, `phpmyadmin5` и `phpmyadmin5-phpXY`: [сервер с elasticsearch6, kibana6 или phpMyAdmin](#сервер-с-elasticsearch6-kibana6-или-phpmyadmin)): 4.9.11 для PHP 5.6 (ветка для 5.5–7.4), 5.2.3 для 7.4 и 8.1–8.6; официальные порты с модулями их опций по умолчанию (bz2, gd, mbstring, zip, zlib) и обязательными, кроме mysqli и openssl: их у нас по два варианта (`phpXY-mysqli` или `-mysqli-openssl`, `phpXY-openssl` или `-openssl-legacy`), ставится один из двух; на сервере один phpMyAdmin (`www/phpMyAdmin`) |
| `elasticsearch68`<br>`textproc/elasticsearch68` | Elasticsearch 6.8.23, последний 6.x, для легаси-сайтов (до 07.12.2026 — `elasticsearch6` и `textproc/elasticsearch6`: [сервер с elasticsearch6, kibana6 или phpMyAdmin](#сервер-с-elasticsearch6-kibana6-или-phpmyadmin)), снова портом (официальный порт убран 01.01.2023, на 6.8.16): его rc-скрипт с профилями; на нашем OpenJDK 21 (`java/openjdk21`; aZ, 12.11.2026: один JDK с OpenSearch; в `jvm.options` — `-Djava.security.manager=allow`, без которого JDK 18 и новее не даёт включить Security Manager), вывод запуска (четыре строки предупреждения JDK о `System::setSecurityManager`, две о провайдере локалей COMPAT, ошибка запуска) — в `/var/log/elasticsearch/elasticsearch-console.log`, а не на терминал, без процессов рядом с JVM; без ML; файлы ошибок при падении JVM — в `/var/log/elasticsearch`; без лишней записи (aZ, 11.11.2026): нет дампа кучи при OutOfMemoryError, нет журнала GC, в `/tmp` только один `/tmp/elasticsearch` (нет `hsperfdata`; это временный каталог, `elasticsearch_tmpdir` в `rc.conf`, создаётся заново при каждом запуске), нет архивов старых журналов (файлы журналов из `log4j2.properties` Elastic как есть, ротация только по размеру, старый файл сразу удаляется: ни файлов с датой, ни `.gz`); `xpack.ssl.cipher_suites` без четырёх наборов, которых в OpenJDK 17 и 21 больше нет (нет `[ERROR]` о неподдерживаемых шифрах при запуске); `jvm.options` для OpenJDK 17 и новее, один файл на все серверы (`-XX:UseAVX=2` только для JDK 10: на JDK 17 она давала предупреждение при каждом запуске на процессоре без AVX2; `-XX:+ExitOnOutOfMemoryError`; у каждой правки в файле указан источник); куча сервера — `elasticsearch_heap="4g"` в `rc.conf` (`-Xms` и `-Xmx`), без неё — 31g из `jvm.options` (ниже порога сжатых указателей; для сервера с 64 ГБ памяти и больше: при меньшей памяти задать `elasticsearch_heap`, не больше половины памяти); утилиты при ручном запуске (`elasticsearch-keystore`, `elasticsearch-plugin` и другие) тоже ничего не оставляют в `/tmp`; лицензии: дистрибутив по умолчанию, с X-Pack, поэтому Apache 2.0 и Elastic License 1.0 (его `LICENSE.txt`): бесплатное использование, без права распространения |
| `kibana68`<br>`textproc/kibana68` | Kibana 6.8.23, последний 6.x, для легаси-сайтов вместе с `elasticsearch68` (до 07.12.2026 — `kibana6` и `textproc/kibana6`; каталог `www/kibana6` прежний), снова портом (официальный порт убран 31.03.2022, на 6.8.16, с Node.js 10): на нашем `node24`, с возвращённым из Node.js 10 тем, что ему нужно (`util.is*` и `util.log`, MD4 webpack 4 как MD5, необработанный отказ промиса — предупреждение, IPv4-адрес `localhost` первым), с исправлениями hapi для Node.js 11 и 16 в его hapi 17 и с `re2` (метки Timelion) как node-re2 1.27.1, собранным под этот Node.js, со встроенными в него RE2 2025-11-05 и abseil 20260817.0 (node-re2 с другими останавливает сборку); его rc-скрипт с daemon(8), от пользователя www, `reload` для журнала; без Machine Learning и Reporting (Chromium и PhantomJS для FreeBSD нет), бандлы браузера собраны при сборке под этот набор плагинов; лицензии: дистрибутив по умолчанию, с X-Pack, поэтому Apache 2.0 и Elastic License 1.0 (его `LICENSE.txt`): бесплатное использование, без права распространения |
| `opensearch211`<br>`textproc/opensearch211` | OpenSearch 2.11.1, последний 2.11.x, для узла кластера на 2.11.1, пока этот кластер не перейдёт на 2.17 или 2.19 (aZ, 01.12.2026): `opensearch217` на бандле 2.11.1 — его rc-скрипт с профилями и кучей, `jvm.options`, ротация журналов и JNA из `devel/jna`; на нашем OpenJDK 21 (`java/openjdk21`; aZ, 01.12.2026; OpenSearch называет для 2.11.x Java 11 и 17, а 21 — с 2.12.0, поэтому бандл сначала проверен на 21: его узел проиндексировал, нашёл, сделал снимок и восстановил его, 01.12.2026; если 21 не подойдёт, для одного этого порта вернётся `java/openjdk17`); плагины бандла без тех четырёх, что убраны у `opensearch217` (`opensearch-security`, k-NN, Neural Search, Performance Analyzer: остальные 15 и все модули на месте; ML Commons без двух jar с нативным кодом локальных моделей); jar-файлы бандла как есть |
| `opensearch217`<br>`textproc/opensearch217` | OpenSearch 2.17.1, последний 2.17.x (2.17.2 так и не вышел), для старого проекта: бандл OpenSearch, который ставил официальный `textproc/opensearch` на 2.17.1 (ветка 2025Q1 freebsd-ports), с его rc-скриптом с профилями, на нашем OpenJDK 21 (`java/openjdk21`, JDK его бандла и 3.x; aZ, 12.11.2026) и JNA из `devel/jna` (его библиотека из `lib/jna`, при запуске ничего не распаковывается); без `opensearch-security` (aZ, 12.11.2026: без TLS и без паролей; rc-скрипт не запускает его, если в `opensearch.yml` есть настройка `plugins.security.*`, например `plugins.security.disabled: true`, и называет эти строки) и без плагинов, которые не работают на FreeBSD или которым нужен такой: k-NN (его движки — нативный код Linux), Neural Search, Performance Analyzer (остальные 19 плагинов бандла и все модули на месте, как в кластере aZ на 2.17.1, чтобы узел из этого пакета мог заменить его узел; ML Commons работает только с удалёнными моделями: локальным нужен нативный код Linux, и два jar с этим кодом — ONNX Runtime с CUDA и токенизаторы DJL, 309 из 357 МиБ плагина — убраны: aZ, 12.11.2026); jar-файлы бандла как есть; решения `elasticsearch68`: куча — `opensearch_heap` в `rc.conf`, без неё — 31g из `jvm.options`, нет дампа кучи, нет журнала GC, в `/tmp` только `/tmp/opensearch` (`opensearch_tmpdir`, создаётся заново при каждом запуске), нет архивов старых журналов, вывод запуска — предупреждения JDK 21 при каждом запуске о том, что OpenSearch задаёт сам (`System::setSecurityManager`, инкубаторный модуль `jdk.incubator.vector`, локаль-провайдер COMPAT), и ошибка запуска — в `/var/log/opensearch/opensearch-console.log`, а не на терминал, без процессов рядом с JVM; утилиты при ручном запуске работают без `JAVA_HOME` и ничего не оставляют в `/tmp`; пути официального порта — `/var/db/opensearch` и `/var/log/opensearch` |
| `opensearch219`<br>`textproc/opensearch219` | OpenSearch 2.19.8, на месте официального `textproc/opensearch219` и впереди него (во freebsd-ports 2.19.6, 12.11.2026 и 26.11.2026), для перехода кластера aZ с 2.17.1 на 3.x (aZ, 12.11.2026: на 3.x обновляются только с 2.19): его сайты отдают `query_string` текст посетителей, а до 2.19.6 включительно `query_string` с глубоко вложенными скобками переполняет стек парсера Lucene и останавливает узел — 2.19.7 этого не допускает (`search.query.max_query_nesting_depth`, 200; CVE-2025-9624 — `query_string` из вложенных условий — исправлена с 2.19.4 настройкой `search.query.max_query_string_length`, 32000), и 2.19.8 — выпуск той же ветки с исправлениями безопасности: Jackson 2.18.12 и zstd-jni 1.5.7-25 (12 CVE, среди них парсеры CBOR и Smile, которые читают тела запросов любого клиента HTTP-порта), netty 4.1.141.Final, ограничены параметры `min_hash`; остальные исправления 2.19.7 и 2.19.8 перечислены в заголовке его Makefile; на нашем OpenJDK 21 (`java/openjdk21`: JDK его бандла и наименьший для 3.x; 2.x не работает на JDK 24 и новее — они отказывают его Security Manager) и JNA из `devel/jna`; все решения `opensearch217`: без `opensearch-security` (rc-скрипт не запускает его с настройкой `plugins.security.*`), k-NN, Neural Search и Performance Analyzer, `opensearch-ml` без двух его jar с нативным кодом, остальные плагины бандла и все модули на месте, и Learning to Rank (`opensearch-ltr` — единственный плагин бандла 2.19, которого нет в 2.17.1: Java); jar-файлы бандла как есть; куча — `opensearch_heap` из `rc.conf` или 31g из `jvm.options`; ничего ненужного не пишется, а вывод запуска (предупреждения JDK 21 о том, что OpenSearch задаёт сам) — в `/var/log/opensearch/opensearch-console.log`, а не на терминал; утилиты без `JAVA_HOME`; пути `/var/db/opensearch` и `/var/log/opensearch`; готовые правила Security Analytics, которые 2.19 читает из каталога конфигурации, — в `/usr/local/etc/opensearch/opensearch-security-analytics` (официальный порт их не ставит); `pkg install opensearch219` встаёт на место `opensearch217` на его данных (`tools/opensearch-upgrade-test.sh`: узел только с ролью управляющего кластером — и узел данных 2.17.1 поднимаются как 2.19.8 со своими индексами, документами и объектами плагинов; из настроек его кластера пять экспортёров query-insights по метрикам из 2.17, которых в 2.19 нет (там один экспортёр для всех), становятся `archived.*`, остальное сохраняется, а на новом кластере 2.19 они отклоняются как нераспознанные; кластер из узла каждой версии) |
| `opensearch-dashboards217`<br>`textproc/opensearch-dashboards217` | OpenSearch Dashboards 2.17.1, последний 2.17.x (2.17.2 так и не вышел), для старого проекта вместе с `opensearch217`: бандл официального порта 2.17.1 (ветка 2025Q1) на нашем `node24`, а не на Node.js 18, для которого он сделан (конец поддержки 30.04.2025; его проверка версии берёт только первое условие `engines.node`, `>=14.20.1`), без его Node.js для Linux — единственных ELF-файлов бандла (нативных модулей нет: ничего не собирается); 13 плагинов, без `securityDashboards` (в `opensearch217` нет плагина безопасности: к OpenSearch — по http без SSL и без учётных данных), `reportsDashboards` есть (Chromium в 2.17.1 нет: CSV и XLSX делает сервер, PDF и PNG — браузер); его rc-скрипт с daemon(8), от пользователя www, не запускает с настройкой плагина, которого нет в пакете (`opensearch_security.*`), читает `node.options`, `reload` для журнала, который newsyslog ротирует на 10 МБ без архивов; коммиты ветки 2.17 после 2.17.1, что подходят для сборки из бинарного архива, и исправления безопасности после 2.17.1, которые его касаются (DoS `/api/core/capabilities`, CVE-2026-75897; редиректы на чужой сайт; `__proto__` при импорте; `@hapi/content`, `@hapi/inert`, js-yaml 3.15.2; и те исправления из 3.x, что взяты и в `opensearch-dashboards219`: DoS цепочки функций-источников Timeline, подсчёта сохранённых объектов и сжатого импорта): список, а также что не взято и почему, — в `textproc/opensearch-dashboards217/Makefile` |
| `opensearch-dashboards219`<br>`textproc/opensearch-dashboards219` | OpenSearch Dashboards 2.19.7, на месте официального `textproc/opensearch-dashboards219` и впереди него (во freebsd-ports 2.19.6, 13.11.2026), вместе с `opensearch219` (кластер aZ переходит с 2.17.1 на 2.19, а с ним и его Dashboards; Dashboards 2.19 — только для OpenSearch 2.19; Dashboards 2.19.8 нет, 26.11.2026: 2.19.8 вышел только у OpenSearch, и 2.19.7 работает с `opensearch219` 2.19.8): в 2.19.7 ограничен `/api/core/capabilities` (CVE-2026-75897), который `opensearch-dashboards217` исправляет патчем, и есть остальные исправления из его заметок к выпуску; все решения `opensearch-dashboards217`: бандл на нашем `node24`, а не на Node.js 18, для которого он сделан (его проверка версии берёт только первое условие `engines.node`, `>=14.20.1`), без его Node.js для Linux — единственных ELF-файлов бандла (нативных модулей нет: ничего не собирается); 15 плагинов, без `securityDashboards` (в `opensearch219` нет плагина безопасности: к OpenSearch — по http без SSL и без учётных данных), `flowFrameworkDashboards` и `queryInsightsDashboards` есть (их серверные плагины есть в `opensearch219`; заготовкам Flow Framework для семантического, гибридного, мультимодального и векторного поиска нужны k-NN и Neural Search, которых в `opensearch219` нет); его rc-скрипт с daemon(8), от пользователя www, не запускает с настройкой плагина, которого нет в пакете (`opensearch_security.*`), читает `node.options`, `reload` для журнала, который newsyslog ротирует на 10 МБ без архивов; исправления безопасности из 3.x, которые его касаются (`@hapi/content` 6.0.3; DoS цепочки функций-источников Timeline, подсчёта сохранённых объектов и сжатого импорта): список, а также что не взято и почему, — в `textproc/opensearch-dashboards219/Makefile`; `pkg install opensearch-dashboards219` встаёт на место `opensearch-dashboards217` на его сохранённых объектах (`tools/opensearch-dashboards-upgrade-test.sh`: Dashboards 2.17.1 на OpenSearch 2.17.1, затем OpenSearch 2.19.8 на его данных и Dashboards 2.19.7 с конфигурацией aZ: сохранённые объекты перенесены, читаются и экспортируются, Advanced Settings сохранены) |
| `perl5`<br>`lang/perl5.42` | Perl 5.42 под именем пакета FreeBSD (aZ, 11.11.2026), чтобы с ним работали пакеты `p5-*` из репозитория FreeBSD: официальный порт как есть (потоки, MULTIPLICITY, 64-битные целые, разделяемая libperl), без DTrace, как все сборки здесь (его пробы есть только в ядре Perl: XS-модули пакетов FreeBSD с ним загружаются и работают, `tools/perl-test.sh`) |
| `openjdk21`, `jna`, `apache-ant`<br>`java/openjdk21`, `devel/jna`, `devel/apache-ant` | JDK для `elasticsearch68`, `opensearch211`, `opensearch217` и `opensearch219`, и для OpenSearch 3.x потом, наш (aZ, 11.11.2026: чтобы сервер с Elasticsearch не получал ничего от рабочего стола; 12.11.2026: один JDK для всех: OpenSearch 2.x и Elasticsearch 6 не работают на JDK 24 и новее, где Security Manager отключён насовсем, а OpenSearch 3.x нужен JDK не ниже 21): OpenJDK 21 без графики в `/usr/local/openjdk21`, без X11, звука, шрифтов и javavmwrapper (нет `/usr/local/bin/java`), на libjpeg, FreeType и Little CMS из azbsd; JNA без X11 и JAWT, на libffi из azbsd, его библиотека — ещё и файлом `/usr/local/lib/jna/libjnidispatch.so`, который загружают `elasticsearch68`, `opensearch217` и `opensearch219` (`-Djna.boot.library.path`, `-Djna.nounpack`: при запуске ничего не распаковывается), собран на 21 для Java 8; Ant — официальный порт — на нашем JDK 21, для сборки JNA (aZ, 12.11.2026: JNA и Ant — на 21). `openjdk21` и `jna` зависят только от `azbsd` |
| `bash`, `bsddialog`, `bsnmp-ucd`, `portconfig`, `portmaster`, `rsync`, `screen`, `sudo`, `unzip`, `wget`, `yamdi`, `zip`<br>их официальные origin | утилиты серверов: официальные порты как есть ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)) с опциями aZ в Makefile каждого порта (`unzip` с ICONV — кириллические имена архивов Windows, и с исправлениями уязвимостей, которых нет в официальном порту, из Fedora: CVE-2014-8141 … CVE-2022-0530, zip-бомбы, и из Debian 6.0-31 и 6.0-32 и OpenBSD (`files/debian/`): CAN-2026-2034442 и CAN-2026-2034443 (переполнения кучи и стека), поле extra Unicode-пути короче 5 байтов (чтение за его край), CVE-2022-1271 в zipgrep, архивы ZIP64 из Windows, время из Unix-полей extra; а также образцы zipgrep с `\|`, ошибка закрытия распакованного файла, обрезанное поле extra, дескрипторы данных Zip64 из Java (madler `af0d07f`), `memmove()` в скользящем окне (OpenBSD, `files/openbsd/`), исправление CVE-2014-8139 в варианте, исправленном Info-ZIP (`unzip -t` на jar давал ошибку), `memmove()` для `\` в `UNZIP` (Fedora) и справка zipinfo (четыре `%c` патча ICONV официального порта без аргументов); `screen` с ncurses базы и сокетами в `~/.screen`, NOSOCKETDIR, и тремя исправлениями Debian (переполнение кучи при изменении размера, отступ в строке статуса, `defflow` после переподключения); `sudo` только с PAM, без AUDIT, LOGSRVD, SSL, NLS, с исправлениями CVE-2026-96512 (три коммита апстрима), CVE-2026-35535 (почтовая программа от root с группами пользователя) и файла `@includedir` с `:` в имени (коммиты апстрима `3e474c2`, `ff0b6be`, как их несёт Debian); `yamdi` с исправлением Debian для `-c`; `zip` с тремя исправлениями: с `-j` образцы `-i` и `-x` теряли пути (openSUSE), `memmove()` для `\` в `ZIP` (RHEL), смещения после имени с флагом UTF-8 (`zipnote` зависал; Gentoo); `bash` без NLS, на readline из azbsd (`readline`, не копия readline внутри bash; исправление приглашения в однобайтовой локали, как его несёт Gentoo, — в этом readline), с двумя исправлениями 5.3, как их несёт Gentoo: `wait` закончившегося фонового задания, подстановки команд при большом окружении, и исправлением openSUSE для байта 0x80–0xFF в `${…}` (bash53-019); `portmaster` только с дополнением для bash; `bsnmp-ucd` — модуль bsnmpd базовой системы для MRTG, с нашим патчем на объекты UCD-SNMP-MIB 2020 года, которые может дать FreeBSD (aZ, 15.12.2026): 64-битные объекты памяти `memTotalSwapX` … `memCachedX` (значения 32-битных, без обрезки до 32 битов), `memSysAvail` (свободные и неактивные страницы и ARC ZFS сверх его минимума, в кБ) и `ssCpuNumCpus` (`hw.ncpu`), и с файлами, которых нет в официальном порту, там, где их задумал автор модуля (aZ, 15.12.2026: каталоги MIB и определений bsnmpd): MIB того, что отдаёт модуль, `share/snmp/mibs/UCD-SNMP-MIB.txt` и `share/snmp/mibs/UCD-DISKIO-MIB.txt` (его diskIOTable), и MIB модуля hostres bsnmpd, `share/snmp/mibs/HOST-RESOURCES-MIB.txt` (hrProcessorLoad, hrSystemProcesses; RFC 2790, самая новая редакция, та же в master net-snmp), из net-snmp 5.9.5.2 (UCD-SNMP-MIB 2020 года, с объектами, добавленными после версии 2006 года из его архива: 64-битные объекты памяти, memSysAvail, ssCpuNumCpus; из дистфайла net-snmp 5.9.5.2, официального порта на пине; для `LoadMIBs` MRTG, UCD-SNMP-MIB.txt раньше UCD-DISKIO-MIB.txt, который импортирует из него; файлы с теми же путями есть у официального пакета `net-snmp`, поэтому пакеты конфликтуют: на сервере — один из двух), и дерево модуля с этими объектами, `share/snmp/defs/ucd_tree.def` (каталог определений bsnmptools; для `-i` bsnmpget и bsnmpwalk полным путём: `bsnmpwalk -i /usr/local/share/snmp/defs/ucd_tree.def …`), и уведомления этих MIB — `share/licenses/bsnmp-ucd/` (см. [Авторы и лицензии](#авторы-и-лицензии))), `wget` и `rsync` наши, с разделяемыми библиотеками azbsd (`wget`: IDN, PSL, без OPIE (вход S/KEY по FTP), исправления CVE-2026-15146, CVE-2026-58470, CVE-2026-58471 и CVE-2026-58472, как их несёт Ubuntu, CVE-2026-16599 (вход S/KEY, коммит апстрима `e9697d9`, как его несёт Fedora), CVE-2021-31879 (`Authorization:` и `Cookie:` из `--header` после редиректа уходят только на источник первого URL: патч openSUSE, как это делает curl) и обработчика SIGHUP (коммит апстрима `e1f2559`, как его несёт RHEL); `rsync` 3.5.2, раньше официального 3.5.1 ради исправлений безопасности: lz4, zstd, xxhash, без ICONV), PCRE2 из `pcre2` (`wget`) и OpenSSL из `openssl`; `portconfig`: диалог опций `make config` и portmaster (DIALOG4PORTS дерева пина), чтобы они не собирали его на сервере (aZ, 19.11.2026) |
| `tmux`, `keychain`<br>`sysutils/tmux`, `security/keychain` | tmux 3.8 — официальный порт с libevent из azbsd (без LIBEVENT_STATIC; без UTF8PROC: ширину символов даёт libc FreeBSD, дистрибутивы берут utf8proc только для macOS), ncurses и utempter базы; keychain 2.9.8 — официальный порт как есть (sh перед ssh-agent базы; его 3.x переписан на Python, официальный порт его не берёт) |
| `tcl86`<br>`lang/tcl86` | Tcl 8.6.18, последний выпуск Tcl 8.6 (aZ, 02.12.2026: его старое приложение должно работать на последнем Tcl 8.6; основной Tcl; `tcl84`, Tcl 8.4.20, был здесь с 19.11.2026 по 02.12.2026 и с 03.12.2026 вернулся для теста): официальный порт как есть (TCLMAN, TZDATA и THREADS вкл; без DTRACE, как все сборки здесь; без пакетов, которые несёт его архив); всё в этом дереве, чему нужен Tcl, берёт этот пакет: генераторы кода SQLite в `azbsd`, тесты `redis82`, `tcl86-tbcload` |
| `tcl86-tbcload`<br>`lang/tcl86-tbcload` | tbcload 1.7, загрузчик байт-кода TclPro (файлы `.tbc` от procomp и tclcompiler), для Tcl 8.6 из `tcl86` (aZ, 02.12.2026: вместо `libtbcload1.4.so` из TclPro, которую старое приложение грузит по пути): последний открытый исходник — `lib/tbcload` из [ActiveState/teapot](https://github.com/ActiveState/teapot/tree/master/lib/tbcload) на da0dc90, собран против внутренностей Tcl 8.6; грузит файлы `.tbc` формата Tcl 8.0–8.3 и формата 8.4 и новее; `libtbcload1.7.so` и `pkgIndex.tcl` — в `lib/tcl8.6/tbcload1.7`; RELRO и BIND_NOW (TEA линкует без LDFLAGS фреймворка — переданы ему), `-O3` сборок (не `-O2` TEA); его собственные тесты после сборки |
| `tcl84`<br>`lang/tcl84` | Tcl 8.4.20, последний выпуск 8.4 (2013), для старого приложения aZ (19.11.2026; с 03.12.2026 — порт для теста рядом с основным `tcl86`, от него не зависит ни один порт): официальный порт freebsd-ports fc3b56ba75eb до его удаления (7fc25c874cfc, 21.11.2017), с его патчами, на фреймворке дерева пина; THREADS вкл, TCLMAN выкл, как в том порту; рядом с `lang/tcl86` (`tclsh8.4`, `libtcl84.so.1`, `lib/tcl8.4`, `include/tcl8.4`) |
| `tcl84-tbcload`<br>`lang/tcl84-tbcload` | tbcload 1.7 для Tcl 8.4 из `tcl84`, для теста рядом с `tcl86-tbcload` (aZ, 03.12.2026): тот же порт с `TBCLOAD_TCL` 8.4 (`lib/tcl8.4/tbcload1.7`: `libtbcload1.7.so` и его `pkgIndex.tcl`); собран GCC 16 (prog-bench 46906498059: Tcl 8.4.20, на 1,9 % быстрее clang 23 по медиане, во всех 5 раундах); тесты tbcload после сборки |
| `tcl84-tbcload14`<br>`lang/tcl84-tbcload14` | tbcload 1.4 для Tcl 8.4 из `tcl84`, версия TclPro, оставленная открытой (его CVS на SourceForge на 30.10.2006, архив из исходного RPM Fedora EPEL 4), для теста рядом с `tcl84-tbcload` (aZ, 03.12.2026): `lib/tcl8.4/tbcload1.4` (`libtbcload1.4.so` и его `pkgIndex.tcl`), грузится по пути (если стоят оба, `package require tbcload` берёт 1.7); исходник как есть, собран GCC 16; тесты tbcload после сборки |
| `ipmitool`, `mtr`, `trafshow`, `gitup`<br>`sysutils/ipmitool`, `net/mtr` (флейвор nox11), `net/trafshow`, `net/gitup` | утилиты старого сервера aZ: официальные порты с опциями aZ (`mtr` и `trafshow` с IPv6, `mtr` без GTK и JSON) и исправлениями, которых в них нет: `ipmitool` (его `shell` — на readline из azbsd, порте `devel/readline` этого дерева) — CVE-2011-4339 (PID-файл ipmievd доступен на запись всем), переполнение стека в `tsol` `options=no-timeout` в `chassis bootparam` (Debian) и время в отметках `sel get` (апстрим после 1.8.19, как в Ubuntu), `mtr` (setuid root) — CVE-2026-14461 (переполнение буфера при поиске ASN, как в Debian) и без привилегированного порта источника у UDP-проб (апстрим после 0.96) |
| `calc`, `ipcalc`<br>`math/calc`, `net-mgmt/ipcalc` | калькуляторы aZ (20.11.2026): calc 2.17.0.2 от Landon Curt Noll, калькулятор произвольной точности, — официальный порт с FULL (libcalc, libcustcalc, заголовки, файлы ресурсов и cscript) и HELP (файлы справки его `help`), без флейвора tiny, его командная строка — на readline из azbsd (порт `devel/readline` этого дерева); ipcalc 0.51 от Krischan Jodies, калькулятор адресов IPv4 на Perl, — официальный порт как есть ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)) на `perl5` этого дерева |
| `fcgiwrap`<br>`www/fcgiwrap` | fcgiwrap 1.1.1 (30.11.2026; aZ, 02.12.2026), FastCGI-сервер, который запускает CGI-скрипты для nginx (aZ, 20.11.2026): наш порт впереди официального 1.1.0, на libfcgi из `fcgi-devkit` (`www/fcgi` этого дерева, официальный порт как есть), rc-скрипт `fcgiwrap` с профилями — из официального порта; 1.1.1 дочитывает вход запроса до конца, прежде чем принять следующий (тело, которое скрипт не прочитал, на удерживаемом соединении, `fastcgi_keep_conn on`, могло уйти за отдельный запрос), умеет `FCGI_CHDIR`, `-p`, убирает unix-сокет при остановке, и в нём исправлен родитель предзапущенных процессов, крутившийся в обработчике SIGCHLD; наши исправления: CGI-процесс неудачного запроса останавливается (`kill()` с перепутанными аргументами; pull request #44 апстрима, как в Gentoo), адрес сокета обнуляется перед `bind()` (из официального порта) |
| `mrtg`, `p5-snmp_session`, `p5-net-snmp`, `p5-crypt-des`, `p5-digest-sha1`, `p5-digest-hmac`, `p5-crypt-rijndael`<br>`net-mgmt/mrtg`, `net-mgmt/p5-snmp_session`, `net-mgmt/p5-net-snmp`, `security/p5-crypt-des`, `security/p5-digest-sha1`, `security/p5-digest-hmac`, `security/p5-crypt-rijndael` (до 17.12.2026 — `p5-SNMP_Session` и `net-mgmt/p5-SNMP_Session`: [сервер с ImageMagick, GraphicsMagick или p5-SNMP_Session](#сервер-с-imagemagick-graphicsmagick-или-p5-snmp_session)) | графики трафика (aZ, 20.11.2026): MRTG 2.17.10 — официальный порт с выключенными DOCS и EXAMPLES и включённым SNMPV3 (в официальном пакете он выключен; aZ, 16.12.2026: SNMPv3 к bsnmpd, SNMPv2c рядом): `EnableSnmpV3: yes` опрашивает через Net::SNMP 6.0.1 с `SnmpOptions[]` у каждой цели, authPriv HMAC-SHA1 (или HMAC-MD5) и AES-128 — то, что есть у bsnmpd (его DES с OpenSSL 3 базовой системы не работает: тот держит DES в провайдере legacy), `privprotocol=>'aes'` (имени `aescfb128` из документов MRTG Net::SNMP 6.0.1 не знает), на Crypt::DES, Digest::SHA1, Digest::HMAC и Crypt::Rijndael — AES, который Net::SNMP грузит сам и которого нет в зависимостях его официального порта (официальные порты на нашем perl, в нижнем регистре, пакеты FreeBSD с теми же файлами, с заглавными, — в `CONFLICTS_INSTALL`; `p5-net-snmp` — копия официального порта, зависимости которого названы официальными origin; модули XS слинкованы с `-z relro` и `-z now`), и без IPV6 (SNMP по IPv6: IO::Socket::INET6 и Socket6, на серверах aZ не нужен), но `rateup`, который рисует графики, — на libgd и libpng из azbsd (`libgd` и `png` — порты библиотек `graphics/gd` и `graphics/png` этого дерева), и SNMP_Session 1.13 этого дерева (официальный порт как есть), без Pod::Parser и Module::CoreList (Pod::Usage и Module::CoreList — из ядра нашего perl 5.42), с двумя исправлениями апстрима после 2.17.10, как в Debian: CVE-2026-72694 (PID-файл `mrtg --daemon`, который root создавал и отдавал пользователю демона через символическую ссылку) и опции цели RouterUpTime; MRTG опрашивает агентов сам (SNMP_Session, BER и SNMP_util: Perl поверх UDP-сокета), и от `net-snmp` ему ничего не нужно (aZ, 14.12.2026): его агент — bsnmpd базовой системы с `bsnmp-ucd` (`share/snmp/mibs/UCD-SNMP-MIB.txt` для `LoadMIBs`), rc-скрипт `mrtg_daemon` ждёт только `bsnmpd`, без `snmpd`; с нашим исправлением для bsnmpd, который отдаёт `ifSpeed` интерфейса от 2³² бит/с обрезанным до 32 битов, а не 4294967295: `cfgmaker` берёт `ifHighSpeed` от 4295 Мбит/с, что бы ни говорил `ifSpeed` (10 Гбит/с: MaxBytes 1250000000, а не 176258176, выше которого mrtg отбрасывает значения); PID-файл демона, по которому его находит rc-скрипт, сохраняется: скрипт удаления пакета больше не стирает `/var/run/mrtg` при обновлении (pkg запускает его там с `PKG_UPGRADE=true`: демон терял PID-файл, и `restart` запускал рядом второй), rc-скрипт перед запуском останавливает демон своего PID-файла, который его потерял, и наше исправление MRTG: дочерние процессы `Forks` при выходе удаляли PID-файл демона (oetiker/mrtg, issue 113), а демон, запустивший себя заново после ошибки, принимал свой же PID за другую копию и завершался; ещё два исправления апстрима после 2.17.10: прототипы функций `rateup`, которых требует C23 (как их несёт Gentoo), и описания портов Cisco NX-OS 10.x в `cfgmaker`; и страница-указатель `indexmaker` в HTML5 (наша), как страницы `mrtg` с 2.17.7, а в самих этих страницах (наше): UTF-8, который они объявляют, для 24 переводов в старых кодировках (`russian`, `russian1251`, `ukrainian`, `polish`, `czech` …: их буквы с 2.17.7 были битыми), `lang` по `Language`, строка `avgpeak` в таблице из 4 столбцов; в обеих — значок MRTG в самой странице (PNG и SVG его пикселей) и подвал одной строкой (MRTG, его авторы, копирайт пакета) без логотипа MRTG: страница грузит только свои графики; и версия RRDtool (наше): `$RRDs::VERSION` RRDtool 1.10 и новее (1.11.0: 1.011000) как число выходил меньше 1.2, и `mrtg` принимал его за RRDtool старше 1.2 (`RRDs::update`, `info` и `fetch` на каждое обновление, а не `updatev`; `RRDCached` не использовался); и `mrtg-hostcfg` (наш): файл хоста `mrtg.<имя>.cfg` по ответам его `bsnmpd`, каждый OID по имени (трафик каждого интерфейса с публичным IPv4, `MaxBytes` по его `ifHighSpeed`; средняя загрузка, каждый диск, каждый процессор, соединения TCP, процессы, память и своп), по умолчанию — пробный прогон с диффом, `--write` добавляет в `mrtg.cfg` его `Include` и единственную строку `LoadMIBs`; хост по SNMPv2c или, с `--v3`, по SNMPv3 (его пользователь, ключи его паролей, локализованные к engine агента, в `SnmpOptions[]` — не пароли, и `EnableSnmpV3: yes` в `mrtg.cfg`), каждый хост — как задан |
| `arcconf`<br>`sysutils/arcconf` | arcconf 5.12.00 build 28542 Microchip (RAID Adaptec) — бинарник его архива для FreeBSD 15 с periodic-скриптом официального порта; `libstdc++.so.6` — из `gcc16-libs`, а не весь `lang/gcc14`; архив нельзя скачивать автоматически и зеркалировать: сборка берёт его из закрытого репозитория aZ, пакет раздавать можно |
| `fcron`<br>`sysutils/fcron` | fcron 3.4.1, новее официального 3.2.1 (aZ, 16.11.2026): официальный порт на 3.4.1, без документации и примеров |
| `acme.sh`, `iperf3`, `socat`<br>`security/acme.sh`, `benchmarks/iperf3`, `net/socat` | официальные порты ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk); aZ, 08.12.2026): acme.sh 3.1.8, клиент ACME на shell, от пользователя `acme` (его каталог `/var/db/acme/.acme.sh`, его `account.conf` — его собственный: acme.sh пишет его сам), с хуками (`dnsapi/` с `dns_nsupdate.sh`, `deploy/`, `notify/`: EXAMPLES), curl из `curl` и `socat` из `socat` (STANDALONE: сервер HTTP-01 у `--standalone`; `--alpn` запускает `openssl s_server`), обновляется только через pkg (ACME_PACKAGED: `acme.sh --upgrade` отказывает), с нашими умолчаниями: ключи доменов ec-256 (ECDSA P-256, как у сертификатов Cloudflare; в 3.1.8 — ec-384), при продлении те же, CA новых сертификатов — Let's Encrypt (`account.conf.sample`; в 3.1.8 — ZeroSSL), без `--dnssleep` — без ожидания и без проверок TXT dns-01 через публичный DNS (`DEFAULT_DNS_SLEEP`, 0); iperf3 3.22.1, пропускная способность TCP, UDP и SCTP, с OpenSSL из `openssl` (проверка пользователей сервера), встроенный cJSON поднят до 1.7.19 (его 64-битные счётчики сохранены) и наш скрипт rc.d `iperf3`: сервер под daemon(8) от своего пользователя `iperf3` (uid и gid 847; никогда не root), перезапуск при выходе, журнал в `/var/log/iperf3.log`; socat 1.8.1.3 с OpenSSL из `openssl`, его скрипт rc.d `socat` — как в официальном порту |
| `jq`<br>`textproc/jq` | jq 1.8.2, JSON-процессор командной строки (aZ, 19.12.2026): официальный порт как есть ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), его регулярные выражения — на `oniguruma` этого дерева (`libonig.so.5`, динамически), числа — decNumber самого jq (цифры числа из входных данных сохраняются как есть), без страницы man; в 1.8.2 закрыты 16 CVE 2026 года (переполнения стека и кучи на глубоких путях, проверках вхождения, равенства и сравнения, слиянии объектов, NUL в разборе JSON…); jq раннеров этого дерева |
| `nagios-check_bsnmp`<br>`net-mgmt/nagios-check_bsnmp` | Плагины Nagios на `bsnmpget` базовой системы FreeBSD, наши (aZ, 15.12.2026: Nagios на bsnmp базовой системы; 16.12.2026: плагины, положенные на сервер Nagios руками, — портами), у каждого имя, ключи, пороги, строка статуса, данные производительности и коды выхода плагина, который он заменяет, — его команды остаются как есть: `check_bsnmp` вместо `check_snmp` из nagios-plugins (`snmpget` из net-snmp; `-H`, `-o`, `-C`, `-w`, `-c`, `-u`, `-l`, `-P` 1 или 2c, `-t`, `-p`; OID числом или по именам из файлов `.def` для `bsnmpget`), `check_snmp_mem.pl` вместо `check_snmp_mem.pl` 1.5 от Manubulon (Perl, Net::SNMP; память и своп из UCD-SNMP-MIB модуля `bsnmp-ucd`), `check_iftraffic64` вместо `check_iftraffic64` (`check_iftraffic.pl`; трафик интерфейса с прошлой проверки), `check_bandwidth3` вместо `check_bandwidth3` 3.0.0rc2 и `check_freebsd_version.sh` (версия FreeBSD из `sysDescr.0`); три бывших на Perl — по SNMPv2c и SNMPv3 (MD5 или SHA, AES); скрипты `/bin/sh` и awk, без ELF |
| `nagios4`, `nagios-plugins`, `fping`<br>`net-mgmt/nagios4`, `net-mgmt/nagios-plugins`, `net/fping` | Nagios (aZ, 16.12.2026: наши порты Nagios и их зависимостей): Nagios Core 4.5.15, раньше официального дерева сборок (4.5.14), ради исправлений его CGI в 4.5.15 (переполнение кучи при экранировании в JSON неверного многобайтового ввода, чтение за границей и проверки прав в JSON CGI, энтропия куки CSRF), официальный порт с его опциями по умолчанию (плагины `nagios-plugins`), на `libltdl` (загрузчик модулей его брокера событий), `libgd`, `png` и `mozjpeg` наших портов библиотек; без PHP (aZ, 16.12.2026: его страницы PHP не используются): нет `index.php`, `side.php`, `main.php` и `includes/`, нет зависимости от PHP, веб-интерфейс — его CGI (`/usr/local/www/nagios/cgi-bin/*.cgi`, вход — `tac.cgi` или `status.cgi`) с их картинками, стилями, скриптами и страницами HTML; пути и пользователь `nagios` — официального порта. Плагины 2.5, новее официального дерева сборок (2.4.4; aZ, 16.12.2026: 2.5), — официальный порт на 2.5 с его патчами, сверенными на ней, с опциями Nagios aZ, кроме SNMP: `check_dig` и `check_dns` на `dig` и `nslookup` из `bind-tools`, `check_fping` на `fping` (5.5, официальный порт как есть, setuid root), `check_mysql` и `check_mysql_query` на клиенте `mariadb1011-client`, IPv6, extra-opts; без NLS, `check_snmp` и `check_hpjd` (net-snmp: SNMP — на `bsnmpget` базовой системы, `nagios-check_bsnmp`); исправления апстрима после 2.4.4, среди них `check_dns -q CNAME`, который писал байт за свой буфер и падал с `_FORTIFY_SOURCE=2` наших сборок, и `check_http`, который падал при ошибке SSL |
| `nagios-check_postgres`<br>`net-mgmt/nagios-check_postgres` | check_postgres 2.26.0, последний выпуск апстрима, — плагин Nagios, который проверяет PostgreSQL через `psql` (aZ, 12.12.2026: официальных пакетов на его серверах нет; его ссылка `check_postgres_connection` — вместо официального пакета): официальный порт с его опциями (`NAGIOS`: 58 ссылок `libexec/nagios/check_postgres_<действие>` на `bin/check_postgres.pl`), на `psql` из `postgresql18-client` нашего дерева (скрипт не линкует `libpq`, он запускает `psql`) и на perl из `perl5` по пути (`#!/usr/local/bin/perl`, а не `#!/usr/bin/env perl` апстрима: `/etc/rc` даёт демонам `PATH` без `/usr/local/bin`); патч официального порта (`$PGBINDIR`: `psql` по пути) записан заново на строках 2.26.0; без ELF; без TLS (у `postgresql18-client` нет OpenSSL) |
| `ca_root_nss`, `cpu-microcode-intel`, `cpu-microcode-rc`, `rclone`, `fusefs-libs`, `fusefs-sshfs`, `fusefs-libs3`, `libtlsrpt`<br>их официальные origin | официальные порты как есть ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)): корневые сертификаты Mozilla (NSS 3.134: официальный порт freebsd-ports b64078572ff3, после закреплённого коммита, скопирован в это дерево как есть, пока пин не сдвинется дальше него; aZ, 19.11.2026), микрокод процессоров Intel с RC и SPLIT (скрипт rc.d `cpu-microcode-rc` и разделённые файлы), rclone с `rclone mount` (libfuse 2 из `fusefs-libs`, с исправлением libfuse #571 для `-o remember`), sshfs 3.7.7 (libfuse 3 из `fusefs-libs3`, GLib из `glib`; с двумя исправлениями master после 3.7.7: скобочные IPv6-источники, цели readlink длиннее буфера FUSE), библиотека TLSRPT для `postfix` |
| `cpu-microcode-amd`<br>`sysutils/cpu-microcode-amd` | микрокод процессоров AMD: официальный порт с опциями `cpu-microcode-intel`, RC (скрипт rc.d из `cpu-microcode-rc`) и SPLIT (файлы семейств в `share/cpucontrol`), обе включены; `/boot/firmware/amd-ucode.bin` всегда; 260926, то есть 20260926 апстрима (linux-firmware 9b858e5bb58d: новый `microcode_amd_fam1ah.bin`), новее официального 20251202 |
| `phpXY`<br>`lang/phpXY` | ядро PHP X.Y (`XY`: 56, 74, 81, 82, 83, 84): CLI, phpize |
| `apache24-phpXY`<br>`www/apache24-phpXY` | модуль Apache `libphpXY.so` (до 07.12.2026 его каталог — `www/mod_phpXY`) |
| `phpXY-fpm`<br>`www/phpXY-fpm` | FastCGI Process Manager `sbin/phpXY-fpm` с rc.d-скриптом `phpXY_fpm` (aZ, 21.11.2026: php-cgi и php-fpm — отдельными пакетами) |
| `phpXY-cgi`<br>`www/phpXY-cgi` | CGI `bin/phpXY-cgi` (для suexec и mod_fastcgi Apache) |
| `phpXY-<модуль>`<br>`<категория>/phpXY-<модуль>` | по пакету на модуль (`php84-gd`: `graphics/php84-gd`): модули официальных портов коммита версии и PECL, без «pecl»: `phpXY-redis`, `phpXY-igbinary`, `phpXY-memcached`, `phpXY-memcache`, `phpXY-imagick`, `phpXY-gmagick`, `phpXY-mcrypt` (у 5.6 — mcrypt самого PHP), `phpXY-ssh2`, `phpXY-gearman` (libgearman из `libgearman`), с 7.4 — `phpXY-swoole`, `phpXY-openswoole` (кроме 8.6: у апстрима их для неё пока нет) и `phpXY-excimer` (каждое — из архива своего релиза на GitHub: `Makefile.pecl`, `distinfo` и `files/` его порта, их берут и его варианты); OPcache — тоже модуль до 8.4 (`phpXY-opcache`; 8.5 и 8.6 встраивают его в ядро), json — до 7.4 (`php74-json`), mysqlnd тоже (`phpXY-mysqlnd`: на нём модули баз данных); `php86-mbstring` — без mbregex (`mb_ereg*()`): 8.6 объявил его устаревшим, его Oniguruma больше не сопровождается (у официального `lang/php86` так же). У 7.4 — 72, у 8.1 — 70, у 8.2–8.4 — 69, у 8.5 — 68, у 8.6 — 65, у 5.6 — 67 (с вариантами, ниже); список одной версии: `pkg search -r azbsd '^php84-'` |
| `phpXY-ioncube`<br>`devel/phpXY-ioncube` | ionCube Loader 15.5.1 для PHP X.Y (с 56 по 85; для 8.6 у ionCube загрузчика пока нет): бинарник ionCube для FreeBSD как есть (`ioncube_loaders_fre_11_x86-64_15.5.1.tar.gz`, собран на FreeBSD 11 — ядру нужен `COMPAT_FREEBSD11`), `lib/php/<API>/ioncube_loader.so`, грузится первым из `etc/phpXY/conf.d/ext-05-ioncube.ini` (раньше `ext-10-opcache.ini`), лицензия ionCube — в `share/licenses/phpXY-ioncube/`; так же его ставят FreeBSD `devel/ioncube`, Remi `php-ioncube-loader` и Arch `php-ioncube_loader` |

- openssl в двух видах, один из двух: `phpXY-openssl` и `phpXY-openssl-legacy` (с
  legacy-провайдером OpenSSL: RC4, Blowfish, DES, CAST5, MD4).
- ftp, mysqlnd, swoole и openswoole без OpenSSL, и у каждого вариант с OpenSSL из `openssl`,
  один из двух на модуль (aZ, 10.11.2026): `phpXY-ftp-openssl` (FTP через SSL),
  `phpXY-mysqlnd-openssl`, `phpXY-swoole-openssl`, `phpXY-openswoole-openssl`.
  `phpXY-mysqlnd` делает TLS к серверу через модуль openssl, когда сайт его просит, и
  без входа caching_sha2_password и sha256_password (MySQL 8 и новее; у MariaDB их нет):
  они есть в `phpXY-mysqlnd-openssl`. Модули на mysqlnd идут с одним из двух:
  `phpXY-mysqli-openssl`, `phpXY-pdo_mysql-openssl` (у 5.6 ещё `php56-mysql-openssl`),
  `phpXY-openswoole-openssl` и `php74-swoole-openssl` — с `phpXY-mysqlnd-openssl`.
  Swoole 6.1 и 6.3 (8.1–8.5) mysqlnd не нужен (aZ, 11.11.2026: его опция только делала
  mysqlnd обязательным модулем, хуки mysqli и PDO MySQL работают и без неё), они идут с
  любым из двух; swoole 6.3 (8.2–8.5) без OpenSSL не собирается, поэтому `phpXY-swoole`
  с ним, а `phpXY-swoole-openssl` нет.
- redis четырьмя пакетами, один из четырёх (aZ, 11.11.2026; файлы одни и те же):
  `phpXY-redis` без сжатия, `phpXY-redis-lz4`, `phpXY-redis-zstd` и
  `phpXY-redis-lz4-zstd` с lz4 из `liblz4` и zstd из `zstd` (`Redis::OPT_COMPRESSION` сайта; у 5.6 только
  `php56-redis`: phpredis 4.3.0 не умеет ни того, ни другого). Все — с igbinary и
  сессиями в Redis.
- gd у 5.6 ещё и `php56-gd-t1lib`, один из двух (aZ, 11.11.2026): с T1lib — шрифтами
  PostScript Type 1 у `imagepsloadfont()` и `imagepstext()` (из PHP 7.0 убраны), на libt1
  нашего `devel/t1lib`: официальный порт без X11 с исправлениями уязвимостей t1lib 5.1.2,
  которых в нём нет, как их несёт Gentoo (CVE-2010-2642, CVE-2011-0433, CVE-2011-5244,
  CVE-2011-0764, CVE-2011-1552, CVE-2011-1553, CVE-2011-1554).
- `phpXY-swoole` и `phpXY-openswoole` ставятся оба; ini у openswoole выключен (у них
  одни и те же классы), его сообщение пакета говорит, как переключить.
- `phpXY-imagick7` (или `phpXY-imagick6`) и `phpXY-gmagick` ставятся оба и оба включены в одном PHP
  (08.12.2026: наш GraphicsMagick экспортирует все имена с префиксом Gm, ни одного имени ImageMagick, imagick
  больше не отказывается грузиться после gmagick, а тесты phpt каждого модуля дают те же результаты и с другим
  модулем, в любом порядке); при установке gmagick создаётся и CLI-профиль gmagick
  (`/usr/local/etc/php74-gmagick`: gmagick включён, imagick выключен; `php74-profile gmagick script.php`) для
  скриптов, что запускаются с ним; при удалении пакета профиль остаётся.
- Не собираются: модули, которым нужна библиотека портов (enchant, imap, ldap, odbc,
  pdf, pdo_dblib, pdo_firebird, pdo_odbc, pdo_pgsql, pgsql, pspell, snmp).
- Особая сборка (статический PHP, опции конкретного сервера) — не порт здесь: её делает
  `azbsd-ports.sh` из [azsupport/php-src](https://github.com/azsupport/php-src).

## Порты

- **Порты библиотек** (aZ, 26.11.2026: каждая библиотека — свой порт; 14.12.2026: в origin
  официальных портов, под именами их пакетов, в `/usr/local`): 42 из [Пакетов](#пакеты)
  (`textproc/libxml2` — пакет `libxml2`; `devel/icu` — `icu` ...), каждый — разделяемая
  библиотека официального порта своего origin, на его месте на сервере и в сборках этого
  дерева (с его эпохой: `graphics/gd`, `devel/icu`, `security/libssh2`, `databases/sqlite3`),
  с которой линкуются наши пакеты: наши порты линкуются с разделяемыми библиотеками друг
  друга, без статических и встроенных копий того, что есть в другом нашем порту (aZ,
  10.11.2026). В нём то из библиотеки, что берут наши пакеты, а не весь официальный пакет
  (aZ, 14.12.2026: без libasprintf, libgmpxx, libturbojpeg; официальные пакеты ему не мерило).
  Собирается из своего официального порта закреплённого коммита (или релиза своей строки take)
  скриптом [`tools/azbsd-build.sh`](tools/azbsd-build.sh) `--lib <библиотека>` по своим строкам
  [`azbsd/azbsd/files/deps.conf`](azbsd/azbsd/files/deps.conf) (`lib`, `take` и `needs` — нужные ей
  библиотеки, её зависимости для сборки и работы); его Makefile пишется из этих строк скриптом
  [`tools/azbsd-lib-ports.sh`](tools/azbsd-lib-ports.sh) (`--write`; его `--check` запускает
  [`tools/check-tree.sh`](tools/check-tree.sh)), и сборка останавливается, если они расходятся;
  остальное — [`azbsd/azbsd/Makefile.lib`](azbsd/azbsd/Makefile.lib). Собирается для
  `/usr/local`, где стоят пакеты нужных ей библиотек, ставится в stage своего рабочего каталога
  (`DESTDIR`, ничего в `/usr/local` машины) и пакует то, что туда записала: библиотеку (по
  подсказкам ldconfig, без run path), её заголовки, `.pc` (`libdata/pkgconfig`) и `*-config`,
  её манифест (`share/azbsd/interface/<библиотека>.txt`), её лицензии
  (`share/licenses/<пакет>/`) и `share/azbsd/versions/<библиотека>.txt`. До 14.12.2026 —
  порты `azbsd/<библиотека>`, пакеты `azbsd-<библиотека>` в `/usr/local/azbsd` с run path
  `/usr/local/azbsd/lib`. Для работы зависит от `azbsd/services`; libssh2, libzip и libevent —
  от `security/openssl` (`USES=ssl`), libzip ещё от `archivers/zstd`.
- **`azbsd/services`**: пакет `azbsd-services`, триггер служб
  (`share/pkg/triggers/azbsd-services.ucl`, [`Mk/bsd.overlay.mk`](Mk/bsd.overlay.mk)), от
  которого для работы зависит порт каждой библиотеки. Порты, которые линкуются с библиотекой,
  берут её `.pc` из `/usr/local/libdata/pkgconfig` через pkgconf портов, как официальные порты
  (до 14.12.2026 — скрипт в рабочем каталоге порта, `Mk/azbsd-pkg-config.mk`).
- **`azbsd/azbsd`**: пакет `azbsd`, статическое дерево `/usr/local/azbsd/static` (статические,
  position independent: библиотеки `deps.conf` вида static, и встроенный curl) для
  статических сборок PHP из `azbsd-ports.sh` azsupport/php-src: заморожен (aZ, 14.12.2026:
  пока, чтобы не тратить на него ресурсы), его Makefile —
  [`azbsd/azbsd/Makefile.frozen`](azbsd/azbsd/Makefile.frozen), так что он не собирается и не
  публикуется, и ни один порт от него не зависит. Его конфиги остаются на месте — по ним
  собираются порты библиотек и `ftp/curl`: [`files/deps.conf`](azbsd/azbsd/files/deps.conf),
  `files/deps/`, `files/curl.conf`, `files/curl-deps.conf` и `files/curl/` (последние три — как в
  azsupport/php-src, `tools/curl-sync-check.sh`); `Makefile.common` и `Makefile.lib` рядом —
  портов библиотек.
- **`x11-fonts/fontconfig`** (aZ, 26.11.2026): пакет `fontconfig` вместо официального, с его
  именем и файлами в `/usr/local`: официальный порт как есть (2.18.4,
  [`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), на expat и FreeType из
  azbsd (`textproc/expat2`, `print/freetype2`); его интерфейс считается как у порта
  библиотеки (в его манифесте строка `prefix /usr/local`, как у них). Статический fontconfig
  был в статическом дереве, замороженном с 14.12.2026.
- **`ftp/curl`**: пакет `curl` вместо официального: `bin/curl` и `lib/libcurl.so.4`
  (наружу только `curl_*`) — libcurl всех пакетов (модуль curl PHP, git: libcurl одна,
  aZ 10.11.2026), опции официального порта, кроме NTLM (его убрал curl 8.24.0), против
  разделяемых библиотек azbsd
  ([`tools/curl-build.sh`](tools/curl-build.sh)). Сборка и работа: `libidn2`, `libpsl`,
  `libssh2`, `libnghttp2`, `brotli`, `zstd`, `openssl`.
- **`ftp/curl-impersonate`** (aZ, 16.11.2026): curl-impersonate 2.4.2 от lexiforest вместо
  официального порта, сборка из исходников, программа и библиотека:
  `bin/curl-impersonate`, 49 обёрток `curl_<браузер>` (POSIX sh, без bash),
  `lib/libcurl-impersonate.so.4` (программа связана с ней) с заголовками в
  `include/curl-impersonate`, `curl-impersonate-config` и её `.pc`: раскладка
  официального порта, чтобы `ftp/py-curl-cffi` (ниже) собирался на ней. c-ares,
  brotli, zstd, libidn2 (IDN) и libpsl (PSL; aZ, 16.11.2026: как в `ftp/curl`) из azbsd и
  zlib базы — разделяемые; библиотека — curl 8.23.0 с патчем
  апстрима, и только в ней, статически, со скрытыми символами: BoringSSL с патчем
  апстрима, nghttp2 1.63.0 (в 1.65 убраны приоритеты, которые шлёт HTTP/2 браузеров),
  nghttp3 1.15.0 и ngtcp2 1.20.0 с патчами апстрима (HTTP/3 браузеров); исправления
  CVE-2026-27135 (nghttp2), CVE-2026-40170 (ngtcp2), conncache из `ftp/curl` и исправления
  curl 8.24.0 для CVE-2026-111480, 111481, 111950, 111951, 111954, 125700 и 125701; без
  статических библиотек; сертификаты CA базы. Сборка и работа: `c-ares`, `libidn2`,
  `libpsl`, `brotli`, `zstd`.
- **`ftp/py-curl-cffi`** (aZ, 16.11.2026): пакет `py312-curl-cffi` нашего `python312`,
  официальный порт как есть ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)): curl_cffi 0.17.0,
  его расширение — на `libcurl-impersonate.so` из `ftp/curl-impersonate` (ничего не
  скачивает), для `yt-dlp --impersonate` (yt-dlp 2026.10.26 берёт curl_cffi от 0.10.x до
  0.17.x); `py312-cffi` и `py312-certifi` — наши (aZ, 26.11.2026). Сборка и работа:
  `curl-impersonate`, `python312`, `py312-cffi`.
- **`multimedia/ffmpeg`**: пакет `ffmpeg` вместо официального: `bin/ffmpeg` и
  `bin/ffprobe` (библиотеки FFmpeg внутри них), только с тем, что нужно видеосайтам
  ([`multimedia/ffmpeg/files/ffmpeg.conf`](multimedia/ffmpeg/files/ffmpeg.conf)),
  линкуются с x264, dav1d, SVT-AV1 (запись AV1 и AVIF, aZ 11.11.2026) и libwebp из azbsd.
  FFmpeg 9.1 раньше его порта (строка take в `ffmpeg.conf`; aZ, 22.11.2026: выпуск той же
  старшей ветки берём, когда в нём есть исправления безопасности): в нём исправления,
  которые патчи 9.0.2 здесь брали из release/9.0 и master (среди них CVE 2026 года,
  которые достают до собранного здесь), и исправления master по 19.11.2026; поверх —
  исправления кодера AAC из master
  ([`files/ffmpeg/fix-aacenc-*.patch`](multimedia/ffmpeg/files/ffmpeg), в каждом — коммит
  апстрима, что и зачем: восстановление коэффициентов раскладки 5.1, допустимая цепочка
  масштабных множителей кодера NMR, который в 9.1 по умолчанию, ограниченное число
  повторных кодирований кадра, который не помещается, вместо бесконечного).
  Сборка и работа: `libx264`, `dav1d`, `svt-av1`, `webp`, `mozjpeg`.
- **`graphics/libimagemagick6`** и **`graphics/libimagemagick7`** (aZ, 14.11.2026):
  библиотеки ImageMagick 6 и 7 отдельными пакетами, чтобы модулю imagick PHP не нужны были
  программы: `libMagickCore-6`, `libMagickWand-6` и `libMagickCore-7.so`,
  `libMagickWand-7.so` в `/usr/local/lib`, их заголовки, `.pc` и `MagickWand-config`
  (у ImageMagick 7 в `/usr/local/bin`, у ImageMagick 6 в
  `/usr/local/libexec/ImageMagick-6/bin`: имена те же), `etc/ImageMagick-6` и
  `etc/ImageMagick-7` с нашей policy, которую читают библиотеки (до 14.12.2026 — в
  `/usr/local/azbsd`, у ImageMagick 7 ещё статические библиотеки для статического imagick
  замороженного статического дерева). Только JPEG, PNG, WebP, GIF, HEIC и AVIF; ImageMagick 6 с
  исправлением, которое несёт OpenBSD, для картинки с испорченным профилем EXIF или
  8BIM: 6.9.13-60 её вовсе не записывал
  ([`files/imagemagick6-write-profiles.patch`](graphics/imagemagick6/files/imagemagick6-write-profiles.patch),
  issue 427 ImageMagick6). JPEG с точным DCT mozjpeg при любом качестве, где ImageMagick
  до `-quality 90` берёт быстрый: при том же качестве примерно на 1% меньше при 80 и на 9% при 90
  (aZ, 25.11.2026;
  [`imagemagick7/files/imagemagick7-jpeg-accurate-dct.patch`](graphics/imagemagick7/files/imagemagick7-jpeg-accurate-dct.patch),
  [`imagemagick6/files/imagemagick6-jpeg-accurate-dct.patch`](graphics/imagemagick6/files/imagemagick6-jpeg-accurate-dct.patch));
  `-define jpeg:dct-method=ifast` по-прежнему берёт быстрый. Сборка и работа: `freetype2`,
  `lcms2`, `libheif`, `mozjpeg`, `png`, `webp`, `fontconfig`.
- **`graphics/imagemagick6`**, **`graphics/imagemagick7`** и
  **`graphics/imagemagick67`** (aZ, 14.11.2026; до 17.12.2026 — `graphics/ImageMagick6`,
  `ImageMagick7` и `ImageMagick67`): программы, друг с другом они
  конфликтуют: в `imagemagick6` — `bin/convert`, `identify`, `mogrify`, `composite` и
  остальные программы ImageMagick 6, в `imagemagick7` — `bin/magick` и обычные имена
  ссылками на него, в `imagemagick67` — оба, ImageMagick 6 с 6 на конце (`convert6`,
  `identify6`, ...); каждый зависит от библиотек своего ImageMagick (`imagemagick67` — от
  обеих). Модули `phpXY-imagick7` и `phpXY-imagick6` (одинаковый `imagick.so`, поэтому
  тоже конфликтуют) зависят от `libimagemagick7` и `libimagemagick6`. Сборка и работа: библиотеки
  своего ImageMagick, как у `libimagemagick6` и `libimagemagick7`.
- **`graphics/graphicsmagick`**: пакет `graphicsmagick` (до 17.12.2026 — `GraphicsMagick` из
  `graphics/GraphicsMagick`) вместо официального: `bin/gm`,
  собран как наш ImageMagick, только JPEG, PNG, WebP, GIF, BMP, HEIC и AVIF; файла
  политики у него нет — её заменяют зарегистрированные кодеки и пустой `delegates.mgk`
  (`files/graphicsmagick.conf`). `gm` линкуется с его разделяемыми `libGraphicsMagick` и
  `libGraphicsMagickWand` (префикс символов `Gm`) в `/usr/local`, с
  `GraphicsMagick-config`, с ними же линкуется gmagick в PHP
  (`--with-gmagick=/usr/local`; до 14.12.2026 — в `/usr/local/azbsd`, со статическими
  библиотеками для замороженного статического дерева). Сборка и работа: `freetype2`,
  `lcms2`, `libheif`, `libzip`, `mozjpeg`, `png`, `webp`.
- **`misc/mc`**: пакет `mc` вместо официального: Midnight Commander с редактором,
  subshell, кодировками и SFTP, без X11, переводов и Aspell
  ([`misc/mc/files/mc.conf`](misc/mc/files/mc.conf): что и почему), собирает его
  [`tools/mc-build.sh`](tools/mc-build.sh) на разделяемых GLib из `devel/glib20`,
  libssh2 и S-Lang из azbsd (экранная библиотека — умолчание mc вместо ncurses базы; aZ,
  20.11.2026), с исправлениями `files/*.patch` (из upstream после 4.8.33, из Gentoo,
  Debian, NetBSD и Alpine и два наших: в каждом патче — откуда, что и зачем; проверяет
  `tools/mc-test.sh` — то, что видно в терминале script(1)). В
  subshell на tcsh в истории (стрелка вверх, `history`, `~/.history`) остаётся то, что
  набрано там или в командной строке mc, и нет строк самого mc: cd вслед за панелью идёт
  по клавише, привязанной через `bindkey -c`; каталоги остаются в истории самого mc
  (Alt-Shift-H, Alt-Y, Alt-U). Копирование (F5, F6 между каталогами) клонирует блоки,
  где файловая система умеет
  (клонирование файлов upstream из #5082, [`files/copy-clone-1.patch`](misc/mc/files/copy-clone-1.patch)
  и его исправление `copy-clone-2-reget.patch`; mc-build.sh делает autoreconf для его
  `configure.ac`, проверяет `HAVE_COPY_FILE_RANGE` и `HAVE_FILE_CLONING_BY_RANGE` и запускает
  его unit-тест): на FreeBSD через `copy_file_range(2)` с `COPY_FILE_RANGE_CLONE`, что ZFS
  делает клонированием блоков при `vfs.zfs.bclone_enabled`=1 (по умолчанию в FreeBSD 15.x):
  копия не занимает нового места и времени, блоки общие, пока один из двух файлов их не
  изменит; в остальных случаях (другой пул или файловая система, UFS, клонирование
  выключено) mc копирует как раньше. Выключить: Options, Configuration, «Use COW file
  cloning» или `file_cloning=false` в `~/.config/mc/ini`.
  zip, jar, 7z, rar и образы ISO открываются как
  каталог через [`files/ubsdtar`](misc/mc/files/ubsdtar) на `tar` базовой системы
  (libarchive), без Perl, 7-Zip и unrar (файл из зашифрованного zip сразу даёт ошибку:
  `tar` спрашивал пароль на терминале, и mc ждал); Perl, zip и GNU diff, если поставлены,
  дают своё (запись в zip, хелперы deb и rpm, `mcdiff`).
- У этих семи: версия официального порта на закреплённом коммите (или из строки take
  его conf) со штампом сборки как `PORTREVISION`; все distfile — в фазе fetch; тесты после
  установки: `tools/ffmpeg-test.sh`,
  `imagemagick-test.sh`, `curl-test.sh`,
  `azbsd-test.sh`, `mc-test.sh`.
- **`devel/pcre2`** и **`devel/pcre`**: официальные порты
  ([`Mk/azbsd-official.mk`](Mk/azbsd-official.mk)), PCRE2 10.49 и PCRE 8.45 (его последний
  релиз): PCRE для PHP (7.4–8.6 `--with-external-pcre`, 5.6 `--with-pcre-regex`), Apache,
  git, wget, mc (GLib) и MariaDB, потом и nginx (aZ, 10.11.2026). С исправлением у каждого,
  которого нет в выпусках (в `EXTRA_PATCHES`, не в хэше зависящих портов: исправление
  внутри разделяемой библиотеки, как у azbsd): у PCRE2 обратный проход `pcre2_dfa_match()` и
  `\X` в JIT ограничен проверенной частью строки UTF (GHSA-9qww-pwc4-77qq, патчи SUSE,
  [`files/patch-GHSA-9qww-pwc4-77qq`](devel/pcre2/files/patch-GHSA-9qww-pwc4-77qq)), у PCRE
  таблица имён скомпилированного шаблона инициализируется (Fedora,
  [`files/patch-name-table`](devel/pcre/files/patch-name-table)).
- **`devel/git`**: git без Perl (send-email, svn, скрипты cvs), Python, Tcl/Tk, gettext,
  expat (`git http-push`), man-страниц, пользователя и скрипта rc.d git daemon; HTTPS через
  наш `curl`, PCRE2 (`git grep -P`) из `pcre2`, iconv из libc.
- **`www/apache24`** и **`www/mod_maxminddb`**: Apache 2.4.72 только с prefork (модулем)
  и модулями серверов (и cgi, env, headers; всё остальное выключено), без SSL, APR и APR-util из azbsd
  (разделяемые: те же, что у mod_php), PCRE2 из `pcre2`; mod_maxminddb с libmaxminddb из azbsd.
- **`databases/memcached`** и **`databases/memcached-openssl`**: memcached без TLS, SASL,
  DTrace и документации, libevent из azbsd; вариант с TLS на OpenSSL из `openssl`; ставится один из
  двух.
- **`devel/gearmand`** и **`devel/gearmand-openssl`** (aZ, 16.11.2026): Gearman 2.2.0 от
  18.10.2026 — сервер очереди задач gearmand, клиентская библиотека libgearman (её берут
  модули `phpXY-gearman`), утилиты gearman и gearadmin. В дереве FreeBSD его больше нет
  (`devel/gearmand-devel` удалён 20.04.2021, `devel/gearmand`, там 1.0.6 2013 года, —
  04.04.2024): порт этого дерева по последнему официальному. С исправлениями master после
  2.2.0 (фоновые задачи без unique ID терялись в постоянной очереди, клиент зависал на одном
  соединении или слал без TLS, сервер не останавливался, деление на ноль в gearman);
  постоянная очередь — в SQLite (libsqlite3 из azbsd; без MySQL, PostgreSQL, Redis, memcached,
  Tokyo Cabinet); libevent из azbsd; Boost.Program_options и libuuid официальных портов
  вкомпонованы при сборке; `gearmand-openssl` — с TLS на OpenSSL из `openssl`; ставится один из
  двух. Скрипт rc.d: на 127.0.0.1:4730, очередь в `/var/db/gearmand/gearmand.sqlite`
  (`gearmand_listen`, `gearmand_port`, `gearmand_queue`; TLS — через `gearmand_flags`).
- **`textproc/manticore14`** и **`textproc/manticore32`** (aZ, 16.11.2026; линия 32 вместо 31 с
  20.11.2026): Manticore Search 14.7.6 от 29.11.2025 (последний выпуск линии 14) и 32.2.25 от
  18.12.2026 (старые линии апстрим не исправляет), ставится один из двух; в дереве FreeBSD порта нет (только `textproc/sphinxsearch`). searchd, indexer,
  indextool, spelldump, wordbreaker, index_converter; Galera (репликация: `CREATE CLUSTER`),
  её модуль в `share/manticore/modules` (исправлена под Boost 1.89+); ICU из azbsd; OpenSSL из `openssl`
  (разделяемый, а не статический, как у апстрима); Boost.Context и Boost.Filesystem
  официальных портов вкомпилированы при сборке; zstd из `zstd` и expat из azbsd, libcurl нашего `ftp/curl`
  и клиент MariaDB загружаются при использовании (dlopen, как у апстрима); xxHash из azbsd (его
  заголовок); RE2, libstemmer (Snowball 3.0.3), cctz, CRoaring, uni-algo, nlohmann/json и
  cppjieba вкомпилированы из distfiles (cmake ничего не скачивает). Конфиг `/usr/local/etc/manticore.conf` (путь программ по
  умолчанию), его образец — RT-режим на 127.0.0.1 (9312, 9306 MySQL, 9308 HTTP), данные
  `/var/db/manticore`, пользователь `manticore`; часовые пояса: `share/manticore/tzdata` —
  ссылка на `/usr/share/zoneinfo`. Скрипт rc.d `manticore` с профилями
  (`manticore_profiles`: по searchd на конфиг, pid-файл берётся из конфига). CMake 4:
  `CMAKE_POLICY_VERSION_MINIMUM=3.5` для зависимостей. Не собираются: источники ODBC и
  PostgreSQL у indexer, Buddy.
- **`textproc/manticore14-columnar`** и **`textproc/manticore32-columnar`**: библиотеки, которые
  searchd загружает из `share/manticore/modules`, — колоночное хранение, вторичные индексы,
  KNN и автоматические embeddings (Rust: модели HuggingFace через candle, OpenAI, Voyage и
  Jina по HTTPS с rustls; Oniguruma из azbsd), — и их сборки `_avx2` (у 32 и `_avx512`), как у
  апстрима, но у каждой свои зависимости (streamvbyte, FastPFOR), собранные для неё: апстрим
  собирает их одни на `_avx2` и `_avx512`, и `_avx2` могла получить их от `_avx512` — такие
  останавливают searchd на процессоре без AVX-512; сборка падает на инструкции AVX-512 в обычной
  библиотеке или в `_avx2`; Manticore Columnar 9.0.0 для 14.7.6, 14.5.10 (`2cb6761d`) для 32.2.25.
- **`textproc/manticore-lemmatizer`**: словари лемматизаторов Manticore Search, одни файлы для обеих
  линий, все, что даёт Manticore (`de.pak`, `en.pak`, `ru.pak`: AOT, `lemmatize_de`, `lemmatize_en`,
  `lemmatize_ru` и их `_all`; `uk.pak`: `lemmatize_uk` у 32), в `/usr/local/share/manticore`, где
  searchd ищет их по умолчанию; отдельный пакет (ни один пакет Manticore его не тянет);
  `/usr/local/etc/manticore.d/lemmatizer.conf` (раздел `common` с `lemmatizer_base`) создаётся при
  установке, когда раздела `common` в конфиге нет.
- **`databases/mariadb1011-server`** и **`databases/mariadb1011-client`**: MariaDB 10.11 с
  опциями aZ (из движков опций только InnoDB; без GSSAPI, wsrep, RocksDB, Spider,
  Mroonga, S3, CONNECT с ODBC и XML, HashiCorp Vault, AWS key management), сокет
  `/tmp/mysql.sock` вкомпилирован в сервер и клиентскую библиотеку и прописан в
  `my.cnf.sample` (`/tmp` на серверах — диск в памяти, tmpmfs), PID-файл — в
  `/var/run/mysql`; PCRE2 из `pcre2`, lz4 из `liblz4`, fmt из azbsd, zstd из `zstd`, zlib (не своя копия
  MariaDB), OpenSSL из `openssl`, libedit базы (не GNU readline из azbsd, как у bash, psql и
  BIND: MariaDB — только GPLv2, readline 6 и новее — GPLv3, и MariaDB берёт такой readline
  только в сборке не для распространения). 10.11.20 раньше официальной 10.11.19 (aZ,
  16.11.2026): MDEV-42025 (до аутентификации — имя базы в рукопожатии без предела длины),
  MDEV-41432 (нет проверки прав), MDEV-40374, три падения, исправления движка CONNECT; в
  её Connector/C уже есть исправление регрессии CONC-821 версии 10.11.19 (`ead038d`), его
  патч убран.
- **`ftp/vsftpd-ext`** и **`ftp/vsftpd-ext-openssl`**: vsftpd-ext со своим скриптом rc.d
  (RC_SCRIPT); вариант с SSL (VSFTPD_SSL, OpenSSL из `openssl`); ставится один из двух. С
  исправлением CVE-2021-3618 (ALPACA), как в vsftpd 3.0.5
  ([`files/patch-CVE-2021-3618`](ftp/vsftpd-ext/files/patch-CVE-2021-3618)): HTTP-метод
  или 11-я неизвестная команда до входа закрывают соединение, TLS-клиент, чей ALPN не
  предлагает `ftp`, получает отказ, `ssl_sni_hostname`. И наши исправления, которых нет
  в апстриме (что и зачем — в каждом файле):
  [`files/patch-CVE-2026-119567`](ftp/vsftpd-ext/files/patch-CVE-2026-119567):
  `cmds_allowed` и `cmds_denied` считают `XMKD`, `XRMD`, `XCWD`, `XCUP`, `XPWD` и `P@SW`
  командами `MKD`, `RMD`, `CWD`, `CDUP`, `PWD` и `PASV` (запрещённую `MKD` делали как
  `XMKD`); [`files/patch-deny_file`](ftp/vsftpd-ext/files/patch-deny_file): `deny_file`
  запрещает и пути через запрещённый каталог (с `{*.mp3,*.mov,.private}` путь
  `.private/secret` не запрещался);
  [`files/patch-CVE-2026-119568`](ftp/vsftpd-ext/files/patch-CVE-2026-119568):
  TLS-соединение данных возобновляет только сессию своего входа (без stateless session
  tickets: их ключ был общим для всех входов, и `require_ssl_reuse` принимал сессию
  чужого). И из Debian:
  [`files/patch-deny_file-realpath`](ftp/vsftpd-ext/files/patch-deny_file-realpath):
  `deny_file` и по реальному пути — часть исправления CVE-2015-1419, которой в vsftpd-ext
  нет (символическая ссылка на запрещённый каталог или файл, сделанная не по FTP, вела в
  обход; «жадная» `*` в нём уже есть: с `{*.php}` загрузка с именем `a.php.x.php`
  запрещена); [`files/patch-pam-exec-hang`](ftp/vsftpd-ext/files/patch-pam-exec-hang):
  вход зависал, когда модуль PAM запускал и сам дожидался своего процесса (pam_exec).
  И из openSUSE:
  [`files/patch-no-stderr-on-control-connection`](ftp/vsftpd-ext/files/patch-no-stderr-on-control-connection):
  сокет клиента был stderr сеанса, и то, что печатала туда библиотека (NSS, PAM,
  libwrap), уходило клиенту FTP.
- **`net/3proxy`** и **`net/3proxy-openssl`**: 3proxy 0.9.9.3, LTS-линия апстрима
  (07.11.2026), ради исправлений безопасности: в официальном порту 0.9.5, которую апстрим
  больше не поддерживает. С тремя исправлениями ветки 0.9 после неё (pcre-правило без ACL,
  tlspr и короткий ServerHello, учётные данные прошлого запроса keep-alive-соединения,
  взятые для следующего), собран CMake с именами и путями официального порта
  (`httppr`, `mycrypt`, `/var/log/3proxy`, его пример конфига и скрипт rc.d) и ссылками по
  именам плагинов 0.9.5 (`StringsPlugin.so`, `TrafficPlugin.so`, `pamauth.so`; PCRE внутри
  3proxy с 0.9.7, строка `pcre_plugin` принимается как есть); PAM, PCRE2 из `pcre2`; без
  TLS, как официальный порт, и пользователи с паролями NT тоже (как в 0.9.5); вариант с
  TLS на OpenSSL из `openssl` (TLS-серверы и клиенты, MITM); ставится один из двух.
- **`mail/postfix`** и **`mail/postfix-mysql`** (aZ, 15.11.2026): Postfix 3.11.7,
  официальный порт с опциями aZ (как на его серверах): EAI, PCRE2, TLS и TLSRPT; без
  Berkeley DB из портов, blocklistd, CDB, LDAP, LMDB, MongoDB, NIS, PostgreSQL, Cyrus
  SASL (Dovecot SASL встроен всегда), SQLite и тестовых программ. ICU из azbsd (только её
  заголовки, в каталоге сборки), PCRE2 из `devel/pcre2`, `libtlsrpt` из
  `mail/libtlsrpt`, OpenSSL из `openssl`; `postfix-mysql` (подчинённый порт, не flavor) — с
  таблицами MySQL на клиенте из `databases/mariadb1011-client`. Проверки в
  `servers-test.sh`: STARTTLS, SMTPUTF8, письмо в Maildir, таблица `mysql:` на MariaDB.
- **`mail/dovecot`** и **`mail/dovecot-mysql`** (aZ, 15.11.2026): Dovecot 2.3.21.1, ветка
  2.3, пока её поддерживает апстрим (сейчас только критические исправления
  безопасности), официальный порт с опциями aZ: без GSSAPI, CDB, LDAP, PostgreSQL,
  SQLite, FTS, libsodium, libunwind, Lua, LZ4 и libwrap (на его серверах нет
  `tcpwrap`); zstd из `zstd`; `dovecot-mysql` — с драйвером SQL для MySQL. Исправления
  безопасности ветки 2.3 после 2.3.21.1 (aZ, 16.11.2026: патчами на 2.3.21.1): 28 патчей в
  `files/cve` — Ubuntu noble-security (2.3.21+dfsg1-2ubuntu6.5) и RHEL 10
  (dovecot-2.3.21-22.el10_3) в их порядке: CVE-2022-30550 (в ветку 2.3 так и не попал),
  CVE-2026-0394, -27852, -27855, -27856, -27857, -27859, -33263, -33603, -40018, -40020,
  -42006, -42391 и -73208 (три патча RHEL — одним на 2.3.21.1, без его тестов);
  CVE-2025-59031 — `decode2text.sh` не ставится, как его убрал апстрим; исправления
  Pigeonhole — нет (его порта здесь нет). Проверки в `servers-test.sh`: IMAP со STARTTLS
  (письмо от `postfix`), `passdb sql` на MariaDB.
- **`databases/redis82`** и **`databases/redis82-openssl`** (aZ, 15.11.2026): Redis 8.2.11,
  официальный порт с включённым JEMALLOC (jemalloc самого Redis — для `activedefrag`) и
  без TLS; `redis82-openssl` — с TLS на OpenSSL из `openssl`, те же файлы. Без модулей (JSON,
  поиск, временные ряды, вероятностные структуры). Конфиги aZ вместо redis.conf Redis:
  `etc/redis.conf.sample` — основной кеш, `etc/redis-session.conf.sample` — сессии PHP
  (профиль `session` rc-скрипта: `redis_profiles="redis session"`); только 127.0.0.1,
  без снимков (варианты снимка закомментированы), ленивое освобождение включено,
  `hide-user-data-from-log`. Проверки в `servers-test.sh`: jemalloc, PING, SET, GET, TLS
  на своём порту, оба конфига как есть: что задают, сокет 777, нет снимка при остановке.
- **`databases/mongodb80`** (aZ, 18.11.2026): MongoDB 8.0.40 Community, `mongod` и
  `mongos` (в официальном порту 8.0.38; в 8.0.40 — исправления 25 CVE MongoDB Server,
  которых нет в 8.0.38), официальный порт закреплённого дерева (его патчи, distfiles Bazel, rc-скрипт
  `mongod`, пользователь `mongodb`) с флагами aZ и без опций: ThinLTO всегда
  (`--thin_lto=True`; в официальном LTO выключен), `-O3` и `-march` уровня (`--copt`:
  CFLAGS Bazel не берёт, а в официальной сборке нет ни того, ни другого), без отладочных
  символов (`--//bazel/config:debug_symbols=False`); AVX2-вариант `memchr` SpiderMonkey —
  по уровню сборки: на v3 включён, на v2 выключен (наш патч `SIMD.cpp` вместо официального
  NOAVX, который оставляет выбор процессору при запуске). Как в официальном порту:
  аллокатор системы (jemalloc libc), libunwind выключен (трассировки — execinfo базы),
  OpenSSL из `openssl`, без enterprise-функций; curl из `ftp/curl`. Дисковый кэш Bazel
  (`AZBSD_PORT_CACHE`, ниже) переходит из прогона в прогон: сборка, которую остановило время
  прогона, продолжается в следующем с уже сделанных действий.
- **`www/nginx`**, **`www/nginx-stream`** и **`www/nginx-image-filter`**
  (aZ, 15.11.2026; до 07.12.2026 — `www/nginx-devel` и его модули, когда aZ убрал `-devel`:
  единственный nginx этого дерева, ветка mainline, на месте официального `www/nginx` стабильной
  ветки, его пакет `nginx` с эпохой 4, выше 3 того): nginx 1.31.11 (11.12.2026; 1.31.10 с 24.11.2026, 1.31.9 с 18.11.2026, до него 1.31.8) с семью исправлениями freenginx, которых нет в nginx (gzip, mp4, charset, захваты подзапросов; с 22.11.2026 — предел на расширения чанков и трейлеры в теле запроса, блокировка чтения тела запроса после ошибки, запрет переиспользования соединения потока HTTP/3 при его сбросе: из открытого PR nginx 1696), и headers-more 0.42 (19.11.2026, с исправлением `more_set_input_headers -r`: отсутствующий заголовок из нескольких значений писался через неинициализированный указатель), опции — объединение серверов aZ. Вкомпилены: модули
  nginx FILE_AIO, IPV6, THREADS, WWW, HTTP, HTTP_CACHE, HTTP_GZIP_STATIC, HTTP_MP4, HTTP_REALIP,
  HTTP_SECURE_LINK, HTTP_SLICE, HTTP_SSL, HTTP_STATUS (stub_status: его счётчики читает VTS),
  HTTP_SUB, HTTPV2, HTTPV3, а также brotli,
  headers-more и geoip2 (http) — они на всех серверах, и zstd (aZ, 22.11.2026: nginx-zstd-module 0.1.3 форка sysadmin-labs, тот же, что в `www/nginx-module-zstd` FreeBSD: модуль tokers с исправленными зацикливанием воркера на пустом буфере flush, обрезкой ответа на 131072 байтах и потерей последнего буфера; своего zstd нет ни в nginx, ни во freenginx, ни в Angie): в ядре (без `load_module`), в цепочке фильтров раньше brotli (клиент с `zstd, br` получает zstd, с `br, gzip` — br), с длиной ответа, переданной zstd как подсказка, и окном ответа без длины не больше 512 КиБ (на уровне 3 — 1273 КиБ памяти на ответ в 100 КБ вместо 3577; подсказка, а не обещание: поток не обещанной длины zstd обрывает, а `Content-Length` ответа не всегда равен длине тела — gzip и brotli такое тело сжимают целиком), без flush после каждого входного буфера (модуль заканчивал им блок zstd: проксированная страница выходила на 5–9 процентов больше той же страницы с диска, через `sub_filter` — на 20), q-значения Accept-Encoding — как у gzip в nginx (`zstd;q=0` — отказ). Готовые файлы (aZ, 22.11.2026): `gzip_static`, `brotli_static` и `zstd_static`, каждый выключен, пока сервер его не включит, и все ведут себя одинаково: `.zst` раньше `.br` раньше `.gz` среди включённых, принятых клиентом и лежащих рядом с файлом, затем фильтры в том же порядке; `q=0` — отказ; `Vary: Accept-Encoding` (при `gzip_vary`) везде, где лежит готовый файл, и клиенту, который его не берёт; ни один не отнимает фильтр gzip у ответа, который сам не отдал; готовый файл с исходным не сверяется — кто их делает, тот и переделывает при правке. Один `Vary` (aZ, 22.11.2026; патч ядра): строки `Vary` ответа (upstream, `add_header`) и `Accept-Encoding` от `gzip_vary` уходят одной строкой, каждый элемент один раз (nginx дописывал свою строку, не глядя на строки ответа: за upstream со своим `Vary: Accept-Encoding` их было две), переписывается только список имён заголовков (символы token RFC 9110, до 32 элементов и 1024 байт), иначе — как без патча. Два исправления кэша из открытого PR nginx 1948 (CERT Polska): табуляция между элементами `Vary` и `*` среди них. Ответ, который фильтр slice собирает на запрос с `Range`, не сжимается (aZ, 22.11.2026; одинаково gzip nginx, brotli и zstd): сжатым nginx 1.31.9 отдаёт 200 со срезом, в котором начинается диапазон, вместо объекта и тянет ради него все срезы до конца объекта; без сжатия это запрошенный 206. Своей строки `Server` nginx не добавляет (aZ, 22.11.2026; сборка с `-DNGX_HTTP_AZ_SERVER=0`, видно в `nginx -V`): `more_clear_headers 'server'` тогда делать нечего, а `Server` пропущенного backend уходит как раньше. Из открытых PR nginx (aZ, 22.11.2026; каждый прочитан по коду 1.31.9 до взятия): кадры ACK со счётчиками ECN в QUIC обрабатываются (949 и 1005: клиент, который их шлёт, не получал ответа), нет холостого цикла, когда `SSL_write()` ждёт чтения (2004, при `ssl_early_data`), slice сверяет длину ответа среза (1966: от backend, приславшего срез длиннее или короче, лишние или недостающие байты уходили в объект без строки в логе), ответ 101 от backend принимается только при идущем upgrade (1941); от 23.11.2026 (aZ): контекст подзапроса slice, который `error_page` отправил в именованный location (1611: `$slice_range` там был пуст, и весь объект источника уходил в ответ на месте среза), нет знакового переполнения при `Content-Range` у наибольшего смещения (1942), серия freenginx по телу запроса (1943: что запрос несёт от тела после ошибки его чтения или после того, как тело отброшено; `error_page 413` по HTTP/2 и HTTP/3 и там, где предел действует в её же location; отброшенное тело — это отсутствие тела: проксируемому backend не уходит `Content-Length`, где уходил `Content-Length: 0`, а `$content_length` пуст — `-` в логе — где был заголовок клиента, для каждого запроса, на который nginx отвечает сам через `return`, файлом или страницей ошибки; `r->discard_body` остаётся установленным после отброса, его читает lua-nginx-module: после отброса `ngx.req.set_body_data()`, `set_body_file()`, `init_body()` и `ngx.req.socket()` дают ошибку, а `ngx.req.get_post_args()` — пустую таблицу, как и сказано в его документации). В самом nginx с 1.31.11, их патчи убраны: путь QUIC, снятый во время разбора его пакета, не используется (1634), и длины имён в резолвере (1858). Фильтры сжатия уступают другим соединениям (aZ, 23.11.2026; PR nginx 1808 для gzip, то же в brotli и zstd): за одну итерацию цикла событий сжимается не больше `sendfile_max_chunk` байт ответа (2m, если не задано), а раньше воркер сжимал большой файл целиком и только потом брался за остальные соединения (рядом с файлом в 33 МБ самый медленный малый запрос ждал 258 мс с zstd, 645 с brotli и 938 с gzip, сборка с ASan; с патчами — 41–46, 80–123 и 116–141); выключены: остальные модули nginx
  (в том числе MAIL), NJS, OTEL, Perl, XSLT, GeoIP 1, GSSAPI, VOD и прочие сторонние.
  `--with-compat`: модули, нужные не всем серверам, — отдельные пакеты из того же nginx:
  `nginx-stream` (stream с realip, ssl и ssl_preread, geoip2 для stream) и
  `nginx-image-filter` (image_filter), подключаются через `load_module`. У пакета модуля свой
  distinfo — архив nginx и архивы его модуля, и свои патчи модуля в его `files/`: новая версия
  модуля пересобирает только его пакет, новый nginx — все (aZ, 07.12.2026); после `make makesum`
  в `www/nginx` строки архива nginx в distinfo каждого модуля пишет `sh tools/nginx-distinfo.sh`. OpenSSL
  базы, PCRE2 из `devel/pcre2`, zlib базы; brotli и libzstd — из `brotli` и `zstd`, libmaxminddb и libgd — из azbsd.
  Проверки в `servers-test.sh`: brotli; zstd (после `zstd -d` — те же байты, Vary, HTTP/1.1, HTTP/2 и HTTP/3, проксированный ответ, большой без длины, `zstd, br` — zstd, `br, gzip` — br, `gzip` — gzip, `zstd;q=0` — не zstd); `zstd_static`, `brotli_static`, `gzip_static` во всех 8 сочетаниях с фильтрами выключенными, включёнными и одним gzip, страница с готовыми файлами и без, клиенты со всеми наборами кодировок и с `q=0` (480 запросов); один `Vary` по HTTP/1.1, HTTP/2 и HTTP/3; отсутствие `Server` по HTTP/1.1, HTTP/2 и HTTP/3 (страница, 404, `Server` upstream пропущенный и убранный); zstd проксированной страницы не больше, чем той же страницы с диска, тело не той длины, что в `Content-Length`, — целиком; slice с включёнными zstd, brotli и gzip: с `Range` — 206 без сжатия, без `Range` — весь объект сжатым; gzip_static, headers-more, geoip2, прокси stream,
  image_filter. Патчи Debian (aZ, 16.11.2026): `brotli_static` ставит `Vary` только там,
  где есть `.br`, как `gzip_static`; geoip2 не берёт кэшированный результат базы, которую
  закрыл `auto_reload`. Из Gentoo (aZ, 16.11.2026): `HTTP_PROXY ""` в `fastcgi_params`,
  `scgi_params` и `uwsgi_params` (httpoxy, CVE-2016-5385: заголовок `Proxy` запроса не уходит
  приложению как `HTTP_PROXY`), проверка — в `servers-test.sh`. Из Angie (aZ, 17.11.2026):
  `mp4_limit_rate` и `mp4_limit_rate_after` его модуля mp4, как в NGINX Plus: скорость ответа —
  множитель среднего битрейта файла после заданного времени воспроизведения (`on` — 1,1,
  после 60s), проверка — в `servers-test.sh`. От Intaro (aZ, 17.11.2026): водяной знак их
  image_filter (`image_filter watermark`, `image_filter_watermark`, `_position`, `_width_from`,
  `_height_from`; github.com/intaro/nginx-image-filter-watermark 62d1468) — на image_filter
  nginx 1.31.8, вывод байт в байт их, без падений их файла (знака нет или он не PNG, пустой
  путь, rotate ниже порогов) и чтения освобождённой памяти (знак в левом верхнем углу);
  проверка — в `servers-test.sh`. Пакеты модулей от 17.11.2026 (aZ): `nginx-vts`
  (nginx-module-vts 128ccd2: трафик зон server, upstream и кэшей — JSON, Prometheus и HTML-страница),
  `nginx-cache-purge` (ngx_cache_purge 4.0.3 с 02.12.2026) и `nginx-testcookie`
  (testcookie-nginx-module de7ca88, с исправлениями 14.11.2026 двух переполнений кучи и чтения за
  границей запроса); проверка — в `servers-test.sh`. WebDAV от 18.11.2026 (aZ):
  `nginx-dav` (модуль DAV самого nginx — PUT, DELETE, MKCOL, COPY, MOVE — собран
  динамическим патчем `auto/options` и `auto/modules`: nginx собирает его только в бинарник;
  ядро с `--with-compat` разбирает его заголовки запроса) и `nginx-dav-ext` (PROPFIND,
  OPTIONS, LOCK, UNLOCK: nginx-dav-ext-module 3.0.1 sysadmin-labs, форк, который берёт
  официальный порт, на libxml2 и libxslt из azbsd; с `DAV: 1,2` при настроенном LOCK, как в
  Alpine, и без пустой записи, которую его PROPFIND давал для элемента, к которому нет stat,
  например битой ссылки); проверка — в `servers-test.sh`. От OpenResty (aZ, 18.11.2026):
  SSL-рукопожатие ждёт, когда колбэк сертификата уступает управление (`ssl_cert_cb_yield`,
  как в Debian), — `ssl_certificate_by_lua*` может делать неблокирующий ввод-вывод.
- **`www/nginx-lua`** и **`www/nginx-stream-lua`** (aZ, 15.11.2026): Lua для
  nginx, только на LuaJIT (стандартного Lua у lua-nginx-module нет):
  `nginx-lua` — ndk 0.3.6 и lua-nginx-module 0.10.32rc8; `nginx-stream-lua` —
  stream-lua-nginx-module 0.0.20rc4 с патчем официального порта, на stream из
  `nginx-stream`. Lua для nginx обновляем сами по выходу у апстрима, не дожидаясь
  портов FreeBSD (aZ, 04.12.2026): ядро — набором последнего релиза OpenResty (1.31.9.1 от
  22.11.2026: LuaJIT v2.1-20261117, lua-nginx-module 0.10.32rc8, stream-lua-nginx-module
  0.0.20rc4, lua-resty-core 0.1.35rc3, который сверяет версии этих двух модулей),
  остальное — по своим релизам. LuaJIT — порт этого дерева: официальный порт на LuaJIT
  OpenResty; lua-resty-core 0.1.35rc3 — порт этого дерева, lua-resty-lrucache — официальный
  порт как есть (`Mk/azbsd-official.mk`); lua-resty-http 0.18.0 — с недостающей
  официальному порту зависимостью `www/lua-resty-string` (0.19, порт этого дерева),
  сообщением об отсутствии lua-resty-openssl на уровне debug и цепочкой клиента mTLS,
  посчитанной через count() (наш LuaJIT собран без LUA52COMPAT);
  `www/lua-resty-http-openssl` — он же с `security/lua-resty-openssl` (1.10.0, порт этого
  дерева) для mTLS, ставится один из двух; lua-vips (`graphics/lua51-vips`, на libvips из
  `graphics/vips`) и lbase64 (`converters/lua51-base64`) — порты этого дерева вместо
  luarocks; не собираются: inspect, patch, lua-fs-module, luasocket (скриптам aZ не
  нужны). Проверки в `servers-test.sh`: LuaJIT и resty.core в nginx, base64, resty.http и
  его mTLS, vips с форматами и опциями resize.lua, Lua в сервере stream.
- **`www/aria2`** (aZ, 15.11.2026): aria2 1.37.0, официальный порт с LIBXML2 по
  умолчанию и CARES, без STATIC, NLS и документации, без LIBUV, SQLITE и SSH2 (aZ,
  17.11.2026: опрос событий и так kqueue; cookies браузеров и SFTP не нужны, а каждая
  опция — лишний код с возможными уязвимостями): libxml2 и c-ares из azbsd, OpenSSL и
  zlib базы; с исправлением openSUSE для `IOFile::getLine()` (чтение перед буфером на
  стеке, 16.11.2026).
- **`devel/py-pip`** (aZ, 15.11.2026): pip 26.3.1 для нашего `python312`, новее
  официальной 23.3.2 (CVE-2025-8869), из исходника PyPI через flit_core; только
  `bin/pip`, как в официальном пакете.
- **`devel/php84-composer`** и его подчинённые `devel/php56-composer` …
  `php83-composer`, `php85-composer`, `php86-composer` (aZ, 15.11.2026): Composer 2.11.4 (для 5.6 — 2.2.34) из релизов
  GitHub (тот же файл, что на getcomposer.org) как `bin/composerXY`, который запускает
  `libexec/composerXY.phar` через `bin/phpXY`, для всех PHP рядом; модули официального
  порта (ctype, filter, intl, mbstring, phar, curl; json для 5.6 и 7.4). Проверки в
  `check-php.sh`: версия, автозагрузчик, собранный без сети.

- **`dns/bind920`** и **`dns/bind-tools`**: BIND 9.20, как в официальном дереве утилиты —
  ведомый порт серверного, с опциями aZ: TCP_FASTOPEN и IDN, без GSSAPI, DNSTAP, LMDB
  (`rndc addzone` хранит зоны в файле `.nzf`), каналов статистики (STATS_JSON,
  STATS_XML), FIXED_RRSET и LARGE_FILE; без man-страниц и заголовков библиотек BIND.
  `named` со скриптом rc.d и `/usr/local/etc/namedb`, как в официальном порту; утилиты
  (dig, host, nslookup, delv, nsupdate, утилиты DNSSEC) с IDN. libuv, liburcu, nghttp2
  (DNS over HTTPS), libidn2 и readline (редактор строки nslookup и nsupdate, не libedit
  базы) из azbsd, OpenSSL из `openssl`, zlib базы.
- **`dns/unbound`**: Unbound 1.26.3 вместо local_unbound базы, которую серверы собирают
  WITHOUT_UNBOUND (aZ, 20.11.2026: пакет обновляется как остальные, резолвер базы — только с
  системой, обрезанный и со своими стартовыми скриптами): официальный порт как резолвер
  самого сервера, с ECDSA (алгоритмы DNSSEC 13 и 14), LIBEVENT, THREADS и TCP Fast Open
  (TFOCL, TFOSE, как TCP_FASTOPEN у BIND); без DNSCrypt и DNS over HTTPS для клиентов,
  модулей сторонних библиотек (DYNLIB), событийного API libunbound (EVAPI), GOST (RFC 8624),
  DNSTAP, кеша в Redis, Python, Munin, фильтра AAAA, client subnet, man-страниц и
  документации. expat и libevent из azbsd, OpenSSL из `openssl`. `unbound` со скриптом rc.d unbound
  официального порта (unbound_enable, профили, unbound-anchor перед запуском),
  `/usr/local/etc/unbound` с unbound.conf.sample.
- **`graphics/vips`**: libvips 8.19 (aZ, 11.11.2026: для скрипта Lua в nginx,
  перекодирующего картинки на лету) с форматами aZ: JPEG (mozjpeg), PNG (libpng), WebP,
  HEIC/AVIF (libheif из azbsd: оба читаются, AVIF пишется через SVT-AV1), GIF (чтение встроенное, запись через cgif и
  libimagequant), с ICC-профилями (lcms2), EXIF (libexif) и SIMD (Highway; ORC — другой
  вариант, только без Highway). Без TIFF, SVG, PDF, JPEG XL, ImageMagick и
  GraphicsMagick, текста, FFTW и прочих официальных опций; без загрузчиков Analyze,
  Radiance, PPM и QOI, устаревшего API vips7, C++-API, статической библиотеки, man-страниц и
  переводов. mozjpeg, png, webp, libheif, lcms2 и expat из azbsd; glib, libexif, cgif,
  libimagequant и highway из их портов этого дерева; zlib базы. Для картинок из веба —
  `VIPS_BLOCK_UNTRUSTED=1` в окружении nginx (`env VIPS_BLOCK_UNTRUSTED=1;` в основном
  контексте nginx.conf; об этом говорит и сообщение пакета): libvips не
  берёт недоверенные загрузчики. Обновляется здесь с выходом новой версии libvips, не
  дожидаясь официального порта (aZ, 03.12.2026: как ImageMagick и FFmpeg): 8.19.0
  (30.11.2026; официальный порт — 8.18.7) — проверки от DoS включены по умолчанию
  (`VIPS_UNLIMITED` их выключает), APNG в pngload и pngsave, исправлены переполнение
  `invert` и проверка полей `affine`.
- **`net-im/rocketchat89`** (aZ, 18.11.2026; до 07.12.2026 — `net-im/rocketchat8`, теперь назван
  по линии Rocket.Chat, которую собирает, как `rocketchat91`: [MOVED](MOVED)): Rocket.Chat 8.9.2 —
  бандл Meteor (`rocket.chat-8.9.2.tgz`) на `www/node24`, в `/usr/local/www/rocketchat89`,
  запускается скриптом rc `rocketchat89` от пользователя `rocketchat` с окружением из
  `/usr/local/etc/rocketchat89.conf`, журнал — `/var/log/rocketchat89.log`; база — MongoDB 8.0 как
  набор реплик. Модули npm — тех версий, с которыми собран 8.9.2, сверены с базой уязвимостей
  npm, с исправлениями, которые согласовал aZ (`Makefile.npm`). Все нативные модули собраны
  здесь: argon2, bcrypt, isolated-vm, deasync, sodium-native (на libsodium 1.0.22), gc-stats,
  @napi-rs/pinyin (Rust), esbuild 0.28.1 и 0.28.2 (Go), sharp 0.35.5 на libvips 8.18.8, собранной
  в порту (с исправлениями, которые `graphics/vips` нёс патчами на 8.18.7), статически в sharp, с
  форматами sharp-libvips 1.3.4 (JPEG, PNG, WebP, GIF, AVIF и HEIF, TIFF, SVG, текст, ICC, EXIF,
  Ultra HDR, C++-API) на разделяемых библиотеках azbsd и этого дерева; ThinLTO. Двоичных
  файлов других систем в пакете нет.
- **`www/youtrack`** (aZ, 08.12.2026): YouTrack Server от JetBrains, который с 2025.2 выходит только
  образом Docker `jetbrains/youtrack`; его приложение (`/opt/youtrack` образа: Jetty, Hub и YouTrack,
  база Xodus) — на Java и идёт как есть на OpenJDK FreeBSD (2026.3.21046 в jail на нашем `openjdk21` и
  на официальном `openjdk25`: настройка, проект, задача, процесс на JavaScript, резервная копия,
  перезапуск). Файлов JetBrains в пакете нет (YouTrack Server License Agreement запрещает передавать
  YouTrack другим): команда `youtrack` берёт версию с Docker Hub на самом сервере (`youtrack fetch
  [версия]`: слои, которые копируют в `/opt/youtrack`, sha256 сверены с их digest, распакованы как есть
  в `/usr/local/youtrack/<версия>`), переходит на неё (`youtrack upgrade [версия]`: служба
  остановлена, conf и data скопированы в `/var/db/youtrack/upgrade-backups`, ссылка
  `/usr/local/youtrack/current`, служба запущена; прежняя версия остаётся, а базу назад вернёт только
  эта копия) и показывает их (`youtrack versions`); скрипт rc `youtrack` запускает её через daemon(8)
  от пользователя `youtrack` на Java из `youtrack_java` (по умолчанию наш `openjdk21`: образ идёт на
  Java 21), данные в `/var/db/youtrack`, логи в `/var/log/youtrack`. На FreeBSD распознавание текста
  на картинках выключено (Tesseract из JavaCPP собран только под Linux и Windows), а JavaScript
  процессов GraalJS выполняет интерпретатором.
- **`multimedia/qt-faststart`**: `bin/qt-faststart` из `tools/qt-faststart.c` FFmpeg 9.1
  (public domain): официальный порт удалён 30.06.2022 (то же делает ffmpeg `-movflags
  +faststart`); оставлен для совместимости, пока нужен (aZ, 10.11.2026).
- У этих: тесты после установки — `tools/servers-test.sh` (git
  grep -P, Apache с модулями серверов на своём порту, memcached, MariaDB на сокете по
  умолчанию `/tmp/mysql.sock`, named со своей зоной — dig по UDP, TCP и по имени IDN,
  rndc, vips с JPEG, WebP, PNG и GIF, vsftpd-ext и vsftpd-ext-openssl (отказ в том, что
  закрывают исправления выше, и в загрузке с именем `a.php.x.php` или через ссылку на
  запрещённый каталог; curl получает файл по FTP и FTPS и загружает файл; билеты TLS 1.3
  живут не больше 7 дней), библиотеки каждого).
- **`www/yt-dlp`**: пакет `yt-dlp` вместо официального: официальный порт как есть, на
  более новом релизе yt-dlp (граберам видеосайтов нужны экстракторы последнего), с нашим
  `multimedia/ffmpeg` и, опцией IMPERSONATE (включена по умолчанию, aZ, 16.11.2026), нашим
  `ftp/py-curl-cffi` (`--impersonate`); остальные его пакеты Python — тоже наши, на наших
  `python312` и `py312-sqlite3` (официальные порты как есть, aZ, 26.11.2026), и
  `www/py-yt-dlp-ejs` — наш (wheel с PyPI: его скрипты уже собраны, без deno), скрипты
  которого выполняет node из `node24`: yt-dlp по умолчанию включает только deno, поэтому
  `files/patch-yt__dlp_options.py` и `files/patch-yt__dlp_YoutubeDL.py` делают node
  умолчанием `--js-runtimes` и API (не файл конфигурации: системный yt-dlp читает только
  из `/etc`). Его релиз следует релизам GitHub, а не официальному порту (aZ,
  12.11.2026): новый сам попадает в порт, собирается и публикуется ([yt-dlp из
  GitHub](#yt-dlp-из-github)). Тесты после установки:
  `tools/ytdlp-test.sh` (HLS-поток с локального сервера, который
  наш ffmpeg собирает в MP4, как качают граберы).
- **`www/gallery-dl`**: пакет `gallery-dl` вместо официального: официальный порт как есть
  (aZ, 04.12.2026), на последнем релизе gallery-dl (экстракторы сайтов меняются с каждым
  релизом), на нашем `python312` с нашими `www/py-requests` и `databases/py-sqlite3`;
  системный файл конфигурации — `/usr/local/etc/gallery-dl.conf` (post-patch официального
  порта), исходник — sdist с PyPI (в релизах GitHub файлов нет). Его релиз следует релизам
  GitHub, а не официальному порту: новый сам попадает в порт, собирается и публикуется
  ([gallery-dl из GitHub](#gallery-dl-из-github)). Тесты после установки:
  `tools/gallerydl-test.sh` (загрузка с локального сервера в каталог из системного файла
  конфигурации, архив загрузок на SQLite).
- **`lang/perl5.42`**: пакет `perl5` (`/usr/local/bin/perl`) вместо официального (aZ,
  11.11.2026: наши Perl и Python под именами пакетов FreeBSD, чтобы с ними работали пакеты
  `p5-*` из репозитория FreeBSD): официальный порт как есть — Perl 5.42.3, версия по
  умолчанию закреплённого дерева (с исправлением CVE-2026-15534 из blead, которого нет в
  5.42.3: `files/patch-CVE-2026-15534`), с его опциями (потоки, MULTIPLICITY, 64-битные целые,
  разделяемая `libperl`; без GDBM) и `-O3` сборок, без DTrace (`OPTIONS_UNSET` всех сборок
  здесь): пробы DTrace компилируются только в ядро Perl (`mydtrace.h`: `USE_DTRACE` и
  `PERL_CORE`), поэтому XS-модуль ничего от DTrace не берёт, и модули пакетов FreeBSD,
  собранные под его perl с DTrace, загружаются и работают с нашим. Тесты после установки —
  `tools/perl-test.sh` (`Config` нашего против `perl5` FreeBSD,
  библиотеки, все XS-модули Perl; официальные пакеты `p5-*` с XS, поставленные поверх него
  как на сервере: JSON::XS, DBI с DBD::SQLite, Text::CSV_XS, YAML::XS, Net::SSLeay и
  IO::Socket::SSL с TLS на 127.0.0.1 и другие, их символы против нашей `libperl`;
  XS-модуль, собранный под него).
- **`lang/python312`**, **`databases/py-sqlite3`**, **`math/mpdecimal`** и **`lang/python3`**: Python 3.12 —
  `PYTHON_DEFAULT` закреплённого дерева — как официальный порт с его опциями (LTO,
  PYMALLOC, IPV6 включены; libmpdec из `math/mpdecimal`, официального порта как есть),
  кроме NLS (выключен, как везде: aZ, 16.11.2026; модуль gettext сам читает файлы `.mo`),
  и файлами, чтобы официальные пакеты `py312-*` ставились поверх нашего `python312`
  и работали с ним (aZ, 11.11.2026); libffi (`_ctypes`), expat (`pyexpat`) и readline
  из azbsd (их порты библиотек в `/usr/local`, до 14.12.2026 — с путём поиска библиотек
  `/usr/local/azbsd/lib`), OpenSSL из `openssl`, ncurses, zlib, bzip2 и liblzma базы.
  `py312-sqlite3` — официальный порт со своими flavor'ами — на
  SQLite из azbsd. Без gdbm и tkinter (как в официальном пакете; aZ: не нужны). Версия — та
  же, что у официального порта (её читает оттуда `Mk/Uses/python.mk`). С gh-115627, как
  его несёт RHEL для своего Python 3.12 (00462, в апстриме только с 3.13):
  `SSL_ERROR_SYSCALL` разбирался по возвращаемому значению `SSL_read_ex()`, и с OpenSSL 3.5
  базы оборванное под нагрузкой соединение приходило как EOF, а не как `OSError` (через
  это идёт HTTPS yt-dlp); и gh-134100, как его несёт Gentoo (use-after-free на пути ошибки
  относительного импорта). `lang/python3` —
  официальный метапорт как есть (aZ, 11.11.2026): `bin/python3`, `bin/pydoc3`,
  `python3.pc` и подобные — ссылки на файлы Python 3.12, зависимость от нашего
  `python312`. Инструменты, которые порту нужны только для сборки (Python, Perl, meson:
  у портов azbsd, `ftp/curl`, `devel/glib20`, `graphics/vips`, `www/node24`), — официальные
  пакеты, не наши (`tools/build.sh`); порт, который работает с Python или сам его модуль
  (`www/yt-dlp`, `www/npm-node24`, `databases/py-sqlite3`), берёт наш. Смена
  `PYTHON_DEFAULT` или `PERL5_DEFAULT` в `Mk/bsd.default-versions.mk` main freebsd-ports
  открывает issue [проверки апстрима](https://github.com/azsupport/php-src/blob/master/README.ru.md#проверка-апстрима)
  azsupport/php-src: пакетам `py3XX-*` и `p5-*` FreeBSD, собранным после неё, нужен Python
  или Perl этой версии. Тесты после установки —
  `tools/python-test.sh` (`python3` и `python3.12`, библиотеки
  каждого модуля, TLS с хранилищем сертификатов базы, hashlib, ctypes, decimal, expat,
  sqlite3, gettext, readline, сжатие; `py312-six` и `py312-markupsafe` из FreeBSD поверх
  нашего `python312`).
- **`java/openjdk21`**, **`devel/jna`** и **`devel/apache-ant`**: JDK для
  `textproc/elasticsearch68`, `textproc/opensearch211`, `textproc/opensearch217` и
  `textproc/opensearch219`, и для OpenSearch 3.x потом, и JNA для всех четырёх, наши (aZ, 11.11.2026: сервер с
  Elasticsearch не получает ничего от рабочего стола; официальный OpenJDK тянет около
  50 его пакетов — X11, шрифты, ALSA, HarfBuzz с GLib и Python, giflib, PNG,
  javavmwrapper, — официальный `jna` — libX11 и libXt; 12.11.2026: один JDK для всех:
  OpenSearch 2.x и Elasticsearch 6 не работают на JDK 24 и новее, где Security Manager
  отключён насовсем, а OpenSearch 3.x нужен JDK не ниже 21), с именами, origin,
  версиями и путями официальных пакетов. `openjdk21` берёт версию, distinfo и патчи
  официального порта закреплённого коммита как есть (новая версия приходит вместе с
  закреплённым коммитом; из его патчей два, которые линкуют fontconfig, не берутся —
  по имени и SHA-256) и собирает OpenJDK 21 без графики (`--enable-headless-only`:
  `libawt_headless`, нет `libawt_xawt` и `libsplashscreen`, поэтому giflib и libpng
  остаются встроенными и не используются; и без заголовков X11 — с перенесённым
  изменением OpenJDK для этого, JDK-8376684 от 04.02.2026: 21u без графики их
  требует и при компиляции, и в configure, `NEEDS_LIB_X11` в
  `make/autoconf/libraries.m4`), без звука (на FreeBSD нет ALSA и `libjsound`, как на
  AIX и OpenBSD: `javax.sound` не находит устройств) и без DTrace, на libjpeg
  (mozjpeg), FreeType и Little CMS из azbsd (в `/usr/local/lib`, их линкуют только три
  библиотеки JDK, без пути поиска к ним), zlib базы и встроенном
  HarfBuzz (его нет ни в одном нашем порту); без шрифтов и javavmwrapper (нет
  `/usr/local/bin/java`: Elasticsearch и OpenSearch берут `JAVA_HOME`); CUPS и
  заголовки fontconfig (`x11-fonts/fontconfig`) — только для сборки, для работы зависимости от них
  нет (aZ, 26.11.2026). fontconfig не
  линкуется: OpenJDK загружает `libfontconfig.so.1` через dlopen по имени, когда ему
  нужны шрифты системы, а rtld FreeBSD ищет её в `LD_LIBRARY_PATH`, пути поиска
  `bin/java`, подсказках ldconfig и в `/lib`, `/usr/lib` (ту, что в `/usr/local/lib`, — когда её
  поставил другой пакет):
  с одними нашими пакетами у Java нет шрифтов совсем (любое обращение к шрифту
  бросает `java.lang.InternalError` из `sun.font.FontManagerFactory`, и с файлом шрифта
  тоже; Elasticsearch текст не рисует), с установленными `fontconfig` и
  шрифтами (`pkg install dejavu`, с ним приходит `fontconfig`) берёт их (в `tools/java-test.sh`:
  семейства DejaVu, текст нарисован). `jna`: JNA
  официального порта так же, без JAWT (`-DNO_JAWT` на FreeBSD, как JNA собирается для
  Android и macOS) и X11, его `libjnidispatch.so` — на разделяемой libffi из azbsd вместо
  встроенной статической копии и ставится ещё и файлом `lib/jna/libjnidispatch.so` (aZ,
  11.11.2026: с `-Djna.boot.library.path=/usr/local/lib/jna` JNA загружает её оттуда, а
  не распаковывает из jar во временный каталог при каждом запуске; так делает
  `elasticsearch68` с 12.11.2026 — с `-Djna.nounpack=true` и зависимостью от этого
  файла: его процесс отображает этот файл в память, его фильтр системных вызовов,
  который ставится через JNA, включён, `tools/elastic-test.sh`; так же
  `opensearch211`, `opensearch217` и `opensearch219`, `tools/opensearch-test.sh`);
  собран нашими `openjdk21` и `apache-ant` (aZ, 12.11.2026; Ant — официальный порт с
  `JAVA_VERSION` 21, `bin/ant` на `java` из `openjdk21`): в сборке один JDK; JNA
  компилируется для Java 8 (`javac --release 8`; порт проверяет версию class-файлов —
  52). Порты
  проверяют то, что собрали (ни один ELF JDK не линкует библиотеки X11, ALSA, giflib,
  libpng, HarfBuzz и fontconfig; библиотеки azbsd — в `/usr/local/lib`, путь поиска только
  `$ORIGIN`; зависимости для работы — только библиотеки azbsd). Тесты после установки — `tools/java-test.sh` (`openjdk21`:
  без графики, ImageIO с JPEG и PNG, преобразование ICC, текст, `AudioSystem`, TLS 1.3
  на 127.0.0.1, библиотеки azbsd в процессе, `ldd` каждого ELF-файла JDK (только
  библиотеки самого JDK, базы и портов библиотек, ничего от X11), `getpid()` через
  JNA — из jar и из `lib/jna`, скалярное произведение через Vector API из
  `jdk.incubator.vector`, файл, отображённый как `MemorySegment`, и `getpid()` через
  `Linker` из FFM — так, как их используют OpenSearch 2.19 и 3.x; class-файлы
  `jna.jar` для Java 8; `bin/ant` на `openjdk21`, собранный им jar — на этом JDK;
  зависимости пакетов, у `elasticsearch68` — `bash`, `jna` и `openjdk21`).
- **`lang/phpXY`** и **`www/apache24-phpXY`** (5.6, 7.4, 8.1, 8.2, 8.3, 8.4, 8.5, 8.6): ядро `phpXY` и
  модуль Apache `libphpXY.so`, каждый — из официального порта коммита своей версии
  (таблица выше); PCRE2 — из `devel/pcre2` (у 5.6 PCRE из `devel/pcre`), а не встроенная
  в исходники форка (aZ, 10.11.2026).
- **Порты модулей** `phpXY-<модуль>` (59 на версию, у 7.4 — 61, у 8.5 — 58, у 8.6 — 56): имена без «pecl», origin как у официальных
  портов или наши (`graphics/php74-gd`, `databases/php74-redis`), ini
  `ext-NN-<модуль>.ini`, у openswoole выключен.
- **Компилятор PHP** (все версии, aZ 09.11.2026): ядра, модули Apache и модули собирает
  GCC 16 из портов (`lang/gcc16`), только как зависимость сборки: ни одному файлу не нужна
  библиотека GCC (`-static-libgcc`; путь поиска библиотек, если есть, — только
  `/usr/local/lib`, где и так библиотеки портов).
  Zend VM PHP 7 и новее с GCC держит свои регистры в глобальных регистровых переменных,
  с clang — нет: CLI 7.4 быстрее, чем с clang 19 базовой системы, на 33–44%, 8.3 — на
  36–38% без OPcache и на 5–15% с OPcache и его JIT
  ([bench.sh](https://github.com/azsupport/php-src/blob/master/tools/bench.sh) из php-src).
  Модули с C++ (intl, swoole, openswoole), а также imagick и gmagick (они линкуют
  OpenMP-рантайм компилятора) остаются на clang базовой системы. Какой компилятор у
  пакета, говорит его аннотация `azbsd_cc` (`pkg info -A php74`);
  [`Mk/Uses/azgcc.mk`](Mk/Uses/azgcc.mk).

## Раскладка PHP на сервере

Версии рядом, ничего общего между ними; для 7.4 (у остальных так же со своим номером
и API их модулей: 5.6 `20131226`, 8.1 `20210902`, 8.2 `20220829`, 8.3 `20230831`,
8.4 `20240924`, 8.5 `20250925`, 8.6 `20261112`; в 8.5 и 8.6 OPcache встроен в ядро, модулей
`php85-opcache` и `php86-opcache` нет):

| Что | Для 7.4 |
|---|---|
| Программы | `bin/php74`, `bin/phpize74`, `bin/php-config74`; `sbin/php74-fpm` (`php74-fpm`), `bin/php74-cgi` (`php74-cgi`) |
| Настройки | `etc/php74/`: `php.ini` (из `php.ini-production`, изменённый сохраняется), `php.ini-production`, `php.ini-development`, `php-fpm.conf` из `php74-fpm` (pid `/var/run/php74-fpm.pid`, лог `/var/log/php74-fpm.log`), `php-fpm.d/www.conf` (`listen /var/run/php74-fpm.sock`, владелец и группа `www`, права 0660) |
| Модули | `lib/php/20190902/<модуль>.so`, грузятся из `etc/php74/conf.d/ext-<NN>-<модуль>.ini` (из его `.ini.sample`, изменённый сохраняется; `NN`: 10 OPcache, 18 session, 20 json и модуль, которому не нужен другой, 30 — которому нужен) |
| Заголовки | `include/php74/php/...`; заголовки модуля — в `include/php74/php/ext/<модуль>/` |
| Файлы сборки | `lib/php74/build` |
| php-fpm | `etc/rc.d/php74_fpm` из `php74-fpm` (`php74_fpm_enable`), чтобы php-fpm нескольких версий работали одновременно |
| Apache | `libexec/apache24/libphp74.so`, `etc/apache24/modules.d/280_mod_php74.conf` |
| Данные | `share/php74`, man-страницы с суффиксом в `share/man` |

## Сервер и репозиторий azbsd

Репозиторий — это файлы релиза `azbsd15.1-amd64v3` этого репозитория
(`azbsd15.1-amd64v2` для процессора без AVX2): релиз версии FreeBSD сервера, которую его url
называет переменными pkg, `azbsd${VERSION_MAJOR}.${VERSION_MINOR}`: на 15.1 pkg читает `azbsd15.1-amd64v3`,
а когда сервер перейдёт на 15.2 — `azbsd15.2-amd64v3` (этот релиз выходит раньше, чем серверы
переходят на 15.2). Его каталог подписан ключом aZ;
[`keys/azbsd.pub`](keys/azbsd.pub) — его открытый ключ (тот же ключ, что
[`freebsd/azbsd.pub`](https://github.com/azsupport/php-src/blob/master/freebsd/azbsd.pub) в
azsupport/php-src; SHA-256
`2620217e69f7bf680f4e78d51fd2135bb55dbd8709fa0b78cd217975a801c4e6`).

На сервере от root, для x86-64-v3 (для x86-64-v2 — `amd64v2` в адресе); `sha256` должен
показать SHA-256 выше:

```sh
mkdir -p /usr/local/etc/pkg/repos /usr/local/etc/pkg/keys
fetch -o /usr/local/etc/pkg/keys/azbsd.pub https://raw.githubusercontent.com/azsupport/ports/main/keys/azbsd.pub
sha256 /usr/local/etc/pkg/keys/azbsd.pub
printf '%s\n' 'azbsd: { url: "https://github.com/azsupport/ports/releases/download/azbsd${VERSION_MAJOR}.${VERSION_MINOR}-amd64v3", signature_type: "pubkey", pubkey: "/usr/local/etc/pkg/keys/azbsd.pub", priority: 100, enabled: yes }' > /usr/local/etc/pkg/repos/azbsd.conf
grep -qs '^PKG_RWHICH_DATABASE' /usr/local/etc/pkg.conf || echo 'PKG_RWHICH_DATABASE = NO;' >> /usr/local/etc/pkg.conf
pkg update -r azbsd
```

Строка в `/usr/local/etc/pkg.conf` (`PKG_RWHICH_DATABASE = NO`): pkg 2.9 не качает при каждом обновлении каталога
список всех файлов пакетов каждого репозитория и не жмёт его zstd уровня 19 («Compressing files», минута-две на
FreeBSD-ports); этот список нужен только `pkg rwhich`.

### Сервер с ImageMagick, GraphicsMagick или p5-SNMP_Session

С 17.12.2026 порты этого дерева названы строчными буквами (aZ, 08.12.2026), как пакеты этих
программ называет большинство систем: `ImageMagick6`, `ImageMagick7` и `ImageMagick67` — это
`imagemagick6`, `imagemagick7` и `imagemagick67` (`graphics/imagemagick6`, `-7`, `-67`),
`GraphicsMagick` — `graphicsmagick` (`graphics/graphicsmagick`), `p5-SNMP_Session` —
`p5-snmp_session` (`net-mgmt/p5-snmp_session`; модуль Perl — по-прежнему `SNMP_Session`).
Программы, настройки (`etc/ImageMagick-6`, `etc/ImageMagick-7` с нашей политикой) и библиотеки
(`libimagemagick6`, `libimagemagick7`, их имена прежние; библиотеки `graphicsmagick`) — те же, что
были. В репозитории только новые имена, и pkg переходит на них только по команде: сервер
переименовывает свои пакеты в базе pkg, затем обновляет их на месте. Каждая строка переименовывает
пакет, только если он установлен (`pkg info -e`), поэтому блок можно запускать повторно;
`ImageMagick67` — раньше `ImageMagick6`, чьё имя — часть его собственного:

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

Первая команда показывает, что будет переименовано: в каждой строке должен быть репозиторий
`azbsd` (у пакетов FreeBSD старые имена: `ImageMagick7` из репозитория `FreeBSD` или пакет другого
репозитория с таким именем тоже переименовался бы — тогда остановитесь). `pkg set -p -o` меняет
старый origin на новый, `pkg set -p -n` — старое имя на новое, в самом пакете и в зависимостях
других (`mrtg` от `p5-snmp_session`, модули gmagick PHP от `graphicsmagick`); ничего не ставится и
не удаляется. Затем `pkg upgrade -r azbsd` обновляет их из репозитория, с теми же файлами,
изменённая политика сохраняется (`@config`); ничего не перезапускается.
[`tools/azbsd-renames.sh`](tools/azbsd-renames.sh) делает то же самое, проверяя репозиторий каждого
пакета. Сервер, который не перевели, остаётся на старых пакетах без обновлений, пока пакеты FreeBSD
с этими именами не станут новее наших: тогда `pkg upgrade` поставит их на место наших, без нашей
политики и опций.

### Сервер с библиотеками до 14.12.2026

С 14.12.2026 библиотеки azbsd — пакеты с официальными именами и файлами в `/usr/local`
(`libxml2`, `icu`, `png`, …: [Порты](#порты)), а не `azbsd-<библиотека>` в `/usr/local/azbsd`,
и пакет `azbsd` (статическое дерево) больше не публикуется. `pkg upgrade -r azbsd` берёт
пакеты, собранные с тех пор, — они зависят от новых пакетов библиотек; пакеты
`azbsd-<библиотека>` остаются, никому не нужные, до `pkg autoremove` (они пришли как
зависимости), а службы держат прежние библиотеки до перезапуска. Серверу с официальным
пакетом, в котором есть их файлы (`jpeg-turbo`: `libjpeg.so.8`, как у `mozjpeg`), сначала
посмотреть обновление: `pkg upgrade -n -r azbsd`. Пакет `azbsd` остаётся до
`pkg delete azbsd`.

### Сервер с именами до 14.12.2026

С 13.12.2026 по 14.12.2026 релизы назывались `azbsd-15-amd64v3` и `azbsd-15-amd64v2`;
с 14.12.2026 — `azbsd15.1-amd64v3` и `azbsd15.1-amd64v2`, с версией FreeBSD в имени, а свой релиз
сервер находит по переменным pkg (aZ). Релизы старых имён остаются как были и больше не
публикуются. Сервер переходит на новое имя так (url релиза; закреплённый на снимке остаётся на нём):

```sh
sed -i '' -E 's#/releases/download/azbsd-15-amd64(v[0-9])"#/releases/download/azbsd${VERSION_MAJOR}.${VERSION_MINOR}-amd64\1"#' /usr/local/etc/pkg/repos/azbsd.conf
pkg update -f -r azbsd
```

### Сервер с именами до 07.12.2026

До 07.12.2026 релизы назывались `azsupport-fbsd15-amd64-v3` и `azsupport-fbsd15-amd64-v2`;
с тех пор архитектура и её уровень — одно слово, `amd64v3` и `amd64v2`, как Ubuntu называет свои
варианты (aZ, 07.12.2026). Релизы старых имён остаются как были и больше не публикуются. Сервер
переходит на новое имя так (url релиза; закреплённый на снимке остаётся на нём):

```sh
sed -i '' -E 's#/releases/download/(azsupport|az)-fbsd15-amd64-?(v[0-9])"#/releases/download/azbsd${VERSION_MAJOR}.${VERSION_MINOR}-amd64\2"#' /usr/local/etc/pkg/repos/azbsd.conf
pkg update -f -r azbsd
```

Этот sed читает `azbsd.conf`; сервер, у которого пока `azsupport.conf` или `az.conf`, берёт новое имя
из sed своего раздела ниже.

В тот же день версии-даты получили год двумя цифрами (`azbsd` 20261108 — это 261108, `procmail`
3.24.20260812 — 3.24.260812, `yt-dlp` 2026.11.23 — 261123, остальные — в таблице портов): pkg видит их
более низкими версиями, поэтому такой пакет на сервере ставится заново один раз,
`pkg install -f -y <пакет>` (`pkg upgrade` более низкую версию не берёт).

### Сервер с nginx-devel

nginx этого дерева был `www/nginx-devel` с пакетами `nginx-devel` и `nginx-devel-<модуль>`;
теперь это `www/nginx` с `nginx` и `nginx-<модуль>` (aZ): тот же nginx, ветка mainline, другой
ветки здесь нет. `nginx-devel*` в репозитории больше нет, а на новые имена pkg переходит только
по команде: сервер переименовывает свои пакеты в базе pkg и затем обновляет их на месте, не
останавливая nginx, со службой, конфигами, пользователем и журналами как были:

```sh
pkg query -g '%n-%v %o %R' '*nginx-devel*'
pkg update
pkg set -y -p -n nginx-devel:nginx
pkg set -y -p -o www/nginx-devel:www/nginx
pkg upgrade -y -g 'nginx*'
pkg query -g '%n-%v %o %R' 'nginx*'
```

Первая команда показывает, что будет переименовано: в каждой строке должен быть репозиторий
`azbsd` (пакет другого репозитория с `nginx-devel` в имени переименовался бы тоже — тогда
остановиться). `pkg set -p -n` заменяет `nginx-devel` на `nginx` в именах установленных пакетов и
их зависимостей (`nginx-devel-lua` — это `nginx-lua`, и его зависимость — `nginx`), `pkg set -p -o`
— то же в их происхождении (`www/nginx-devel-lua` — `www/nginx-lua`); ничего не ставится и не
удаляется. Затем `pkg upgrade` находит пакеты этих имён в `azbsd` — репозитории, из которого
ставился каждый, — более новыми (`nginx` с эпохой 4) и обновляет их: те же файлы, изменённый
`nginx.conf` остаётся (файл `@sample`). nginx переходит на новый бинарник без остановки: новый
мастер с ним, старый уходит, когда закончатся его соединения:

```sh
service nginx configtest
service nginx upgrade
```

Сервер, который не перешёл, держит старые пакеты только до тех пор, пока официальный
`nginx-devel` FreeBSD не станет новее нашего: тогда `pkg upgrade` поставит его на их место, без
наших патчей и модулей, а наши пакеты модулей старой версии в него не загрузятся.

### Сервер с elasticsearch6, kibana6 или phpMyAdmin

С 07.12.2026 Elasticsearch, Kibana и phpMyAdmin этого дерева названы по ветке, которую собирают
(aZ): пакеты `elasticsearch6` и `kibana6` — это `elasticsearch68` и `kibana68`
(`textproc/elasticsearch68`, `textproc/kibana68`), `php56-phpmyadmin` — `php56-phpmyadmin49`
(`databases/php56-phpmyadmin49`), `phpXY-phpmyadmin` — `phpXY-phpmyadmin52`
(`databases/phpXY-phpmyadmin52`). Службы `elasticsearch` и `kibana`, их пользователи и группы,
пути конфигов, данных, журналов и pid-файлов — прежние (Kibana — в `www/kibana6`, phpMyAdmin — в
`www/phpMyAdmin` со своим `config.inc.php`). В репозитории только новые имена, а на них pkg
переходит только по команде: сервер переименовывает свои пакеты в базе pkg и затем обновляет их
на месте, не останавливая службы. Каждая строка переименовывает пакет, только если он стоит
(`pkg info -e`), так что блок можно запускать повторно; phpMyAdmin на сервере один:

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

Первая команда показывает, что будет переименовано: в каждой строке должен быть репозиторий
`azbsd` (пакет другого репозитория с таким именем переименовался бы тоже — тогда
остановиться). `pkg set -p -o` заменяет старое происхождение на новое, `pkg set -p -n` — старое
имя на новое, и в самом пакете, и в зависимостях других; ничего не ставится и не удаляется. Затем
`pkg upgrade -r azbsd` обновляет их из репозитория, откуда они ставились: те же файлы,
изменённые конфиги остаются (`@sample`); Elasticsearch и Kibana продолжают работать и возьмут
файлы новых пакетов при следующем запуске, которого этот переход не требует. Сервер, который не
перешёл, остаётся со старыми пакетами, которые больше не обновляются.

Модули Apache для PHP (`apache24-phpXY`) и VirtualBox (`virtualbox72`, `-kmod`, `-additions`)
имён не меняют, новые у них только каталоги (`www/apache24-phpXY`, раньше `www/mod_phpXY`;
`emulators/virtualbox72`, `-kmod`, `-additions`, раньше `emulators/virtualbox-ose-72`,
`-kmod-72`, `-additions-72`). Новое происхождение запишет их следующее обновление; эти команды
записывают его сразу:

```sh
pkg set -y -p -o www/mod_php:www/apache24-php
pkg set -y -p -o emulators/virtualbox-ose-72:emulators/virtualbox72
pkg set -y -p -o emulators/virtualbox-ose-kmod-72:emulators/virtualbox72-kmod
pkg set -y -p -o emulators/virtualbox-ose-additions-72:emulators/virtualbox72-additions
```

### Сервер репозитория az

До 25.11.2026 репозиторий, его пакет библиотек и его релизы назывались az:
`/usr/local/etc/pkg/repos/az.conf` с `keys/az.pub`, пакет `az` в `/usr/local/az`, релизы
`az-fbsd15-amd64-v3` и `-v2` (aZ, 25.11.2026: «надо бренд продвигать»). Ключ тот же. Сервер
az переходит на azbsd так (в его `az.conf` — url релиза, не снимка; `-v2` переходит на `amd64v2`):

```sh
fetch -o /usr/local/etc/pkg/keys/azbsd.pub https://raw.githubusercontent.com/azsupport/ports/main/keys/azbsd.pub
sha256 /usr/local/etc/pkg/keys/azbsd.pub
sed -e 's#^az:#azbsd:#' -e 's#/az-fbsd15-amd64-\(v[0-9]\)#/azbsd${VERSION_MAJOR}.${VERSION_MINOR}-amd64\1#' -e 's#keys/az\.pub#keys/azbsd.pub#' /usr/local/etc/pkg/repos/az.conf > /usr/local/etc/pkg/repos/azbsd.conf
rm /usr/local/etc/pkg/repos/az.conf /usr/local/etc/pkg/keys/az.pub
pkg update -f -r azbsd
pkg upgrade -r azbsd
pkg delete az
```

`pkg upgrade` берёт каждый пакет az из azbsd, где он зависит от пакета `azbsd`
(`/usr/local/azbsd`); `pkg delete az` затем удаляет `/usr/local/az`, который больше ничему
не нужен (pkg скажет, если он ещё чему-то нужен).

### Сервер репозитория azsupport

С 25.11.2026 по 13.12.2026 репозиторий, его пакет библиотек и его релизы назывались azsupport:
`/usr/local/etc/pkg/repos/azsupport.conf` с `keys/azsupport.pub`, пакет `azsupport` в
`/usr/local/azsupport`, релизы `azsupport-fbsd15-amd64v3` и `-v2` (`-amd64-v3` и `-v2` до
07.12.2026); с тех пор — aZBSD, во всех технических именах строчными azbsd (aZ, 12.12.2026). Ключ
тот же. Сервер azsupport переходит на azbsd так (в его `azsupport.conf` — url релиза, не снимка):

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

`azsupport.conf` и ключ `azsupport.pub` остаются, репозиторий azsupport выключен (`enabled: no`): путь
назад — `enabled: yes` и `pkg update -f -r azsupport`.

`sha256` даёт `2620217e69f7bf680f4e78d51fd2135bb55dbd8709fa0b78cd217975a801c4e6`. `pkg update -f`
выходит с 0 и тогда, когда подпись не сходится («Invalid signature, removing repository.»):
`pkg rquery` называет пакет, только если каталог на месте. `pkg upgrade` берёт каждый пакет
azsupport из azbsd, где его библиотеки — пакеты `azbsd-<библиотека>` в `/usr/local/azbsd` (ниже);
службы до перезапуска работают на прежних библиотеках. `pkg delete azsupport` затем удаляет
`/usr/local/azsupport`, когда ничто его не тянет: что ещё тянет, сначала покажут `ldd` программ,
собранных на сервере (и всех ELF-файлов пакетов и из `/usr/local`), пути запуска (RPATH, RUNPATH) и процессы
с его файлом в памяти (`procstat -v`); сервер, который собирает PHP через `azsupport-ports.sh` форка
azsupport/php-src (`phpXY-static`), оставляет `azsupport`, пока этот скрипт не собирает против
`/usr/local/azbsd/static`:

```sh
pkg delete azsupport
```

### Сервер после разделения библиотек

После разделения (aZ, 26.11.2026: каждая библиотека azbsd — свой порт) разделяемые
библиотеки `/usr/local/azbsd` — отдельные пакеты `azbsd-<библиотека>` (`azbsd-libxml2`,
`azbsd-icu`, ...), в `azbsd-services` — триггер служб, в `azbsd` — только статическое
дерево, `fontconfig` — из `x11-fonts/fontconfig` этого дерева, а `/usr/local/azbsd/bin/pkg-config`
больше нет (сборки делают свой).

В пакете `azbsd` остаётся только статическое дерево, которое ни одному пакету не нужно для
работы: сервер, который собирает PHP через `azbsd-ports.sh` (`phpXY-static`), сначала
оставляет его от `pkg autoremove`:

```sh
pkg set -y -A 0 azbsd
```

Каждый сервер получает их одним обновлением:

```sh
pkg update -f -r azbsd
pkg upgrade -r azbsd
pkg autoremove -n
```

`pkg upgrade` обновляет наши пакеты и ставит пакеты библиотек, с которыми они линкуются, и
`azbsd-services`; каждый файл старого пакета `azbsd` (библиотека, её заголовки, `.pc`,
`*-config`, её манифест и лицензии, триггер) переходит в свой новый пакет в той же транзакции,
а `bin/pkg-config` уходит. `pkg autoremove -n` только показывает, что больше ничему не нужно.

На сервере, который не собирает PHP через `azbsd-ports.sh`, `pkg autoremove` затем удаляет
пакет `azbsd` (статическое дерево) вместе с остальным, что он показал:

```sh
pkg autoremove
```

Официальный `fontconfig`, если он уже стоит, остаётся официальным (pkg держит репозиторий
установленного пакета, `CONSERVATIVE_UPGRADE`); наш вместо него:

```sh
pkg install -y -r azbsd fontconfig
```

Если pkg откажется обновлять из-за файла старого `azbsd`, который есть в новом пакете,
старый пакет удаляется первым (пакеты, которые линкуются с его библиотеками, остаются, а
обновление возвращает библиотеки; сервер с `azbsd-ports.sh` затем снова ставит статическое дерево, `pkg install -y -r azbsd azbsd`):

```sh
pkg delete -f -y azbsd
pkg upgrade -y -r azbsd
```

Затем службы, которые называет триггер (в конце обновления он печатает команды перезапуска
тех, что включены в rc.conf), и проверки зависимостей и файлов:

```sh
pkg check -d -a
pkg check -s -a
```

Назад на снимок до разделения (имя ниже — пример: взять один из релизов):

```sh
sed -i '' -E 's#/releases/download/[^"]*"#/releases/download/azsupport-fbsd15-amd64-v3-20261118-0412"#' /usr/local/etc/pkg/repos/azbsd.conf
pkg delete -f -y `pkg query -g '%n' 'azbsd-*'`
pkg update -f -r azbsd
pkg upgrade -f -r azbsd
```

Обновление будет проверяться в ВМ FreeBSD workflow `upgrade-test.yml` (его ещё нет в дереве:
правка `.github/workflows/` ждёт aZ) скриптом
[`tools/upgrade-check.sh`](tools/upgrade-check.sh): пакеты сервера, поставленные из релиза,
обновляются одной транзакцией до репозитория ветки и проверяются; ещё раз — с оставленным
статическим деревом.

Каждая публикация ещё и сохраняет весь репозиторий — каталог и все пакеты — релизом,
который потом не меняется: `azbsd15.1-amd64v3-<ГГММДДЧЧММ>` (UTC, время публикации;
`amd64v2-` для x86-64-v2; до 07.12.2026 — `azsupport-fbsd15-amd64-v3-<ГГГГММДД>-<ЧЧММ>`), <!--n:snapshots_last-->последние 31<!--/n--> на каждый уровень
([релизы](https://github.com/azsupport/ports/releases),
[`tools/release-snapshot.sh`](tools/release-snapshot.sh)); в самом релизе — только пакеты
его каталога: GitHub держит в релизе не больше 1000 файлов. Сервер возвращается к снимку
по его url (имя ниже — пример: возьмите один из релизов), а `pkg upgrade -f` ставит пакеты azbsd такими, как
они там, и более старые версии тоже:

```sh
sed -i '' -E 's#/releases/download/[^"]*"#/releases/download/azbsd15.1-amd64v3-2612141200"#' /usr/local/etc/pkg/repos/azbsd.conf
pkg update -f -r azbsd
pkg upgrade -f -r azbsd
```

и обратно к релизу:

```sh
sed -i '' -E 's#/releases/download/[^"]*"#/releases/download/azbsd${VERSION_MAJOR}.${VERSION_MINOR}-amd64v3"#' /usr/local/etc/pkg/repos/azbsd.conf
pkg update -f -r azbsd
pkg upgrade -r azbsd
```

`priority: 100`: для пакета, который есть в обоих (`curl`), pkg предпочитает azbsd
репозиторию FreeBSD. `pkg update -r azbsd` отказывается от каталога, подпись которого не
проверяется. В `ffmpeg` из azbsd нет разделяемых библиотек официального пакета
(`libavcodec.so`, … в `/usr/local/lib`): если они нужны другому пакету
(`pkg info -r ffmpeg`), оставьте официальный пакет. Библиотеки azbsd (`libxml2`, `icu`,
`png`, …; `libimagemagick6`, `libimagemagick7`, `graphicsmagick`) с 14.12.2026 — с файлами в
`/usr/local`, на месте официальных пакетов (порты библиотек — под их именами; `graphicsmagick` — с
17.12.2026 под именем своего порта строчными), с тем, что берут наши пакеты
(aZ, 14.12.2026: официальные пакеты им не мерило): официальный пакет, который линкуется с
`libicuuc.so.76`, `libgd.so.6`, `libasprintf`, `libgmpxx` или `libturbojpeg`, с ними не
работает.

PHP 7.4 с модулями:

```sh
pkg install -r azbsd php74 apache24-php74 php74-opcache php74-gd php74-mbstring php74-openssl-legacy
```

PHP 8.3 с модулями (ставится рядом с 7.4: свои `etc/php83`, `lib/php/20230831`, `include/php83`):

```sh
pkg install -r azbsd php83 apache24-php83 php83-opcache php83-gd php83-mbstring php83-openssl-legacy
```

PHP 8.1 с модулями (так же рядом: `etc/php81`, `lib/php/20210902`, `include/php81`):

```sh
pkg install -r azbsd php81 apache24-php81 php81-opcache php81-gd php81-mbstring php81-openssl-legacy
```

PHP 5.6 с модулями (так же рядом: `etc/php56`, `lib/php/20131226`, `include/php56`):

```sh
pkg install -r azbsd php56 apache24-php56 php56-opcache php56-gd php56-mbstring php56-openssl-legacy
```

PHP 8.2 с модулями (так же рядом: `etc/php82`, `lib/php/20220829`, `include/php82`):

```sh
pkg install -r azbsd php82 apache24-php82 php82-opcache php82-gd php82-mbstring php82-openssl-legacy
```

PHP 8.4 с модулями (так же рядом: `etc/php84`, `lib/php/20240924`, `include/php84`):

```sh
pkg install -r azbsd php84 apache24-php84 php84-opcache php84-gd php84-mbstring php84-openssl-legacy
```

Программы:

```sh
pkg install -r azbsd curl ffmpeg imagemagick67 mc
```

yt-dlp: его пакеты Python и `node24` тоже есть в репозитории (aZ, 26.11.2026):

```sh
pkg install -r azbsd yt-dlp
```

gallery-dl — тоже на пакетах Python из репозитория (aZ, 04.12.2026):

```sh
pkg install -r azbsd gallery-dl
```

`ffmpeg` собран с кодировщиком AAC `libfdk_aac` (`--enable-nonfree`, для форматов
старых сайтов с `-c:a libfdk_aac`; [`files/ffmpeg-nonfree.conf`](multimedia/ffmpeg/files/ffmpeg-nonfree.conf)).
FFmpeg называет такую сборку нераспространяемой; пакет лежит в репозитории под
ответственность владельца, пока nonfree-часть не уйдёт (переход на открытые библиотеки).

php-fpm 7.4:

```sh
pkg install -r azbsd php74-fpm
sysrc php74_fpm_enable=YES
service php74_fpm start
```

## База уязвимостей

`pkg audit` (и ежедневный `periodic security`, 410.pkg-audit) судит установленные пакеты по базе
уязвимостей FreeBSD, vuxml. Для пакетов этого репозитория она в двух случаях неверна, поэтому этот
репозиторий публикует свою базу: каждый день из vuxml FreeBSD её делает
[`.github/workflows/vuxml.yml`](.github/workflows/vuxml.yml) скриптом
[`tools/vuxml/build.py`](tools/vuxml/build.py):

- **Наши форматы версий.** У некоторых пакетов здесь дата в версии записана как ГГММДД там, где у
  FreeBSD ГГГГММДД или ГГГГ.ММ.ДД: yt-dlp `261123` вместо `2026.11.23`, cpu-microcode-amd `260926`
  вместо `20260926`, luajit-openresty `2.1.261117` вместо `2.1.20261117` и остальные, у кого в
  версии дата. Каждая запись такого пакета сохраняет диапазоны FreeBSD для старого формата и
  получает те же диапазоны, переведённые в новый; форматы разделены одной версией (`100000` у
  yt-dlp, `10000000` у даты из 8 цифр), так что сервер судится верно и до перехода его пакетов на
  новый формат, и после.
- **Наши патчи.** Когда каждую CVE записи для нашего пакета закрывает патч этого дерева (в `files/`
  его порта), запись больше не помечает наши сборки с этим патчем: её диапазон для пакета
  кончается перед нашей первой сборкой с ним, как в
  `<range><ge>0</ge><lt>3.12.16_26112621</lt></range>` (ревизия наших пакетов — время их сборки,
  ГГММДДЧЧ). CVE закрыта, когда её закрывает патч (этого дерева, форка azsupport/php-src,
  официального порта) или наш разбор нашёл, что пакет не затронут; первая сборка с патчем берётся
  из публикаций. Запись хотя бы с одной не закрытой нами CVE остаётся как есть.
- **Наши имена.** Пакет, названный здесь иначе, чем во FreeBSD, получает записи своего имени
  FreeBSD ([`tools/vuxml/aliases.tsv`](tools/vuxml/aliases.tsv)): apache24-phpXY — записи mod_phpXY,
  phpXY-fpm и phpXY-cgi — записи phpXY, virtualbox72 — записи virtualbox-ose-72,
  elasticsearch68 и kibana68 — записи elasticsearch6 и kibana6, и остальные;
  наш nginx, ветка mainline, — записи nginx-devel в своей эпохе 4 (`<lt>1.31.10</lt>` для него —
  `<ge>0,4</ge><lt>1.31.10,4</lt>`), а записи стабильного nginx FreeBSD (эпоха 3) судят только
  официальный пакет.
- **Библиотеки в azbsd.** Запись о библиотеке, встроенной в пакет azbsd (curl, libssh2,
  nghttp2, zstd, libxml2 и остальные из `files/deps.conf`), помечает сборки azbsd, чья
  встроенная версия в диапазоне: версии каждой опубликованной сборки читаются из её `VERSIONS`
  ([`tools/vuxml/azbsd-libs.py`](tools/vuxml/azbsd-libs.py); файл `azbsd-libs.tsv`
  релиза).
- **Открыто у нас.** Часть записей FreeBSD закрывает ревизией своего порта (`<lt>6.0_7</lt>`); наша
  ревизия — метка сборки, и pkg наши сборки этой версии не помечает никогда. Когда CVE такой записи
  у нас в базе открыта для нашего пакета, запись помечает все наши сборки этой версии.

Все остальные записи — записи FreeBSD как есть, а у каждого изменения в файле рядом комментарий
`aZsupport.com: ...` с причиной. Перед публикацией файл проверяется самим pkg
([`tools/vuxml/check.sh`](tools/vuxml/check.sh)): `pkg version -t` на каждом сравнении скрипта и
`pkg audit -f` версий каждого изменённого пакета, в обоих форматах, против исходного файла. Ссылки,
которые печатает `pkg audit`, ведут на записи FreeBSD.

Файл: `https://github.com/azsupport/ports/releases/download/vuxml/vuln.xml.xz` (релиз
[`vuxml`](https://github.com/azsupport/ports/releases/tag/vuxml)). Сервер берёт его вместо файла
FreeBSD одной строкой `/usr/local/etc/pkg.conf`; дальше его скачивает `pkg audit -F`, а с
`security_status_pkgaudit_expiry=0` в `/etc/periodic.conf` ежедневный `periodic security` скачивает
его каждый день (по умолчанию — когда копия старше 2 дней):

```sh
grep -q '^VULNXML_SITE' /usr/local/etc/pkg.conf || echo 'VULNXML_SITE = "https://github.com/azsupport/ports/releases/download/vuxml/vuln.xml.xz";' >> /usr/local/etc/pkg.conf
sysrc -f /etc/periodic.conf security_status_pkgaudit_expiry=0
pkg audit -F
```

### Наши бюллетени в формате OSV

Что наши исправления закрывают раньше апстрима, публикуется бюллетенями в формате
[OSV](https://ossf.github.io/osv-schema/): запись на уязвимость, которую в наших пакетах закрывает патч этого дерева или
форка azsupport/php-src, или которой больше нет в модуле настоящей экосистемы, вшитом в наш пакет, потому что мы
поставили на его место исправленную версию (модули npm Rocket.Chat). У каждой записи номер `AZBSD-<год>-<номер>`,
выданный один раз и навсегда; номера CVE и GHSA, о которых она, — в `upstream`; наши пакеты — в экосистеме `aZBSD` (их
имена `pkg`, наши версии, `fixed` — наименьшая наша версия, увиденная опубликованной с исправлением), вшитый модуль — в
своей экосистеме; доказательство дат — в `database_specific`: файлы патчей и откуда они, день, когда исправление пришло в
это публичное дерево, первый снимок каждого уровня с ним, ветка апстрима, которую мы собираем, и её последний выпуск, и
дни, когда исправили Debian, Ubuntu и FreeBSD. Запись остаётся, когда апстрим позже исправляет уязвимость; запись,
исправление которой мы больше не заявляем, получает `withdrawn`. Каждая запись перед публикацией проверяется по
JSON-схеме OSV; префикс `AZBSD` и экосистема `aZBSD` в OSV не зарегистрированы.

Релиз [`osv`](https://github.com/azsupport/ports/releases/tag/osv) этого репозитория обновляется каждый день: `all.zip`
(все записи; без сжатия, поэтому одни и те же байты, где бы ни был собран), `modified_id.csv` (новейшие изменения
первыми), `index.tsv` (запись, её порты и пакеты) и `README.md` (поля). На сайте [azsupport.com](https://azsupport.com/osv)
— тот же `all.zip` и каждая запись по адресу `/osv/<ID>.json`, ссылками со страницы каждого порта. Собирает и публикует
их задание `osv` в [`.github/workflows/vuxml.yml`](.github/workflows/vuxml.yml).

## Как собирается

### tools/build.sh

[`tools/build.sh`](tools/build.sh) собирает пакеты фреймворком портов той машины, на
которой запущен, от root на FreeBSD: в ВМ FreeBSD 15.1 workflow или на сборочном
сервере FreeBSD.

```sh
git clone https://github.com/azsupport/ports.git
cd ports
sh tools/build.sh
sh tools/install-php.sh 7.4
sh tools/check-php.sh 7.4
```

Только некоторые порты (с портами этого дерева, которые им нужны), заново и тогда,
когда их пакет уже есть, другой уровень, дерево портов сборочного сервера:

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

Что он делает, по логике poudriere:

- официальное дерево на закреплённом коммите (git, глубина 1) в `work/freebsd-ports`,
  переиспользуется, когда оно на этом коммите (`AZBSD_PORTSDIR`: дерево берётся как есть,
  с предупреждением, если оно на другом коммите), это дерево — `OVERLAYS` поверх него;
- `work/make.conf` из [`tools/make.conf.in`](tools/make.conf.in) — make.conf серверов
  aZ и aZBSD в стиле style.Makefile(5), в трёх частях (`tools/make-conf.sh`): 1 — мир, ядро
  и порты; 2 — только мир и ядро; 3 — только порты, их читает `AZBSD_BUILD` (здесь `ports`;
  правка части 3 пересобирает порты, а не мир, части 2 — мир, а не порты) (`CPUTYPE` уровня, `CFLAGS=-O3 -pipe -fno-strict-aliasing`,
  защиты фреймворка — как в базе FreeBSD 15.1 и больше (aZ, 25.11.2026):
  `SSP_CFLAGS=-fstack-protector-strong -fstack-clash-protection`, `WITH_PIE`, `WITH_RELRO`,
  `WITH_BIND_NOW`, `WITH_FORTIFY` (`-D_FORTIFY_SOURCE=2`), те же флаги в `tools/*-build.sh`; без
  `-fcf-protection`: у FreeBSD нет CET для программ; `COPTFLAGS=-O3 -pipe` и `KERNCONF=az.st`
  — для ядра серверов; `JPEG_PORT=graphics/mozjpeg`; `DEFAULT_VERSIONS+=mysql=10.11m
  perl5=5.42 php=8.3 python=3.12 ruby=3.4 ssl=base` — клиент `mariadb1011-client` для
  портов с `USES=mysql`, а порт не меняют ни умолчания закреплённого дерева, ни то, что
  установлено на машине; `OPTIONS_SET=GSSAPI_NONE` и снятый `GSSAPI_BASE` — без Kerberos
  базы, которого на серверах нет; `OPTIONS_UNSET` для X11, Wayland, GUI, DBus, CUPS,
  отладки, DTrace, тестов, документации, man-страниц и переводов (NLS, с 16.11.2026)) с путями
  прогона, отдаётся make как `__MAKE_CONF`: `/etc/make.conf` сборочного сервера не
  читается и не меняется, а сохранённые там `make config` опции на сборку не влияют
  (свой `PORT_DBDIR`);
- очередь: порты и порты этого дерева, которые им нужны (origin из их `*_DEPENDS`,
  которые наши), каждый после тех, что ему нужны;
- порт, у origin которого в репозитории есть пакет с тем же `azbsd_hash`, заново не
  собирается (инкрементальная сборка; [Версии и пересборки](#версии-и-пересборки)),
  если нет `--force`; упавший порт останавливает порты, которым он нужен (пропущены, с
  причиной);
- каждый порт — в своём chroot (`work/ch/<ключ>`, aZ 11.11.2026), который делается для
  него за секунды и разбирается после него, чем бы сборка ни кончилась: базовая система
  машины только для чтения (nullfs `/bin`, `/sbin`, `/lib`, `/libexec`, `/usr/bin`,
  `/usr/sbin`, `/usr/lib`, `/usr/lib32`, `/usr/libexec`, `/usr/include`, `/usr/share`,
  `/usr/libdata`), копия её `/etc` (pkg, `resolv.conf`, пользователи, которых добавляют
  пакеты; без `/etc/ssh`), devfs, `/tmp`, пустой `/usr/local` и своя база pkg; это
  дерево, официальное дерево, `packages/` и репозиторий — только для чтения, по своим
  путям; дистфайлы, рабочие каталоги (`WRKDIRPREFIX`), каталог пакетов порта и
  `results/azbsd-results` — на запись. Каталоги pkg — прогона (машины, обновлённые один раз
  в начале; в chroot `pkg -U`), кэш pkg — машины, общий: официальные пакеты портов,
  которые надо собрать, скачиваются в начале, потом качает только один chroot за раз. В
  chroot официальные пакеты зависимостей порта (и те, что нужны для работы нашим пакетам,
  которые он получает) ставятся `pkg -c <chroot> install` из репозиториев FreeBSD машины
  (никогда не наших `azbsd` и `azbuild`), наши — `pkg -c <chroot> add` пакетов, собранных
  раньше, или из репозитория, в порядке очереди (`-f` — на место официального пакета с
  тем же именем); потом `make clean package` в нём (`chroot`, окружение входа root с
  make.conf прогона и `AZBSD_CPUTYPE`) с `USE_PACKAGE_DEPENDS_ONLY=yes` (из исходников
  собирается только сам порт); его лог и время, с временем его chroot и зависимостей
  (строка `chroots:` в сводке). Ни одна сборка не трогает `/usr/local` машины: проверки
  после прогона видят только то, что ставят сами;
- инструменты сборки из `AZBSD_TOOLS_OFFICIAL` в `tools/build.sh` (`lang/python3`,
  `lang/python312`, `lang/perl5.42`, `devel/meson`, `devel/ninja`, `devel/gmake`, `devel/pkgconf`,
  `lang/rust`, `devel/autoconf`, `devel/autoconf-switch`, `devel/m4`, `devel/binutils`,
  `www/py-requests`) берутся из официальных пакетов
  FreeBSD, даже когда origin есть в этом дереве (aZ, 11.11.2026: наши Python и Perl
  линкуют библиотеки azbsd, а azbsd нужны они для сборки): порт, которому такой нужен только
  для сборки (`FETCH_`, `EXTRACT_`, `PATCH_`, `BUILD_` или `PKG_DEPENDS`), получает в
  chroot официальный пакет, и хеш нашего порта в его `azbsd_hash` не входит; порт, который
  с ним работает (`LIB_` или `RUN_DEPENDS`) или собирает расширение для него (`FLAVOR`
  `py*`), получает наш (`results/hashes.txt` называет инструменты, которые порт получает
  официальными); automake (`devel/automake`) — наш, официальный порт как есть:
  `Mk/Uses/autoreconf.mk` нового пина может требовать automake, которого в официальных
  пакетах ещё нет (19.11.2026: `automake>=1.20`, без него упал azbsd), и работает с
  нашим autoconf;
- до `AZBSD_JOBS` портов одновременно (по умолчанию 4), волнами: волна — порты, у которых
  все нужные им порты этого дерева готовы, первыми — самые большие, каждый в своём
  chroot, со своим логом и своим каталогом пакетов (два пакета с одними файлами,
  `php84-mysqlnd` и `php84-mysqlnd-openssl`, собираются рядом); сводка — в порядке
  очереди; `results/waves.txt`. `AZBSD_JOBS=1` — порт за портом, как раньше; `AZBSD_DRYRUN=1` —
  только показать волны прогона, ничего не собирая (порты, которым нужна библиотека azbsd,
  решаются после сборки её порта, если его надо собирать);
- `AZBSD_PLAN=1` (вход `plan` workflow) — план прогона, чтобы дёшево проверить его решения:
  порты библиотек (`AZBSD_LIB`, и `x11-fonts/fontconfig`) и нужные им порты собираются, если их
  надо собирать (порты, которым нужна библиотека, решаются по интерфейсу её нового пакета), все
  остальные порты только решаются — взять из
  репозитория или собрать и почему (строки `PLAN` сводки, `results/plan.txt`), не
  собираясь; собранное попадает в репозиторий (библиотеки — чтобы следующий прогон их взял);
  без проверок, никогда не публикуется;
- статическое дерево azbsd (`/usr/local/azbsd/static`, пакет `azbsd`) заморожено с 14.12.2026,
  и ни один порт от него не зависит; правила для него остаются: оно было бы в chroot только у
  порта, чьи зависимости называют его файл (от `azbsd/azbsd`), а слинковать его архивы в свой
  пакет мог бы только порт с `AZBSD_STATIC_LIBS` ([Версии и пересборки](#версии-и-пересборки));
- порт библиотеки собирается для `/usr/local`, где стоят пакеты нужных ей библиотек, в stage
  своего рабочего каталога (`DESTDIR`), как любой порт (до 14.12.2026 — от root, `NEED_ROOT`,
  прямо в `/usr/local/azbsd` своего chroot);
- `AZBSD_CONFIGURE_CHECK=1`, проверка configure: после сборки каждого порта PHP (ядра,
  `apache24-phpXY`, все модули, и PECL, и те, что собирает clang), и тогда, когда сборка
  упала после своего configure, — ещё раз `make configure` в своём рабочем каталоге,
  тем же компилятором, с ошибками C из GCC 14+ и clang 16+ как предупреждениями
  (`-Wno-error=implicit-function-declaration` и подобные, сколько их знает компилятор,
  в `CFLAGS_<arch>`, которую фреймворк добавляет к `CFLAGS` порта: ничего в `Mk/` и ни
  один хэш не меняется), и [`tools/configure-check.sh`](tools/configure-check.sh)
  сравнивает оба: результат каждого `checking` в `config.log` (с ошибкой компилятора
  теста в строгом), `main/php_config.h` или `config.h` модуля, переменные
  сгенерированного `Makefile`. Разница — тест configure, результат которого зависит от
  этих ошибок (printf без `<stdio.h>` в тесте «if using GNU libiconv» `ext/iconv`:
  `php74-iconv` без `-liconv` и `ICONV_SUPPORTS_ERRNO`), у пакета — строгий результат;
  `results/configure-check.txt` и раздел отчёта; порты, которые прогон берёт из
  репозитория, не конфигурируются (`--force` — все порты PHP);
- репозиторий (`--repo <каталог>`, по умолчанию `work/repo`): по пакету на origin, новые
  на место старых, `pkg repo`, подпись ключом из `AZBSD_PKG_KEY_FILE` и проверка
  ([`tools/pkg-repo-sign.sh`](tools/pkg-repo-sign.sh));
- результаты в `results/`: `summary.txt` (строка на порт, в конце `result: OK` или
  `result: FAIL (...)`), `queue.txt`, `hashes.txt`, `waves.txt`, `logs/`
  (`logs/chroots.log`: каталоги pkg и официальные пакеты, скачанные в начале),
  `azbsd-interface.txt` и `abi-check.txt` (библиотеки), `plan.txt` (`AZBSD_PLAN`),
  `configure-check.txt` (`AZBSD_CONFIGURE_CHECK`).

### Версии и пересборки

Как у poudriere: каждый порт, который прогон собирает, получает `AZBSD_STAMP` (час начала
прогона, `yymmddhh` UTC) как `PORTREVISION`, чтобы каждая сборка была для pkg
обновлением (`php74-7.4.33_26110817`), и `AZBSD_HASH`, который попадает в пакет
аннотацией `azbsd_hash` (`pkg info -A php74`): SHA-256 файлов порта (с файлами его
`MASTERDIR`, его `EXTRA_PATCHES` и `AZBSD_HASH_FILES` в этом дереве: файлы каталога другого
порта, которые читает его сборка, — у `graphics/imagemagick6` это `imagemagick.conf` и
`policy.xml` из `graphics/imagemagick7`), makefile из `Mk/` этого дерева, которые он
читает (`Mk/bsd.overlay.mk`;
`Mk/Uses/php.mk` — только у портов PHP), официального коммита, уровня,
частей 1 и 3 и путей `tools/make.conf.in` (не части 2, только мира и ядра, и не
комментариев) и способа сборки (`builder chroot`: каждый порт в своём chroot; ради
этого все порты один раз пересобраны, 11.11.2026), и `azbsd_hash` каждого порта этого
дерева, который ему нужен (но не инструмента сборки, который он получает официальным,
`AZBSD_TOOLS_OFFICIAL`: официальный коммит уже в его хеше). Порт, чей пакет в репозитории
с тем же `azbsd_hash`, заново не собирается; изменение порта пересобирает его и все порты,
которым он нужен (изменение порта библиотеки — порты, которые её используют, когда изменился
её интерфейс: ниже). Файлы, которые порт
перечисляет в `AZBSD_HASH_NOT_FOR_DEPENDENTS` (ставятся и нужны только при работе), входят
в его собственный `azbsd_hash`, но не в хеш портов, которым он нужен, и не в хеш его
slave-портов: изменение блока php.ini, скрипта профилей, rc.d-скрипта или pkg-message
`lang/php74` пересобирает `php74`, а не модули и `apache24-php74` (pkg берёт зависимость по
имени, не по версии). Ревизии руками не поднимаются.

Каждая библиотека azbsd — свой порт (aZ, 26.11.2026); он пересобирается, когда в нём меняется
что угодно: его Makefile (со строками `deps.conf` этой библиотеки как они есть), `Makefile.lib` и
`Makefile.common` из `azbsd/azbsd`, `Mk/bsd.overlay.mk`, инструменты, которые он называет, его
`files/deps/<библиотека>-*` и файлы `files/curl` только этой библиотеки, файлы её официального
порта (`AZBSD_HASH_OFFICIAL`) и хеши интерфейсов нужных ей библиотек. Порт, который зависит
от порта библиотеки, берёт в свой `azbsd_hash` не хеш этого порта, а интерфейс библиотеки и
нужных ей (aZ, 12.11.2026: как FreeBSD и Debian, которые не пересобирают зависимых от
разделяемой библиотеки ради исправления внутри неё). Интерфейс библиотеки берётся из сборки её
порта: [`tools/azbsd-build.sh`](tools/azbsd-build.sh) `--lib` пишет её манифест в её пакет
(`/usr/local/share/azbsd/interface/<библиотека>.txt`) по тому, что поставила её
сборка в свой stage: её заголовки, файлы `.pc`, скрипты
`*-config`, файлы cmake и прочие с их SHA-256, SONAME её разделяемых библиотек, её версию, хеш
её функции сборки (`s_` из `tools/azbsd-build.sh`, `lib_` из `files/curl/build-libcurl.sh`:
её опции configure и cmake) и библиотеки azbsd, которые ей нужны (`NEEDED` её разделяемых
библиотек, `Requires` и `-l` её файлов `.pc`, строки `#include` её заголовков), — это должны
быть библиотеки её строки `needs` и то, что нужно им (иначе её сборка падает); в каждом
манифесте строка `prefix /usr/local` (до 14.12.2026 — только у `x11-fonts/fontconfig`, у
остальных `prefix /usr/local/azbsd`).
[`tools/azbsd-interface.sh`](tools/azbsd-interface.sh) делает из манифеста хеш интерфейса
(без хешей архивов) и хеш содержимого, и замыкание того, что библиотеке нужно. Порт берёт хеш
интерфейса каждой библиотеки из замыкания тех, от чьих портов он зависит для сборки
(`libxml2.so:textproc/libxml2` — libxml2 и libiconv, которая нужна
libxml2); та, что нужна ему только для работы, считается по имени её пакета. Поэтому исправление
внутри кода библиотеки (те же заголовки, файлы `.pc`, SONAME, версия и опции) пересобирает только
её порт; новая версия, изменённый заголовок или `.pc`, новый SONAME или изменённая опция
пересобирают порты, которые используют эту библиотеку. Хеши портов, которым нужна библиотека,
считаются, когда готов её порт: сразу, если её пакет в репозитории с тем же `azbsd_hash`,
после его сборки, если он собирается (порты библиотек — первый этап); пакет библиотеки
без манифеста собирается заново.

Статическое использование: статическое дерево (`/usr/local/azbsd/static`) — пакет `azbsd`,
со своими манифестами (`static/share/azbsd/interface`), заморожен с 14.12.2026: ни один порт
этого дерева от него не зависит (до того `graphics/libimagemagick7` и `graphics/GraphicsMagick`
собирали по нему свои статические библиотеки для PHP, собираемого на сервере). Порт, который
собирался бы по нему, называет в `AZBSD_HASH_LIBS` библиотеки статического дерева, чьи
интерфейсы берёт его хеш, а порт, который бы их линковал, называет их в `AZBSD_STATIC_LIBS`
(в его `azbsd_hash` идёт хеш содержимого этих библиотек, с архивами);
[`tools/check-tree.sh`](tools/check-tree.sh) требует `AZBSD_STATIC_LIBS` от порта, чьи
зависимости называют файл статического дерева, и только у такого порта это дерево есть в chroot.

Файлы каталога другого порта, которые читает сборка:
[`tools/check-tree.sh`](tools/check-tree.sh) вычисляет через `make` пути, которые
makefile этого дерева, читаемые портом, называют от его каталога вверх
(`${.CURDIR:H}...`, `${.CURDIR}/..`: значение переменной такой строки, чтобы не считалась
ветка, которая не выполняется, или выражение строки цели); путь вне его каталога, `Mk/` и
`tools/`, которого нет в его хеше (его `MASTERDIR`, `FILESDIR`, `PATCHDIR`, `PKGDIR`,
`DISTINFO_FILE`, `EXTRA_PATCHES`, makefile, которые он читает, `AZBSD_HASH_FILES`), — FAIL:
порт называет его в `AZBSD_HASH_FILES`. Два таких чтения не попадают ни в какой пакет и в хеши
не входят: `azbsd/azbsd/files/deps.conf` (`AZBSD_DEPS_CONF` из `azbsd/azbsd/Makefile.common`: только его
строка `ports`, официальный коммит, — он в основе каждого хеша) и `pkg-plist` порта
`databases/mariadb1011-client`, который сервер берёт строками `@comment`; а файлы `azbsd/azbsd/files`,
которые читает порт библиотеки (её строки `deps.conf`, её патчи), есть в его Makefile
(`AZBSD_LIB_CONF`, `AZBSD_LIB_FILES`), и его сборка их сверяет. Путь, который
скрипт из `tools/` строит сам, там не виден (`policy.xml` рядом с конфигом у
`imagemagick-build.sh`): его порт называет тоже.

Ничего не проходит незамеченным:

- после сборки порта библиотеки в прогоне, до тестов — проверка ABI каждого пакета репозитория,
  которому нужна эта библиотека ([`tools/azbsd-abi-check.sh`](tools/azbsd-abi-check.sh)):
  каждый её SONAME, нужный их файлам (`shlibs_required` pkg), есть в её новом пакете, и каждый
  неопределённый динамический символ, который они из неё берут, там определён (символы, которые
  новый пакет потерял против пакета репозитория, `nm -D`; ELF-файлы — только пакетов, которым
  нужен SONAME, потерявший символы, `readelf -d`, `nm -D`); пакет, не прошедший проверку,
  пересобирается в том же прогоне, а не собранный — убирается из репозитория
  (`results/abi-check.txt`, по части на библиотеку); так же — пакет времён до разделения
  azbsd (ему нужна библиотека порта библиотеки, а зависит он только от
  `azbsd/azbsd`), пересобрана ли библиотека в прогоне или нет;
- пакет репозитория, у которого зависимости из этого дерева в нём больше нет (убрана, как
  выше, или её порта больше нет), тоже убирается, а за ним — те, кому он нужен: pkg их не
  поставил бы («has a missing dependency»); прогон с их портами соберёт их снова;
- пакет репозитория, которому нужна разделяемая библиотека порта библиотеки, которой нет
  ни в одном пакете репозитория (его `shlibs_required` против `shlibs_provided` пакетов
  портов библиотек и манифестов их библиотек,
  [`tools/azbsd-shlibs-check.sh`](tools/azbsd-shlibs-check.sh): упал порт библиотеки, а
  пакета `azbsd` времён до разделения уже нет), убирается из репозитория, по строке
  `shlibs:` на каждый в сводке прогона: до сборок — чтобы его порт собрался в том же прогоне,
  а если его порта нет в прогоне или в этом дереве, прогон падает; после сборок — с тем, что
  сделал его порт, и прогон падает;
- тесты всех программ идут в каждом прогоне (`tools/test-programs.sh`) — с оставленными
  пакетами против новых библиотек;
- пакет, который линкует библиотеку azbsd (его `shlibs_required`), чьего порта нет среди его
  зависимостей для работы и того, что нужно им, валит прогон: pkg 2 его не поставит (нет
  shlib), его Makefile должен зависеть от порта этой библиотеки;
- `results/azbsd-interface.txt` (раздел отчёта): строка на библиотеку (её порт, собран или
  оставлен, хеш её интерфейса и замыкание), интерфейсы, изменившиеся против пакетов
  репозитория, проверка ABI и порты, оставленные по интерфейсу, когда библиотека пересобрана
  (строка `libraries:` сводки).

[`tools/install-php.sh`](tools/install-php.sh) `<версия>` ставит пакеты PHP версии из
этого репозитория, как сервер (ядро, `apache24-php74` и модули, с `php74-openssl`), а
[`tools/check-php.sh`](tools/check-php.sh) `<версия>` их проверяет
(`results/check-php-<версия>.txt`); `install-php.sh --openssl` ставит варианты с OpenSSL
на места их модулей, для `CHECK_TAG=openssl check-php.sh` (`check-php-<версия>-openssl.txt`),
а [`tools/check-variants.sh`](tools/check-variants.sh) `<версия>` ставит по одному другие
пакеты модуля с теми же файлами и проверяет каждый: redis со сжатием, gd 5.6 с T1lib,
`php74-openssl-legacy` (RC4 вместе с ssh2 в одном процессе) (`check-variants-<версия>.txt`).

### Workflow

[`build.yml`](.github/workflows/build.yml), «Build the packages of the repository azbsd»:
https://github.com/azsupport/ports/actions/workflows/build.yml, кнопка
**Run workflow**.

| Вход | Что делает |
|---|---|
| `release` | релиз FreeBSD для ВМ, `15.1` |
| `cputype` | `x86-64-v3` (по умолчанию), `x86-64-v2` или `both` (по job на каждый); на уровень и ветку — одна job за раз, уровни — параллельно (у каждого свой релиз и кэш) |
| `ports` | порты для сборки через пробел; пусто — все |
| `force` | собирать их и тогда, когда их пакет с тем же `azbsd_hash` уже есть в релизе |
| `jobs` | сколько портов собирать одновременно (`AZBSD_JOBS`, по умолчанию 4; `1` — порт за портом) |
| `configure_check` | проверка configure (`AZBSD_CONFIGURE_CHECK`, по умолчанию выключена): каждый собранный порт PHP конфигурируется ещё раз, нестрого, и сравнивается; с `force` — все порты PHP |
| `plan` | только план (`AZBSD_PLAN`, по умолчанию выключен): порты azbsd (`azbsd/*`, `x11-fonts/fontconfig`) и нужные им порты собираются, если их надо собирать, все остальные порты решаются — взять или собрать и почему (`results/plan.txt`, раздел отчёта), не собираясь; без проверок, никогда не публикуется |
| `compare_release` | (будет: входа ещё нет в workflow) сравнить пакеты azbsd релиза с пакетами прогона (по умолчанию выключен; [`tools/split-compare.sh`](tools/split-compare.sh): `results/split-compare.txt`, проверка прогона): те же файлы разделяемого и статического деревьев в новых пакетах (кроме `bin/pkg-config` разделяемого дерева — с тех пор не пакет — и SBOM `share/sbom/pc/<пакет>.pc` каждого пакета), те же заголовки и `.pc` (SHA-256), скрипты `*-config` те же, кроме каталогов их сборки, у каждой разделяемой библиотеки те же SONAME, run path (каждый каталог один раз) и экспортируемые символы и нет новых NEEDED (NEEDED только до — лишь когда ни один его символ не нужен: файлы `.la` единого дерева до), у программ статического дерева те же NEEDED и динамические символы, у каждого пересобранного порта те же `shlibs_required`, ни один пакет очереди не зависит от `azbsd/azbsd`, кроме GraphicsMagick и libimagemagick7 |
| `fork_ref` | ветка azsupport/php-src, с которой сверяется curl из azbsd (`FORK_REF` у `tools/curl-sync-check.sh`, по умолчанию `master`): правка curl и его библиотек сначала идёт в ветку форка, прогон ветки здесь, которая её несёт, называет эту ветку, и обе входят в свои основные ветки в один момент |
| `publish` | опубликовать репозиторий, когда всё собралось и все проверки прошли (по умолчанию выключено: репозиторий, который читают серверы, публикуется по слову aZ) |
| `publish_only` | вместе с `publish`: публиковать, только когда репозиторий отличается от релиза лишь пакетами этих портов (`категория/порт` через пробел: прогоны [yt-dlp из GitHub](#yt-dlp-из-github)), иначе ничего; пусто — что бы ни отличалось |
| `continuation` | ставит прогон, у которого кончилось время, для прогона, который он запускает (его номер подряд; вручную — `0`). У задачи 350 минут: после ~245 новые порты не начинаются, идущие сборки останавливаются на ~285 (`AZBSD_TIME_SOFT`, `AZBSD_TIME_HARD` у `tools/build.sh`); собранное остаётся в кэше, как и кэш порта с `AZBSD_PORT_CACHE`, чья сборка остановлена (MongoDB — дисковый кэш Bazel; черновой релиз `portcache-<уровень>-<ключ>-<прогон>`, его следующий прогон распаковывает в `portcache/`, и сборка продолжается с уже сделанного), проверки и публикация ждут, последний шаг запускает следующий прогон с теми же входами (без `force`), не больше 6 подряд; при `both` `x86-64-v2` начинается только после готового `x86-64-v3` |

Он берёт репозиторий прошлого прогона (actions/cache, сохраняется и тогда, когда прогон
упал, чтобы прогон, упавший на PHP, оставил библиотеки) и файлы релиза
`azbsd15.1-amd64<уровень>`, проверяет порты `make -V` против разреженного официального
дерева на раннере ([`tools/check-tree.sh`](tools/check-tree.sh), bmake: FAIL
останавливает прогон там), сверяет curl из azbsd с curl PHP из azsupport/php-src
([`tools/curl-sync-check.sh`](tools/curl-sync-check.sh): строки данных
`azbsd/azbsd/files/curl.conf` и `curl-deps.conf` и патчи `curl/` — с теми, что в `freebsd/` на
его master или на ветке форка из входа `fork_ref`; отличие тоже останавливает прогон там), запускает `tools/build.sh` в ВМ FreeBSD
([vmactions/freebsd-vm](https://github.com/vmactions/freebsd-vm)), проверяет, что каждая
зависимость времени выполнения каждого пакета нового репозитория — его же пакет, и `pkg` тоже
(`ports-mgmt/pkg` — порт этого дерева с 13.12.2026), и что ни один пакет
не связан с OpenSSL базы
([`tools/repo-deps-check.sh`](tools/repo-deps-check.sh); aZ, 26.11.2026: пока только
предупреждение, `results/repo-deps.txt`, строка в `results/checks.txt`), потом для каждой
версии PHP, пакет которой собран, ставит её пакеты из нового репозитория и проверяет их
(`tools/install-php.sh`, `tools/check-php.sh`; по строке в `results/checks.txt`),
отчитывается
([`tools/report.sh`](tools/report.sh): сводка прогона, аннотация на каждый упавший порт;
[`tools/runs-report.sh`](tools/runs-report.sh): отчёт в ветку `runs` azsupport/azsupport)
и публикует: сначала пакеты, каталог последним, потом убирает то, чего в репозитории
больше нет. Публикуется только подписанный каталог. Перед этим релиз, каким он есть,
сохраняется снимком целиком: снимок засчитывается, только если в нём каждый файл релиза (имя и
sha256), недостающее доливается первым, и пока его нет, ничего не публикуется; после — только что
опубликованный репозиторий становится снимком `azbsd15.1-amd64<уровень>-<ГГММДДЧЧММ>`
(файл, который не долили лимиты GitHub, — ошибка прогона, его дольёт следующая публикация),
хранятся <!--n:snapshots_last-->последние 31<!--/n--> на каждый уровень ([`tools/release-snapshot.sh`](tools/release-snapshot.sh);
сервер и репозиторий azbsd — выше). Пакеты, собранные прогоном, сохраняются по мере сборки
в черновик релиза `wip-<уровень>-<ветка>-<прогон>-<попытка>`
([`tools/runs-save.sh`](tools/runs-save.sh)); следующий прогон ветки берёт из этих
черновиков то, чего нет в его кэше, а удаляются они, когда их пакеты есть в публикации
(черновики ветки — вместе с ней, `delete-branches.yml`): один кэш теряется, когда GitHub
вытесняет его сверх 10 ГБ кэшей репозитория.

Секреты (https://github.com/azsupport/ports/settings/secrets/actions, кнопка
**New repository secret**):

| Секрет | Для чего |
|---|---|
| `PKG_SIGNING_KEY` | закрытый ключ RSA (PEM) к `keys/azbsd.pub`: попадает в ВМ только файлом, используется `pkg repo` и удаляется |
| `RUNS_TOKEN` | fine-grained токен с Contents на чтение и запись в azsupport/azsupport, для отчётов |

### Слитые ветки

[`delete-branches.yml`](.github/workflows/delete-branches.yml), «Delete merged branches»:
удаляет названные ветки (через пробел), все коммиты которых есть в main по патчу
(`git cherry`); `force` пропускает эту проверку — для ветки, чьи коммиты вошли в main
изменёнными при rebase, сверенной перед этим вручную. Работает на GitHub с токеном workflow,
потому что из песочницы, где делаются ветки, ветку на GitHub удалить нельзя (aZ, 12.11.2026:
слитые ветки удаляются без него).

### yt-dlp из GitHub

**Подмена браузера.** `--impersonate` (опция `IMPERSONATE` порта `www/yt-dlp`, включена по
умолчанию) работает сразу: yt-dlp берёт `py312-curl-cffi`
([`ftp/py-curl-cffi`](ftp/py-curl-cffi), curl_cffi 0.17) на `libcurl-impersonate.so.4` нашего
[`ftp/curl-impersonate`](ftp/curl-impersonate) (curl-impersonate 2.4.2, сборка из исходников),
который повторяет рукопожатия TLS, HTTP/2 и HTTP/3 браузеров Chrome, Edge, Firefox и Safari, — для
сайтов, которые отказывают клиенту по его рукопожатию. В нашем curl-impersonate — наше исправление
CVE-2026-144579 ([`files/bundled-curl-ssrf.patch`](ftp/curl-impersonate/files/bundled-curl-ssrf.patch):
проверка внутренних адресов в его заплатке curl пропускала 0.0.0.0/8 и IPv4 внутри адресов IPv6);
у curl-impersonate и curl_cffi на 04.12.2026 его не было. Тесты каждой публикации это проверяют:
расширение curl_cffi грузит нашу библиотеку, GET от имени Chrome, yt-dlp видит curl_cffi среди своих
обработчиков запросов, и `--list-impersonate-targets` не показывает недоступных целей.

[`yt-dlp-update.yml`](.github/workflows/yt-dlp-update.yml), «yt-dlp at the latest release
of GitHub»: раз в 6 часов на main и вручную —
https://github.com/azsupport/ports/actions/workflows/yt-dlp-update.yml, кнопка **Run
workflow**. yt-dlp следует релизам github.com/yt-dlp/yt-dlp, а не версии официального
порта (aZ, 12.11.2026); [`tools/ytdlp-update.sh`](tools/ytdlp-update.sh):

- последний релиз (не черновик и не пре-релиз) против `DISTVERSION` порта `www/yt-dlp`;
- более новый: его `yt-dlp.tar.gz` с SHA-256, которую дают API GitHub и `SHA2-256SUMS`
  релиза; патчи порта накладываются на него, как их накладывает фреймворк портов, без fuzz
  (патч, который ложится только с fuzz, делается заново, как его делает `make makepatch`;
  тот, что не ложится, останавливает обновление: коммита нет, отчёт показывает почему);
  `DISTVERSION` и `distinfo`;
- `yt-dlp-ejs`: yt-dlp берёт его скрипты только той версии, которую закрепил (major.minor
  и их SHA3-512), поэтому закреплённая версия новее `www/py-yt-dlp-ejs` (наш: wheel с PyPI,
  его скрипты выполняет node из `node24`; aZ, 26.11.2026) обновляет его: `DISTVERSION` и
  `distinfo`, wheel с PyPI, его SHA-256 — `EJS_WHEEL_HASH` yt-dlp; предупреждение, если
  `node24` старше самого старого node, с которым работает yt-dlp;
- порты проверяются `make -V` ([`tools/check-tree-ci.sh`](tools/check-tree-ci.sh), проверка
  `build.yml`), один коммит aZ пушится в main токеном прогона;
- сборка, когда в релизах нет этого yt-dlp: `build.yml` из main для `www/yt-dlp`, оба
  уровня, `publish` с `publish_only`; не пока прогон `build.yml` из main в очереди или
  идёт (запустит следующая проверка), не снова после того, как запущенный ею прогон
  прошёл, и не после трёх упавших.

`publish_only` ([`tools/publish-gate.sh`](tools/publish-gate.sh)): репозиторий прогона из
main — это релиз с кэшем прошлого прогона, опубликованного или нет, поэтому в нём могут быть
пакеты, которые aZ ещё не опубликовал. С `publish_only` релиз берёт его, только когда его
пакеты отличаются от пакетов релиза (по имени и SHA-256) лишь пакетами этих портов; иначе
ничего не публикуется, отчёт говорит об этом, а новый yt-dlp выходит со следующей
публикацией aZ (его хранит кэш прогона).

| Вход | Что делает |
|---|---|
| `dry_run` | обновление с его проверками, дифф его коммита и сборка, которую он запустил бы: ничего не пушится и не запускается (прогон другой ветки — всегда такой) |
| `pretend` | тест, с `dry_run`: `www/yt-dlp` считается этой версии, чтобы последний релиз был обновлением |
| `pretend_ejs` | тест, с `dry_run` и `pretend`: `www/py-yt-dlp-ejs` считается этой версии, чтобы закреплённая релизом версия была обновлением |

Отчёт: сводка прогона и ветка `runs` azsupport/azsupport (`ports-yt-dlp-update/`), когда он
что-то сделал, ждёт или упал. Своих секретов нет: пуш и сборка — токеном прогона.

### gallery-dl из GitHub

[`gallery-dl-update.yml`](.github/workflows/gallery-dl-update.yml), «gallery-dl at the
latest release of GitHub»: раз в 6 часов на main (03:23, 09:23, 15:23 и 21:23 UTC) и вручную —
https://github.com/azsupport/ports/actions/workflows/gallery-dl-update.yml, кнопка **Run
workflow**. gallery-dl следует релизам github.com/mikf/gallery-dl (они повторяют релизы его
основного репозитория codeberg.org/mikf/gallery-dl), а не версии официального порта (aZ,
04.12.2026);
[`tools/gallerydl-update.sh`](tools/gallerydl-update.sh):

- последний релиз (не черновик и не пре-релиз) против `DISTVERSION` порта `www/gallery-dl`;
  предупреждение, если на PyPI версия новее этого релиза;
- более новый: его sdist с PyPI, `gallery_dl-<версия>.tar.gz` (в релизах GitHub файлов нет),
  с SHA-256 и размером, которые даёт JSON PyPI для этой версии, — проверяются после
  скачивания; в нём — версия, сборка setuptools, то, что правит post-patch порта (системный
  файл конфигурации — в `/usr/local/etc`), и объявленные зависимости против зависимостей
  порта: то, чего порт взять не может, останавливает обновление (коммита нет, отчёт
  показывает почему); `DISTVERSION` и `distinfo`;
- порты проверяются `make -V` ([`tools/check-tree-ci.sh`](tools/check-tree-ci.sh)), один
  коммит aZ пушится в main токеном прогона;
- сборка, когда в релизах нет этого gallery-dl: `build-jail.yml` из main для
  `www/gallery-dl`, оба уровня, `publish` с `publish_only` (как у yt-dlp выше); не пока
  прогон `build-jail.yml` из main в очереди или идёт (запустит следующая проверка), не снова
  после того, как запущенный им прогон прошёл, и не после трёх упавших. Свои прогоны он
  узнаёт по времени: прогоны бота GitHub Actions, созданные, пока шёл прогон
  `gallery-dl-update.yml` (прогоны `yt-dlp-update.yml` — того же бота).

| Вход | Что делает |
|---|---|
| `dry_run` | обновление с его проверками, дифф его коммита и сборка, которую он запустил бы: ничего не пушится и не запускается (прогон другой ветки — всегда такой) |
| `pretend` | тест, с `dry_run`: `www/gallery-dl` считается этой версии, чтобы последний релиз был обновлением |

Отчёт: сводка прогона и ветка `runs` azsupport/azsupport (`ports-gallery-dl-update/`), когда
он что-то сделал, ждёт, предупреждает или упал. Своих секретов нет: пуш и сборка — токеном
прогона.

### Библиотеки и программы с GCC

Какие C-библиотеки `azbsd` собираются GCC 16 вместо базового clang и почему (библиотека
идёт на GCC 16, если она хотя бы на 2% быстрее на том, что делают сайты: aZ,
09.11.2026), записано в начале `tools/azbsd-build.sh`. Бенчмарк, который это измерил,
лежит в приватном репозитории вместе с тестами сборки.

Программы замерены так же, из исходников наших портов, скриптом
[`tools/prog-bench.sh`](tools/prog-bench.sh) ([`prog-bench.yml`](.github/workflows/prog-bench.yml);
медианы пяти раундов, обе сборки на одной машине GitHub Actions); с GCC 16 (aZ,
17.11.2026):

- Python 3.12 (`lang/python312`): pyperformance, 25 тестов — быстрее во всех, на 1,3–22,3%,
  медиана 14,9%; sysconfig называет компиляторы базовой системы, так что pip собирает
  расширения базовым clang;
- Redis 8.2 (`databases/redis82`): redis-benchmark — медиана на 6,3% и 5,9% быстрее на
  двух процессорах; без рантайма C++ (единственному файлу на C++ он не нужен);
- xxhash из azbsd (контрольные суммы rsync): XXH3 и XXH128 примерно на 30% быстрее.

С базовым clang, так как с ним быстрее или так же: ImageMagick 7, vips, zstd, lz4, brotli
и PostgreSQL 18 (не больше 2%); GraphicsMagick и ImageMagick 6 с GCC быстрее на одних
процессорах и не быстрее на других — остаются на clang до замера на процессорах серверов.

## Правила портов

- Порт этого дерева начинается с официального порта нужного коммита и меняет только то,
  что нужно; Makefile говорит, чем он отличается от официального и почему.
- Makefile в стиле дерева портов (табы, порядок переменных, как хочет portlint);
  скрипты для FreeBSD `/bin/sh` с утилитами базы.
- Зависимость от библиотеки azbsd — от её порта в официальном origin, как у официальных
  портов (aZ, 14.12.2026): `LIB_DEPENDS+= libxml2.so:textproc/libxml2`; её `.pc` — через
  pkgconf портов (`USES=pkgconfig`). Никогда не по файлу `/usr/local/azbsd` (такую зависимость
  `tools/check-tree.sh` не пропускает) и без пути поиска к библиотекам: они в `/usr/local/lib`
  с подсказками ldconfig. Статическое дерево `azbsd/azbsd` заморожено.
- Наши порты берут `PORTREVISION= ${AZBSD_STAMP}`: изменение порта само по себе — новая
  сборка ([Версии и пересборки](#версии-и-пересборки)).
- Пакеты сейчас собираются `make package` в ВМ;
  [poudriere](https://github.com/freebsd/poudriere) — потом, на сборочном сервере
  FreeBSD: он собирает оверлей сам, а части 1, 2 и 3 `tools/make.conf.in`
  (`tools/make-conf.sh conf <уровень>`) — его make.conf.

## Авторы и лицензии

- Это дерево (порты оверлея, его инструменты и workflow, пакеты из него и их тесты):
  [aZBSD.com](https://azbsd.com) — aZBSD, система на основе FreeBSD, из которой эти пакеты;
  [aZsupport.com](https://azsupport.com) — аренда, настройка и администрирование выделенных веб-серверов
  на FreeBSD и Linux с 2004 года, с ежемесячным сопровождением (мониторинг 24/7, обновления
  безопасности, резервные копии) для проектов, где простой стоит денег.
- Фреймворк портов FreeBSD и официальные порты, с которых начинается это дерево: мейнтейнеры портов
  FreeBSD, BSD-2-Clause.
- База уязвимостей: vuxml FreeBSD, Copyright 2003-2026 Jacques Vidrine and contributors (её лицензия
  остаётся в начале файла); изменения aZBSD.com и aZsupport.com — BSD-2-Clause.
- У каждой программы и библиотеки своя лицензия, она в пакете (`/usr/local/share/licenses/<пакет>/`);
  FFmpeg с x264 — GPL версии 2 или новее, а с `libfdk_aac` —
  несвободный (см. `ffmpeg` выше).
- MIB пакета `bsnmp-ucd` (`share/snmp/mibs/`), из net-snmp 5.9.5.2: `UCD-SNMP-MIB.txt` и
  `UCD-DISKIO-MIB.txt` — Copyright 1989, 1991, 1992 by Carnegie Mellon University, производная работа —
  Copyright 1996, 1998-2000 The Regents of the University of California, по части 1 COPYING net-snmp
  (лицензия CMU, MIT-CMU), в пакете — `share/licenses/bsnmp-ucd/net-snmp-COPYING`;
  `HOST-RESOURCES-MIB.txt` — модуль RFC 2790, Copyright (C) The Internet Society (2000), Code Component
  документа IETF под Revised BSD License IETF Trust (раздел 4.c его Legal Provisions), уведомление в
  пакете — `share/licenses/bsnmp-ucd/IETF-MIB-LICENSE.txt`.
- YouTrack Server: JetBrains, [YouTrack Server License Agreement](https://www.jetbrains.com/legal/docs/youtrack/license/)
  (бесплатно до 10 пользователей и 3 агентов); его файлов нет ни в этом дереве, ни в пакетах: `youtrack fetch`
  берёт их с Docker Hub на самом сервере.
- Файлы этого дерева, написанные для него: BSD-2-Clause, см. [LICENSE](LICENSE).
