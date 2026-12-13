
shelduck_parse_import_cli() {
	bobshell_require_not_empty "${1:-}" '"shelduck import" requires at least 1 argument.'

	if [ -z "${1:-}" ]; then
		bobshell_die "url expected to be nonempty"
	fi
	shelduck_import_url="$1"

	if bobshell_isset_2 "$@"; then
		bobshell_die "unexpected argument \"$2\""
	fi

}



shelduck_import_usage() {
	printf %s 'Import library.

Usage: shelduck import URL
'
}




# shelduck_run and shelduck_import are very similar, but:
# - import requires url, since it checks for duplicates, whereas run does not requies url
# - import checks for duplicate urls, run not
# - import takes args from run_args
# - run takes args from command, and restores


# fun: shelduck_import CLIARGS...
# api: public
# env: shelduck_base_url
shelduck_import() {



	shelduck_ensure_base_url

	# если нет допаргументов и уже импортировали (что скорее всего), можно пропустить вообще и даже не парсить
	: "${shelduck_import_history:=}"
	if [ "$#" = 1 ]; then
		shelduck_fix_url "$1"
		shelduck_import_url="$bobshell_result_1"
		if bobshell_contains "$shelduck_import_history" "[$shelduck_import_url]"; then
			return
		fi
	else
		shelduck_parse_import_cli "$@"
		shelduck_fix_url "$shelduck_import_url"
		shelduck_import_url="$bobshell_result_1"
	fi



	shelduck_prepare "$shelduck_import_url"
	bobshell_result_assert _shelduck_import__script -- shelduck_import: prepare failed: "$1"

	# check for duplicates
	if bobshell_contains "$shelduck_import_history" "[$shelduck_import_url]"; then
		:
	else
		shelduck_import_history="$shelduck_import_history [$shelduck_import_url]"
	fi
	unset _shelduck_import__add_script


	if [ -z "$_shelduck_import__script" ]; then
		return
	fi


	# save state before recursive call
	#
	# todo в рантайм-импортах нужно прокидывать shelduck_run_args в импортируемый скрипт
	# это нужно для обеспечения соответствия рантайм- и компайлтайм поведения
	# (в компайл тайме, все импортнутые скрипты увидят аргументы скрипта, а в рантайме нужно как-то прокинуть)
	# в shelduck include я решил в режиме компиляции заставить пользователя передавать "$@"
	# чтобы в рантайме скритп увидел те же переменные,
	# здесь как-то исторически сложилось, что import не принимает аргументы скрипту, хотя возможно стоило бы
	set -- "$shelduck_base_url" eval "$_shelduck_import__script"

	# recursive call
	shelduck_previous_base_url="$shelduck_base_url"
	shelduck_update_base_url "$shelduck_import_url"
	shelduck_eval_with_args "$_shelduck_import__script"

	# restore state after recursive call
	unset shelduck_previous_base_url
	shelduck_base_url="$1"
	shift

}
