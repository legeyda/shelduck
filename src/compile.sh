

shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/result/append.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/str/rstrip.sh

shelduck import ./parse/script.sh

# fun: shelduck_compile URL
# api: private
# env: shelduck_base_url
# env: shelduck_compile_history
# txt: exported with build
shelduck_compile() {

	bobshell_log_debug shelduck_compile: "$@"

	shelduck_parse_import_cli "$@"
	shelduck_fix_url "$shelduck_import_url"
	_shelduck_compile_url="$bobshell_result_1"
	unset shelduck_import_url

	_shelduck_compile_aliases="$shelduck_import_aliases"
	unset shelduck_import_aliases

	# # todo is _shelduck_compile_initial_base_url needed?

	# load script
	shelduck_prepare "$_shelduck_compile_url"
	bobshell_result_assert _shelduck_compile_script -- shelduck_compile: prepare failed

	shelduck_event_url "$_shelduck_compile_url" "$_shelduck_compile_script"

	shelduck_print_addition  "$_shelduck_compile_script" "$_shelduck_compile_url" "$_shelduck_compile_aliases"
	bobshell_result_assert _shelduck_compile_add_script -- print addition failed

	if [ -n "$_shelduck_compile_add_script" ]; then
		_shelduck_compile_add_script="
# additions for $_shelduck_compile_url ($_shelduck_compile_aliases)
$_shelduck_compile_add_script
# end of additions for $_shelduck_compile_url

"
fi


	if bobshell_contains "$_shelduck_compile_history" "[$_shelduck_compile_url]"; then
		_shelduck_compile_script="
# skip script $_shelduck_compile_url (already compiled)
$_shelduck_compile_add_script"
	else
		_shelduck_compile_history="$_shelduck_compile_history [$_shelduck_compile_url]"

		if bobshell_locator_is_remote "$_shelduck_compile_url" || bobshell_locator_is_file "$_shelduck_compile_url"; then
		_shelduck_compile_script='

# shelduck: script '"$1"'
'"$_shelduck_compile_script"'
# shelduck: end of script '"$1"'

'
		fi
		_shelduck_compile_script="$_shelduck_compile_script$_shelduck_compile_add_script"
	fi
	unset _shelduck_compile_add_script

	if [ -z "$_shelduck_compile_script" ]; then
		bobshell_result_set true "$_shelduck_compile_script"
		return
	fi

	# save state before recursive call
	set -- "$shelduck_base_url" "$@"

	# recursive calls
	shelduck_update_base_url "$_shelduck_compile_url"
	shelduck_do_compile "$_shelduck_compile_script"
	bobshell_result_assert _shelduck_compile_script -- process_imports failed

	# restore state
	unset shelduck_base_url
	if [ -n "$1" ]; then
		shelduck_base_url="$1"
	fi

	shift
	bobshell_log_debug shelduck_compile: result for "$*": "$_shelduck_compile_script"

	bobshell_result_set true "$_shelduck_compile_script"
	unset _shelduck_compile_script


}

shelduck_do_compile() {
	# todo assert no shelduck transform commands
	shelduck_parse_script "$1" shelduck_compile_listener
}


