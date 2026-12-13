[
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
{ type: install
  message: <<EOM
The Apache module of PHP 7.4 is libexec/apache24/libphp74.so; it is not
loaded by itself. To load it into an Apache instance (one PHP module per
instance), copy
  etc/apache24/modules.d/280_mod_php74.conf.sample
of the prefix to 280_mod_php74.conf in the same directory, then restart
Apache. The sample makes .php files go to PHP and adds index.php to
DirectoryIndex.

PHP reads etc/php74/php.ini and the ini files of the modules in
etc/php74/conf.d (the packages php74-<module>).
EOM
}
]
