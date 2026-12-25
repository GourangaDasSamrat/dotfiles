#!/usr/bin/env zsh

# pbcopy [file...]           — copy stdin or files to the clipboard
# pbpaste                    — print the clipboard to stdout
# macOS ships both, so these are for Linux: wl-clipboard in a Wayland session,
# xclip with an X display, Termux:API on Termux without either.
# Defined only when one of them is installed.

if [[ $OSTYPE == linux* ]] && ((${+commands[wl-copy]} || ${+commands[xclip]} || ${+commands[termux-clipboard-set]})); then

	pbcopy() {
		emulate -L zsh
		local -a cmd
		if [[ -n $WAYLAND_DISPLAY ]] && ((${+commands[wl-copy]})); then
			cmd=(wl-copy)
		elif [[ -n $DISPLAY ]] && ((${+commands[xclip]})); then
			cmd=(xclip -selection clipboard -in)
		elif ((${+commands[termux-clipboard-set]})); then
			cmd=(termux-clipboard-set)
		else
			_err "No clipboard tool for this session"
			return 1
		fi
		cat -- "$@" | "${cmd[@]}"
	}

	pbpaste() {
		emulate -L zsh
		local -a cmd
		if [[ -n $WAYLAND_DISPLAY ]] && ((${+commands[wl-paste]})); then
			cmd=(wl-paste --no-newline)
		elif [[ -n $DISPLAY ]] && ((${+commands[xclip]})); then
			cmd=(xclip -selection clipboard -out)
		elif ((${+commands[termux-clipboard-get]})); then
			cmd=(termux-clipboard-get)
		else
			_err "No clipboard tool for this session"
			return 1
		fi
		"${cmd[@]}"
	}

fi