# fun: shelduck_compile_listener TYPE [ MORE TYPES ... ] FOUND AFTER
shelduck_compile_listener() {
	if [ $# -ge 4 ] && [ "$1" = script ] && [ "$2" = command ]; then
		# clean global state when command exit
		if   [ $# -eq 5 ] && [ "$3" = argv ]; then
			_shelduck_compile_listener__argv="$4"
		elif [ $# -eq 6 ] && [ "$3" = heredoc ] && [ "$4" = content ]; then
			_shelduck_compile_listener__stdin="$5"
		elif [ $# -eq 4 ]; then
			shift 2
			case "$_shelduck_compile_listener__argv" in
				('shelduck import '*|'shelduck get '*|'shelduck include '*)
					case "$_shelduck_compile_listener__argv" in
						('shelduck import '*)
							if bobshell_isset _shelduck_compile_listener__stdin; then
								bobshell_die 'shelduck transform: heredoc not supported for imports'
							fi
							;;
						('shelduck include '*)
							bobshell_str_rstrip "$_shelduck_compile_listener__argv"
							bobshell_str_suffix "$bobshell_result_1" ' "$@"'
							if ! bobshell_result_check _shelduck_compile_listener__argv; then
								bobshell_die 'include should receive "$@" as last argument (to ensure consistent behaviour in runtime)'
							fi
							;;
					esac

					if bobshell_isset _shelduck_compile_listener__stdin; then
						bobshell_str_suffix "$_shelduck_compile_listener__stdin" "$bobshell_newline"
						bobshell_result_check _shelduck_compile_listener__stdin || true
						shelduck_compile_command "$_shelduck_compile_listener__argv" <<EOF
$_shelduck_compile_listener__stdin
EOF
						unset _shelduck_compile_listener__stdin
					else
						shelduck_compile_command "$_shelduck_compile_listener__argv"
					fi
					unset _shelduck_compile_listener__argv
					bobshell_result_assert
					bobshell_result_set true rewrite "$bobshell_result_2" "$2"
					return
					;;
				('shelduck transform '*)
					bobshell_die "assertion failed: transforms not supported in compile phase"
					;;
				(*)
					bobshell_result_set true cancel
					;;
			esac
			unset _shelduck_compile_listener__stdin _shelduck_compile_listener__argv
		fi
	else
		unset _shelduck_compile_listener__argv _shelduck_compile_listener__stdin
		bobshell_result_set true noop
	fi
}

# fun: shelduck_compile_command COMMAND
# res: true INSERT
shelduck_compile_command() {
	shelduck_split_args "$1"
	bobshell_result_assert
	eval 'set -- '"$bobshell_result_2"

	if [ "$1" != shelduck ]; then
		bobshell_result_set false shelduck_compile_command: unsupported command "$1"
		return
	fi
	shift

	case "$1" in
		(import|get|include)
			_shelduck_compile_command__subcmd="$1"
			shift
			set -- shelduck_compile_"$_shelduck_compile_command__subcmd" "$@"
			unset _shelduck_compile_command__subcmd
			"$@"
		;;

		(*)
			bobshell_result_set_2 false "shelduck_compile_command: unsupported subcommand $1"
		;;
	esac
}

# fun: shelduck_compile_import IMPORTARGS ...
shelduck_compile_import() {
	bobshell_log_debug shelduck_compile_import: url is "$@"
	shelduck_compile "$@"
	bobshell_result_assert
}


# fun: shelduck_compile_include URL [ ARGS ]
shelduck_compile_include() {
	shelduck_get_cli "$@"
	shift "$_shelduck_get_cli__shift"
	unset _shelduck_get_cli__shift

	shelduck_do_get "$1"
	# args ignored
	bobshell_result_assert -- shelduck_compile_include: shelduck_get
}

# fun: shelduck_compile_get URL [ OUTPUT ]
shelduck_compile_get() {
	shelduck_get_cli "$@"
	shift "$_shelduck_get_cli__shift"
	unset _shelduck_get_cli__shift

	if [ $# = 1 ]; then
		set -- "$1" stdout:
	elif [ $# = 2 ]; then
		if [ - = "$2" ];  then
			set -- "$1" stdout:
		fi
	else
		bobshell_die 'shelduck_compile_get: one or two positional arguments expected'
	fi

	shelduck_do_get "$@"
	bobshell_result_assert -- shelduck_compile_get: shelduck_get

	shelduck_compile_resource "$bobshell_result_2" "$2"
}


# fun: shelduck_compile_resource VALUE LOCATOR
shelduck_compile_resource() {
	if ! bobshell_locator_parse "$2" _shelduck_compile_resource__type _shelduck_compile_resource__ref; then
		bobshell_result_set_2 false "unparseable locator: $1"
		return
	fi
	case "$_shelduck_compile_resource__type" in
		(var|stdout|file)
			set -- shelduck_compile_resource_$_shelduck_compile_resource__type "$1" "$_shelduck_compile_resource__ref"
			unset _shelduck_compile_resource__type _shelduck_compile_resource__ref
			"$@"
			;;
		(*)
			bobshell_result_set_2 false "unsupported resource type: $_shelduck_compile_resource__type"
			unset _shelduck_compile_resource__type _shelduck_compile_resource__ref
	esac
}

# fun: shelduck_compile_resource_var VALUE VARNAME
shelduck_compile_resource_var() {
	bobshell_result_set true '
'"$2"'=$(cat<<\shelduck_compile_var_74d94344_a630_425f_b575_68392b916975
'"$1"'
shelduck_compile_var_74d94344_a630_425f_b575_68392b916975
)
'
}

# fun: shelduck_compile_resource_stdout VALUE
shelduck_compile_resource_stdout() {
	bobshell_result_set true '
cat<<\shelduck_compile_var_82eb11b7_374a_4666_8c94_43e0cf2abf16
'"$1"'
shelduck_compile_var_82eb11b7_374a_4666_8c94_43e0cf2abf16
'
}

# fun: shelduck_compile_resource_file VALUE FILENAME
shelduck_compile_resource_file() {
	bobshell_str_quote "$2"
	bobshell_result_set true '
cat > '"$bobshell_result_1"' <<\shelduck_compile_var_5c7ba5b2_8c31_4235_adb1_6928f5e59ab1
'"$1"'
shelduck_compile_var_5c7ba5b2_8c31_4235_adb1_6928f5e59ab1
'
}
