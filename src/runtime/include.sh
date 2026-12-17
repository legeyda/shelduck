
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/result/assert.sh

shelduck import ../util.sh
shelduck import ./get.sh


shelduck_include() {
	shelduck_get_cli "$@"
	shift "$_shelduck_get_cli__shift"
	unset _shelduck_get_cli__shift

	shelduck_do_get "$1"
	shift
	bobshell_result_assert -- shelduck_include: shelduck_get

	shelduck_preserve _shelduck_get_cli__raw _shelduck_get_cli__transform _shelduck_get_cli__stdin_flag -- \
			shelduck_eval_with_args "$bobshell_result_2" "$@"
}
