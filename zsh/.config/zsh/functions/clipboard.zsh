#!/usr/bin/env zsh

# pbcopy [file...]           — copy stdin or files to the clipboard
# pbpaste                    — print the clipboard to stdout
# macOS ships both, so these are for Linux: wl-clipboard in a Wayland session,
# xclip otherwise. Defined only when one of them is installed.

if [[ $OSTYPE == linux* ]] && ((${+commands[wl-copy]} || ${+commands[xclip]})); then

	pbcopy() {
		emulate -L zsh
		local -a cmd
		if [[ -n $WAYLAND_DISPLAY ]] && ((${+commands[wl-copy]})); then
			cmd=(wl-copy)
		elif ((${+commands[xclip]})); then
			cmd=(xclip -selection clipboard -in)
		else
			_err "'xclip' is not installed"
			return 1
		fi
		cat -- "$@" | "${cmd[@]}"
	}

	pbpaste() {
		emulate -L zsh
		local -a cmd
		if [[ -n $WAYLAND_DISPLAY ]] && ((${+commands[wl-paste]})); then
			cmd=(wl-paste --no-newline)
		elif ((${+commands[xclip]})); then
			cmd=(xclip -selection clipboard -out)
		else
			_err "'xclip' is not installed"
			return 1
		fi
		"${cmd[@]}"
	}

fi
