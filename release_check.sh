#!/bin/sh
set -eu

shelduck_lib_src=$(curl -fsSL https://github.com/legeyda/shelduck/releases/latest/download/shelduck.sh)
eval "$shelduck_lib_src"

shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/str/quote.sh

bobshell_str_quote '1 2'
if [ "$bobshell_result_1" = "'1 2'" ]; then
	echo OK
else
	echo error
	exit 1
fi
