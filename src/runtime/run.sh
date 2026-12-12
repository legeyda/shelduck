
# fun: shelduck_run URL [ARGS...]
# api: private
# env: shelduck_run_args
shelduck_run() {
	# переменные для рантайм импортов должны остаться, т-к
	# вложенные run выполняются в норме в том же пространстве имён переменных и функций,
	# поэтому shelduck_import_* переменные состояния оставляем


	# parse cli
	if ! [ $# -ge 1 ]; then
		bobshell_die '"shelduck run" requires at least 1 argument'
	fi

	# runnable script may change cwd, so save base url to stay the same dir
	shelduck_ensure_base_url
	_shelduck_run__orig_base_url="$shelduck_base_url"

	shelduck_preserve _shelduck_run__orig_base_url shelduck_run_url shelduck_run_args -- \
			shelduck_do_run "$@"

	unset shelduck_base_url
	if [ -n "$_shelduck_run__orig_base_url" ]; then
		shelduck_base_url="$_shelduck_run__orig_base_url"
	fi
	unset _shelduck_run__orig_base_url
}

# fun: URL [ARGS...]
shelduck_do_run() {

	shelduck_fix_url "$1"
	shelduck_run_url="$bobshell_result_1"
	shift

	shelduck_update_base_url "$shelduck_run_url"


	bobshell_str_quote "$@"
	shelduck_run_args="$bobshell_result_1"


	# load script
	shelduck_prepare "$shelduck_run_url"
	bobshell_result_assert -- shelduck_run: shelduck_prepare failed
	shelduck_eval_with_args "$bobshell_result_2" "$@"

}
