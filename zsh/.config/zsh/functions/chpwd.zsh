#!/usr/bin/env zsh
# First, load the hook function (important)
autoload -Uz add-zsh-hook

# --- Function 1: Handle Python Virtual Environments ---
# Activating a venv runs its script, so only venvs you have approved are sourced.
# Approve with `venv-trust`, revoke with `venv-untrust`.
_VENV_TRUST_FILE="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/trusted_venvs"

_find_venv() {
	local venv
	for venv in .venv venv .env; do
		if [[ -f "$venv/bin/activate" ]]; then
			print -r -- "$PWD/$venv"
			return 0
		fi
	done
	return 1
}

_venv_is_trusted() {
	[[ -f "$_VENV_TRUST_FILE" ]] && grep -qxF -- "${1:A}" "$_VENV_TRUST_FILE"
}

_manage_python_venv() {
	local found_venv="$(_find_venv)"

	[[ -n "$found_venv" && "$VIRTUAL_ENV" == "$found_venv" ]] && return 0

	if [[ -n "$VIRTUAL_ENV" ]] && (( $+functions[deactivate] )); then
		deactivate
	fi

	[[ -z "$found_venv" ]] && return 0

	if _venv_is_trusted "$found_venv"; then
		source "$found_venv/bin/activate"
	else
		print -r -- "Untrusted venv: $found_venv (run 'venv-trust' to activate it)"
	fi
}

venv-trust() {
	local venv="$(_find_venv)"
	if [[ -z "$venv" ]]; then
		print -u2 "venv-trust: no virtualenv in this folder"
		return 1
	fi
	if ! _venv_is_trusted "$venv"; then
		mkdir -p "${_VENV_TRUST_FILE:h}" && print -r -- "${venv:A}" >>"$_VENV_TRUST_FILE" || return 1
	fi
	source "$venv/bin/activate"
}

venv-untrust() {
	local venv="$(_find_venv)"
	[[ -n "$venv" && -f "$_VENV_TRUST_FILE" ]] || return 0
	local -a kept=("${(@f)$(grep -vxF -- "${venv:A}" "$_VENV_TRUST_FILE")}")
	print -rl -- ${kept:#} >"$_VENV_TRUST_FILE"
	if [[ "$VIRTUAL_ENV" == "$venv" ]] && (( $+functions[deactivate] )); then
		deactivate
	fi
}

# --- Function 2: List Project Automation Tools ---
# Prints a "<tool> detected" heading: _project_header <colour> <text>
# Colours come from core/colors.zsh.
_project_header() {
	print -- "\n${1}${2}${COLOR_RESET}"
}

_list_project_tools() {
	# 1. Justfile Support
	if [[ -f "justfile" || -f "Justfile" ]] && command -v just &>/dev/null; then
		_project_header "$COLOR_BOLD_BLUE" " Justfile detected:"
		just --list

	# 2. Makefile Support
	elif [[ -f "Makefile" ]]; then
		_project_header "$COLOR_BOLD_GREEN" "  Makefile detected:"
		# read the file as text: running make would execute $(shell ...) in it
		awk -F':' '/^[a-zA-Z0-9][^$#\/\t=]*:([^=:]|$)/ {n = split($1, A, /[ ]+/); for (i = 1; i <= n; i++) if (A[i] != "") print A[i]}' Makefile | sort -u

	# 3. NPM / Bun (package.json) Support
	elif [[ -f "package.json" ]] && command -v jq &>/dev/null; then
		if [[ -f "bun.lock" || -f "bun.lockb" ]] && command -v bun &>/dev/null; then
			_project_header "$COLOR_BOLD_YELLOW" " Bun Scripts detected:"
		else
			_project_header "$COLOR_BOLD_YELLOW" " NPM Scripts detected:"
		fi
		jq -r '.scripts | keys[]' package.json 2>/dev/null
	fi

	# 4. Docker Compose Support
	if [[ -f "docker-compose.yml" || -f "docker-compose.yaml" || -f "compose.yaml" ]]; then
		if command -v docker &>/dev/null; then
			_project_header "$COLOR_BOLD_CYAN" " Docker Compose detected:"
			docker compose ps --services 2>/dev/null
		fi
	fi
}

# --- Register functions to run on directory change ---
add-zsh-hook chpwd _manage_python_venv
add-zsh-hook chpwd _list_project_tools
