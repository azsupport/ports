#!/bin/sh
# Nagios plugin: Check FreeBSD version via bsnmpd
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

HOST=$1
COMMUNITY=${2:-public}

# Проверка аргументов
if [ -z "$HOST" ]; then
    echo "FREEBSD UNKNOWN - Usage: $0 <host> [community]"
    exit 3
fi

# Получаем значение sysDescr.0
OUTPUT=$(/usr/bin/bsnmpget -v 2 -o quiet -s "$COMMUNITY@$HOST" sysDescr.0 2>/dev/null)

if [ $? -ne 0 ] || [ -z "$OUTPUT" ]; then
    echo "FREEBSD UNKNOWN - SNMP request failed or host unreachable"
    exit 3
fi

# Извлекаем версию
VERSION=$(echo "$OUTPUT" | grep -oE '[0-9]+\.[0-9]+' | head -n 1)

if [ -z "$VERSION" ]; then
    echo "FREEBSD UNKNOWN - Could not parse FreeBSD version"
    exit 3
fi

# Сравниваем версии
STATUS=$(echo "$VERSION" | awk '
    {
        if ($1 >= 15.1) { print "OK"; exit 0 }
        else if ($1 >= 15.0) { print "WARNING"; exit 1 }
        else { print "CRITICAL"; exit 2 }
    }
')
EXIT_CODE=$?

# Формируем стандартизированный вывод для Nagios
if [ "$EXIT_CODE" -eq 0 ]; then
    echo "FREEBSD OK - $VERSION | version=$VERSION"
elif [ "$EXIT_CODE" -eq 1 ]; then
    echo "FREEBSD WARNING - $VERSION | version=$VERSION"
elif [ "$EXIT_CODE" -eq 2 ]; then
    echo "FREEBSD CRITICAL - $VERSION | version=$VERSION"
else
    echo "FREEBSD UNKNOWN - Version parsing error"
    exit 3
fi

exit $EXIT_CODE
