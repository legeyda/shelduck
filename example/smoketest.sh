#!/bin/sh
set -eu
# script used quick testing

shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/base/die.sh

shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/string.sh


shelduck_test_echo() {
	shelduck_echo_args="$*"
	if [ -z "$shelduck_echo_args" ]; then
		bobshell_die 'shelduck_echo: no args provided'
	fi
	printf %s "$shelduck_echo_args" " ($(bobshell_starts_with "$shelduck_echo_args" a && echo starts with a || echo does not start with a))"
	unset shelduck_echo_args
}
