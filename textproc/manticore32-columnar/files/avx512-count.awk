# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
# The instructions of AVX-512 in a disassembly of objdump -d (llvm-objdump; GNU objdump with
# --insn-width=16, an instruction on one line): EVEX, 0x62 the first byte after the legacy
# prefixes (in 64-bit mode 0x62 is EVEX alone). Prints their number and that of all.
{
	if (!sub(/^[ \t]*[0-9a-f]+:[ \t]+/, ""))
		next
	n = split($0, b, /[ \t]+/)
	if (b[1] !~ /^[0-9a-f][0-9a-f]$/)
		next
	t++
	i = 1
	while (i <= n && b[i] ~ /^(f0|f2|f3|2e|36|3e|26|64|65|66|67)$/)
		i++
	if (b[i] == "62" && b[i + 1] ~ /^[0-9a-f][0-9a-f]$/)
		c++
}
END {
	print c + 0, t + 0
}
