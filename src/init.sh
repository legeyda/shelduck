
shelduck_init() {
	shelduck_cache_ttl="${SHELDUCK_FILE_CACHE_TTL:-3600}"
	shelduck_cache_dir="${SHELDUCK_CACHE_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/shelduck}"
	mkdir -p "$shelduck_cache_dir/remote" "$shelduck_cache_dir/transform"

	shelduck_plugin_load
}

shelduck_plugin_load() {
	_shelduck_plugin_load__dir="${SHELDUCK_PLUGIN_DIR:-${SHELDUCK_HOME:-${SHELDUCK_PREFIX:-${XDG_DATA_HOME:-$HOME/.local/share}}/shelduck}/plugin.d}"
	set -- "$_shelduck_plugin_load__dir"/*.sh
	if [ $# -eq 1 ] && ! [ -e "$1" ]; then
		return
	fi
	unset _shelduck_plugin_load__dir

	for _shelduck_plugin_load__src; do
		. "$_shelduck_plugin_load__src"
	done
	unset _shelduck_plugin_load__src
}

shelduck_init
