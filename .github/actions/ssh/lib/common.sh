# shellcheck shell=bash
# Shared helpers for the SSH actions. Each run step loads this file with
#   source "$GITHUB_ACTION_PATH/../lib/common.sh"
# It only defines variables and functions; loading it runs nothing else.

# Job-scoped SSH directory and config. ssh/setup writes them, the other actions pass the config to `ssh -F`.
EIGHTSHIFT_SSH_DIR="$RUNNER_TEMP/eightshift-ssh"
# shellcheck disable=SC2034 # Used by the steps that source this file.
EIGHTSHIFT_SSH_CONFIG="$EIGHTSHIFT_SSH_DIR/config"

# Print the value without leading and trailing whitespace.
trim() {
	local v="$1"
	v="${v#"${v%%[![:space:]]*}"}"
	v="${v%"${v##*[![:space:]]}"}"
	printf '%s' "$v"
}

# Trim the named variables in place, for example `trim_vars SERVER_HOST SERVER_PORT`.
trim_vars() {
	local name
	for name in "$@"; do
		printf -v "$name" '%s' "$(trim "${!name}")"
	done
}

# Print SERVER_ROOT as a path for the remote shell, which starts in the user's home:
# "~" becomes "." and a leading "~/" is dropped. Any other value is used as it is.
remote_root() {
	local root="$1"
	if [[ "$root" == "~" ]]; then
		root="."
	fi
	printf '%s' "${root#\~/}"
}

# Print a GitHub error annotation and stop the step.
fail() {
	echo "::error::$1"
	exit 1
}

require_port() {
	[[ "$1" =~ ^[0-9]{1,5}$ ]] || fail "SERVER_PORT must be a numeric port (1 to 5 digits)."
}

# A whole number of 1 or more, without leading zeros. The remote scripts use it in bash
# arithmetic, where 08 is an invalid octal number and 010 means 8.
require_count() {
	[[ "$2" =~ ^[1-9][0-9]*$ ]] || fail "$1 must be a whole number of 1 or more, without leading zeros."
}

# A relative path whose segments start with a letter, digit or underscore, so ".", "..", "-rf",
# spaces and glob characters are rejected. One trailing slash is allowed.
require_releases_folder() {
	local re='^[A-Za-z0-9_][A-Za-z0-9._-]*(/[A-Za-z0-9_][A-Za-z0-9._-]*)*/?$'
	[[ "$1" =~ $re ]] || fail "RELEASES_FOLDER must be a relative path of letters, digits, '.', '_' and '-', with no segment starting with '.' or '-'."
}

# SERVER_ROOT reaches the server as a literal path, so shell syntax in it would not expand there.
# An empty path would leave the remote shell in the user's home, and a leading "-" would be read
# as a cd option, so both are rejected after remote_root has dropped a leading "~/".
# The value is a secret, so it is never printed.
require_server_root() {
	local tilde_user='^~[^/]' root
	if [[ "$1" == *[\$\`]* || "$1" =~ $tilde_user ]]; then
		fail "SERVER_ROOT must be a plain path such as www/test.com, ~/www/test.com or /var/www/test.com. \$VAR, backticks and ~user are not expanded."
	fi
	root="$(remote_root "$1")"
	if [[ -z "$root" || "$root" == -* ]]; then
		fail "SERVER_ROOT is empty or starts with '-'. Set it to the project path, or to ~ for the SSH user's home directory."
	fi
}
