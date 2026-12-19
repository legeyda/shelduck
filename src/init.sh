
shelduck import ./util.sh
shelduck import https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/base/has_cmd.sh

shelduck_init() {
	shelduck_init_builtin_plugins

	shelduck_init_uid

	shelduck_init_data_home
	shelduck_init_data_dirs

	shelduck_init_cache_home
	mkdir -p "$_shelduck_cache_home/remote" "$_shelduck_cache_home/transform"
	shelduck_cache_ttl="${SHELDUCK_FILE_CACHE_TTL:-86400}"


	shelduck_init_plugin_dirs
	shelduck_init_plugins
}

shelduck_init_builtin_plugins() {
	bobshell_event_listen shelduck_fetch_event 'shelduck_fetch_base_url_listener "$@"'
}

shelduck_fetch_base_url_listener() {
	if [ "$1" = var:shelduck_base_url ]; then
		bobshell_result_set true "$shelduck_base_url"
		bobshell_event_stop
	fi
}


shelduck_init_uid() {
	if [ -n "${EUID:-}" ]; then
		_shelduck_uid=$EUID
	elif bobshell_has_cmd id; then
		_shelduck_uid=$(id -u)
	else
		bobshell_die 'unable to get effective user id'
	fi
}


shelduck_init_data_home() {
	if   [ -n "${SHELDUCK_DATA_HOME:-}" ]; then
		_shelduck_data_home="$SHELDUCK_DATA_HOME"
	elif [ -n "${SHELDUCK_DATA_DIR:-}" ]; then
		_shelduck_data_home="$SHELDUCK_DATA_DIR"
	elif [ -n "${SHELDUCK_HOME:-}" ]; then
		_shelduck_data_home="$SHELDUCK_HOME"/data
	elif [ -n "${DATA_DIRECTORY:-}" ]; then
		bobshell_str_split_v3 "$DATA_DIRECTORY" :
		if ! bobshell_result_check _shelduck_cache_home; then
			_shelduck_data_home="$DATA_DIRECTORY"
		fi
	elif [ -n "${XDG_DATA_HOME:-}" ]; then
		_shelduck_data_home="$XDG_DATA_HOME"/shelduck
	elif [ -n "${HOME:-}" ]; then
		_shelduck_cache_home="$HOME"/.local/share/shelduck
	else
		unset _shelduck_cache_home
		for _shelduck_init_data_home__i in /opt/shelduck/data /var/lib/shelduck /usr/local/share/shelduck /usr/share/shelduck; do
			if [ -d "$_shelduck_init_data_home__i" ] && [ -w "$_shelduck_init_data_home__i" ]; then
				_shelduck_cache_home="$_shelduck_init_data_home__i"
			fi
			unset _shelduck_init_data_home__i
		done
	fi
}

shelduck_init_data_dirs() {
	if [ -n "${SHELDUCK_DATA_DIRS:-}" ]; then
		_shelduck_data_dirs="$SHELDUCK_DATA_DIRS"
	else
		if [ -n "${XDG_DATA_DIRS:-}" ]; then
			_shelduck_init_data_dirs__list="$XDG_DATA_DIRS"
		else
			_shelduck_init_data_dirs__list=/usr/local/share:/usr/share
		fi
		_shelduck_data_dirs=
		while [ -n "$_shelduck_init_data_dirs__list" ]; do
			bobshell_str_split_v3 "$_shelduck_init_data_dirs__list" :
			if ! bobshell_result_check _shelduck_init_data__dirs__item _shelduck_init_data_dirs__list; then
				_shelduck_init_data__dirs__item=$_shelduck_init_data_dirs__list
				_shelduck_init_data_dirs__list=
			fi
			if [ -n "${_shelduck_init_data__dirs__item:-}" ]; then
				_shelduck_data_dirs="${_shelduck_data_dirs:-}${_shelduck_data_dirs:+:}$_shelduck_init_data__dirs__item/shelduck"
			fi
		done
		unset _shelduck_init_data_dirs__list _shelduck_init_data__dirs__item
	fi
}

