


shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/str/quote.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/misc/shiftexec.sh



shelduck_str_equals() {
	case "$1" in
		("$2") return ;;
		(*)    return 1 ;;
	esac
}

# fun: shelduck_split_args [ARGS ... ]
# res: ARG1 ARG2
shelduck_split_args() {
	eval 'bobshell_str_quote '"$1" # todo fix injection
	bobshell_result_set true "$bobshell_result_1"
}


shelduck_preserve1() {
	eval 'set -- "$'"$1"'" "$@"'
	set -- "$2="'"$3"' "$@"
	bobshell_shiftexec 3 "$@"
	eval "$1"
}

shelduck_preserve2() {
	eval 'set -- "$'"$1"'" "$'"$2"'" "$@"'
	set -- "$3"'="$2"; '"$4"'="$3"' "$@"
	bobshell_shiftexec 5 "$@"
	eval "$1"
}

shelduck_preserve3() {
	eval 'set -- "$'"$1"'" "$'"$2"'" "$'"$3"'" "$@"'
	set -- "$4"'="$2"; '"$5"'="$3"; '"$6"'="$4"' "$@"
	bobshell_shiftexec 7 "$@"
	eval "$1"
}

shelduck_preserve4() {
	eval 'set -- "$'"$1"'" "$'"$2"'" "$'"$3"'" "$'"$4"'" "$@"'
	set -- "$5"'="$2"; '"$6"'="$3"; '"$7"'="$4"; '"$8"'="$5"' "$@"
	bobshell_shiftexec 9 "$@"
	eval "$1"
}

# fun: shelduck_preserve var1 var2 var3 ... -- cmd
shelduck_preserve() {
	# bypass if no vars
	if [ "$1" = -- ]; then
		shift
		"$@"
		return
	fi

	# save variable names
	_shelduck_preserve__list="$1"
	shift
	while [ $# -gt 0 ]; do
		if [ "$1" = -- ]; then
			break
		fi
		case "$1" in
			(*[!A-Za-z0-9_]*) bobshell_die 'shelduck_preserve: '"$1"': invalid var name';;
		esac
		_shelduck_preserve__list="$1 $_shelduck_preserve__list"
		shift
	done

	# validate command
	if [ $# -lt 2 ]; then
		bobshell_die "no cmd"
	fi
	if [ "$1" != -- ]; then
		bobshell_die '"--" expected'
	fi
	shift

	# restore script
	_shelduck_preserve__script=
	_shelduck_preserve__i=0
	for _shelduck_preserve__var in $_shelduck_preserve__list; do
		if bobshell_isset "$_shelduck_preserve__var"; then
			_shelduck_preserve__i=$(( _shelduck_preserve__i + 1 ))
			eval 'set -- "$'"$_shelduck_preserve__var"'" "$@"'
			_shelduck_preserve__script="$_shelduck_preserve__var"'="$1"
shift
'"$_shelduck_preserve__script"
		else
			_shelduck_preserve__script='unset '"$_shelduck_preserve__var"'
'"$_shelduck_preserve__script"
		fi
	done
	unset _shelduck_preserve__var _shelduck_preserve__list
	_shelduck_preserve__script='shift
'"$_shelduck_preserve__script"


	# run command
	set -- bobshell_shiftexec $(( _shelduck_preserve__i + 1 )) "$_shelduck_preserve__script" "$@"
	unset _shelduck_preserve__i _shelduck_preserve__script
	"$@"

	# restore state after command
	shift 2
	eval "$1"
}
#
#
# shelduck_dump() {
#
# 	if [ $# -gt 0 ]; then
# 		if bobshell_isset "$1"; then
# 			_shelduck_preserve='unset '"$1"
# 		else
# 			_shelduck_preserve=
# 		fi
#
# 		while [ $# ]; do
# 			if "$1"
# 		done
# 	fi
# 	eval 'set -- "$'"$1"'" "$'"$2"'" "$'"$3"'" "$@"'
# 	set -- "$4"'="$2"; '"$5"'="$3"; '"$6"'="$4"' "$@"
# 	bobshell_shiftexec 7 "$@"
# 	eval "$1"
# }

shelduck_util_source_dir() {
	if [ -z "${1:-}" ]; then
		return
	fi
	set -- "$1"/*.sh
	if [ $# -eq 1 ] && ! [ -e "$1" ]; then
		return
	fi
	while [ $# -gt 0 ]; do
		shelduck_util_exec . "$1"
		shift
	done
}

shelduck_util_exec() {
	"$@"
}
