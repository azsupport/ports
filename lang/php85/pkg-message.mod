[
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
{ type: install
  message: <<EOM
The Apache module of PHP 8.5 is libexec/apache24/libphp85.so; it is not
loaded by itself. To load it into an Apache instance (one PHP module per
instance), copy
  etc/apache24/modules.d/280_mod_php85.conf.sample
of the prefix to 280_mod_php85.conf in the same directory, then restart
Apache. The sample makes .php files go to PHP and adds index.php to
DirectoryIndex.

PHP reads etc/php85/php.ini and the ini files of the modules in
etc/php85/conf.d (the packages php85-<module>).
EOM
}
]
