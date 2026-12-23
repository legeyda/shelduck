


shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/base.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/misc/log.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/event/fire.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/event/listen.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/event/stop.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/install.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/locator/is_file.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/locator/is_remote.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/locator/is_stdin.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/locator/is_stdout.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/locator/parse.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/misc/file_date.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/misc/shiftexec.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/resource/copy.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/result/assert.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/result/check.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/scope.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/string.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/str/quote.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/url.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/util.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/str/prefix.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/str/suffix.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/str/quote.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/cache/get.sh

shelduck import ./util.sh
shelduck import ./url.sh
shelduck import ./cache.sh

shelduck import ./prepare.sh

shelduck import ./import.sh
shelduck import ./compile.sh
shelduck import ./runtime/run.sh
shelduck import ./runtime/get.sh
shelduck import ./runtime/include.sh

shelduck import ./deprecated.sh

# see https://github.com/ajdiaz/bashdoc


# global vars:
# shelduck_base_url
# shelduck_import_history
#
#
#

# fun: shelduck CLIARGS...
# api: public
# env: SHELDUCK_BASE_URL
#      SHELDUCK_LIBRARY_PATH
#      SHELDUCK_URL_RULES
#      shelduck_base_url
#      _shelduck_compile_history
#      shelduck_import_url
#      shelduck_import_history
#      shelduck_run_args
shelduck() {
	bobshell_log_trace shelduck: "$@"

	bobshell_require_not_empty "${1:-}" 'shelduck: subcommad expected, see shelduck usage'
	case "$1" in

		(import|get|include) # only at runtime within scripts
			shelduck_subcommand "$@"
			;;

		(usage|run|build|resolve) # compile time
			shelduck_subcommand "$@"
			;;

		(transform) # not a command rather a compiler directive
			bobshell_die "shelduck $1 is available only in compile-time, not runtime"
			;;

		(*)
			bobshell_die "unknown subcommand $1, see shelduck usage"
			;;
	esac
}

shelduck_exe() {
	shelduck_exe_check "$@"
	shelduck "$@"
}

shelduck_exe_check() {
	unset _shelduck_exe__error
	case "${1:-}" in
		(import|include)
			# completely unsupported commands
			_shelduck_exe__error="$1"' not available when run from installed script. Source shelduck.sh instead.'
			;;
		(build|resolve|get)
			# commands with cli api: [OPTIONS] INPUT [OUTPUT], which do not support var-output
			if [ get = "$1" ]; then
				shift
				shelduck_get_cli "$@"
				shift "$_shelduck_get_cli__shift"
				shelduck_get_cli_clear
			else
				shift
			fi
			if [ $# -le 1 ]; then
				return
			fi
			for _shelduck_exe__arg; do
				:
			done
			bobshell_str_prefix "$_shelduck_exe__arg" var:
			unset _shelduck_exe__arg
			if ! bobshell_result_check; then
				return
			fi
			_shelduck_exe__error="$1"' to variable not available when run from installed script. Source shelduck.sh instead.'
			;;
		(*)
			return
			;;
	esac

	bobshell_str_quote "$@"
	bobshell_die "$_shelduck_exe__error"'
Instead source library:
. '"${SHELDUCK_LIBRARY_PATH:-${XDG_DATA_HOME:-$HOME/.local/share}/shelduck/shelduck.sh}"'
''shelduck '"$bobshell_result_1"

	unset _shelduck_exe__error
}


shelduck_subcommand() {
	_shelduck_subcommand="$1"
	shift
	set -- "shelduck_$_shelduck_subcommand" "$@"
	unset _shelduck_subcommand
	"$@"
}


# api: private
shelduck_usage() {
	printf %s 'Usage: shelduck SUBCOMMAND [ARGS...]
Commands:
    usage
    import
    resolve
    run
'
}



# global variables
# shelduck_base_url
# shelduck_compile_history ?
# shelduck_import_history ?




# shelduck_build URL [ OUTPUTLOCATOR ]
# api: public
# build -> compile -> process_imports -> compile ...
shelduck_build() {
	bobshell_log_debug shelduck_build: "$@"

	if [ $# = 1 ]; then
		set -- "$1" stdout:
	elif [ $# = 2 ]; then
		if [ - = "$2" ];  then
			set -- "$1" stdout:
		fi
	else
		bobshell_die 'shelduck build receives one or two positional arguments'
	fi


	shelduck_ensure_base_url


	# save state
	set -- "${_shelduck_compile_history:-}" "${shelduck_base_url:-}" "$@"
	unset _shelduck_compile_history shelduck_base_url


	# recursive call
	_shelduck_compile_history=
	shelduck_compile "$3"

	# restore state
	unset _shelduck_compile_history
	if [ -n "$1" ]; then
		_shelduck_compile_history="$1"
	fi
	unset shelduck_base_url
	if [ -n "$2" ]; then
		shelduck_base_url="$2"
	fi
	shift 2

	bobshell_result_assert _shelduck_build__result -- 'shelduck build failed'

	bobshell_str_prefix "$_shelduck_build__result" '#!/usr/bin/env shelduck_run'"$bobshell_newline"
	if bobshell_result_check; then
		_shelduck_build__result='#!/bin/sh'"$bobshell_newline$bobshell_result_2"
	fi

	bobshell_log_debug shelduck_build: result for "$1": "$_shelduck_build__result"

	bobshell_resource_copy var:_shelduck_build__result "$2"
	unset _shelduck_build__result
}











# fun: shelduck_event_url URL TEXT
# txt: event listener to extend shelduck core
shelduck_event_url() {
	true
}



# fun: shelduck_fetch ABSURL
# txt: prints original script without modification
# api: private
shelduck_fetch() {

	if [ $# != 1 ]; then
		bobshell_die shelduck_fetch: exactly one argument expected
	fi

	bobshell_result_set false
	bobshell_event_fire shelduck_fetch_event "$1"
	if bobshell_result_check; then
		return
	fi


	if bobshell_locator_is_remote "$1"; then
		shelduck_cache_get remote "$1"
		if bobshell_result_check; then
			return
		fi
		bobshell_resource_copy "$1" var:_shelduck_fetch__result
		shelduck_cache_put remote "$1" "$_shelduck_fetch__result"
	elif bobshell_locator_is_file "$1"; then
		shelduck_mcache_get file "$1"
		if bobshell_result_check; then
			return
		fi
		bobshell_resource_copy "$1" var:_shelduck_fetch__result
		shelduck_mcache_put file "$1" "$_shelduck_fetch__result"
	else
		bobshell_resource_copy "$1" var:_shelduck_fetch__result
	fi

	bobshell_result_set_2 true "$_shelduck_fetch__result"
	unset _shelduck_fetch__result
}