shelduck_init_cache_home() {
	if   [ -n "${SHELDUCK_CACHE_HOME:-}" ]; then
		_shelduck_cache_home="$SHELDUCK_CACHE_HOME"
	elif [ -n "${SHELDUCK_CACHE_DIR:-}" ]; then
		_shelduck_cache_home="$SHELDUCK_CACHE_DIR"
	elif [ -n "${SHELDUCK_HOME:-}" ]; then
		_shelduck_cache_home="$SHELDUCK_HOME"/cache
	elif [ -n "${CACHE_DIRECTORY:-}" ]; then
		bobshell_str_split_v3 "$CACHE_DIRECTORY" :
		if ! bobshell_result_check _shelduck_cache_home; then
			_shelduck_cache_home="$CACHE_DIRECTORY"
		fi
	elif [ -n "${XDG_CACHE_HOME:-}" ]; then
		_shelduck_cache_home="$XDG_CACHE_HOME"/shelduck
	elif [ -n "${HOME:-}" ]; then
		_shelduck_cache_home="$HOME"/.cache/shelduck
	elif [ -d /var/opt/shelduck/cache ] && [ -w /var/opt/shelduck/cache ]; then
		_shelduck_cache_home=/var/cache/shelduck
	elif [ -d /var/cache/shelduck     ] && [ -w /var/cache/shelduck ]; then
		_shelduck_cache_home=/var/cache/shelduck
	else
		_shelduck_cache_home="${TMPDIR:-/tmp}"/shelduck-cache-"$_shelduck_uid"
		if [ -e "$_shelduck_cache_home" ]; then
			if [ -d "$_shelduck_cache_home" ] && [ -O "$_shelduck_cache_home" ]; then
				unset _shelduck_cache_home
			fi
		else
			mkdir -p "$_shelduck_cache_home"
			chmod 700 "$_shelduck_cache_home"
			chown "$_shelduck_uid" "$_shelduck_cache_home"
		fi
	fi
}

shelduck_init_plugin_dirs() {
	if [ -n "${SHELDUCK_PLUGIN_DIRS:-}" ]; then
		_shelduck_plugin_dirs="$SHELDUCK_PLUGIN_DIRS"
	else
		if [ -n "${_shelduck_data_home:-}" ]; then
			_shelduck_plugin_dirs="$_shelduck_data_home"/plugins
		else
			_shelduck_plugin_dirs=
		fi
		_shelduck_init_plugin_dirs__list=$_shelduck_data_dirs
		while [ -n "$_shelduck_init_plugin_dirs__list" ]; do
			bobshell_str_split_v3 "$_shelduck_init_plugin_dirs__list" :
			if ! bobshell_result_check _shelduck_init_plugin_dirs__item _shelduck_init_plugin_dirs__list; then
				_shelduck_init_plugin_dirs__item=$_shelduck_init_plugin_dirs__list
				_shelduck_init_plugin_dirs__list=
			fi
			if [ -n "$_shelduck_plugin_dirs" ] && [ -n "$_shelduck_init_plugin_dirs__item" ]; then
				_shelduck_plugin_dirs="${_shelduck_plugin_dirs}:${_shelduck_init_plugin_dirs__item:-}/plugins"
			fi
		done
		unset _shelduck_init_plugin_dirs__list _shelduck_init_plugin_dirs__item
	fi
}



shelduck_init_plugins() {
	_shelduck_init_plugins__list=$_shelduck_plugin_dirs
	while [ -n "$_shelduck_init_plugins__list" ]; do
		bobshell_str_split_v3 "$_shelduck_init_plugins__list" :
		if ! bobshell_result_check _shelduck_init_plugins__item _shelduck_init_plugins__list; then
			_shelduck_init_plugins__item=$_shelduck_init_plugins__list
			_shelduck_init_plugins__list=
		fi
		if [ -n "${_shelduck_init_plugins__item:-}" ]; then
			shelduck_util_source_dir "$_shelduck_init_plugins__item"
		fi
	done
	unset _shelduck_init_plugins__item _shelduck_init_plugins__list
}



shelduck_init
