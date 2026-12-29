#
# Copyright (c) 2026 Joe Abley
#
# Permission to use, copy, modify, and distribute this software for any
# purpose with or without fee is hereby granted, provided that the above
# copyright notice and this permission notice appear in all copies.
#
# THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
# WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
# MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
# ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
# WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
# ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
# OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
#
# Where any part of this software is not protected by copyright, the
# author claims no rights in it, and anyone may use, copy, modify and
# distribute it for any purpose without restriction. The disclaimer
# above applies to it too.
#

# joksh: tests of the shell itself, not of its line editors, for faults in
# how it keeps its memory. Some of them show only in a build with
# -fsanitize=address, as one of those on GitHub is.

sh=${2:-/bin/ksh}

# check name expected script: The script must print what is expected, and
# nothing else, and exit with status 0.
check() {
	act=$($sh -c "$3" 2>&1)
	[ $? = 0 ] && [ "$act" = "$2" ] && return 0

	printf '%s: expected:\n%s\nactual:\n%s\n' "$1" "$2" \
	    "$(printf '%s\n' "$act" | head -n 20 | cut -c 1-200)"
	exit 1
}

# A ${...} with a pattern, after 40,960 bytes and after 81,920 in one word.
long='x=0123456789; for i in 1 2 3 4 5 6 7 8 9 10 11 12; do x=$x$x; done; n=ab/;'
check "long word" ok "$long"'
	[ "$x${n%/}" = "${x}ab" ] && [ "$x$x${n#a}" = "$x${x}b/" ] && echo ok'
check "long word, assigned" "ab/ ok" "$long"'
	y="$x${u:=$n}"; [ "$y" = "${x}ab/" ] && echo "$u ok"'

# More empty arguments than the bytes that echo starts with.
check "empty arguments" 2047 'set -- ""
	for i in 1 2 3 4 5 6 7 8 9 10 11; do set -- "$@" "$@"; done
	x=$(echo "$@"); echo ${#x}'

# An empty path at the start of MAILPATH.
check "empty mail path" ok 'MAILPATH=:/nonexistent; MAILPATH=; MAILPATH=:
	unset MAILPATH; echo ok'

# A command killed by a signal past the shell's own table of them.
if [ "$(uname)" = Linux ]; then
	check "real-time signal" "Unknown signal 
168" 'sh -c "kill -40 \$\$"; echo $?'
fi
