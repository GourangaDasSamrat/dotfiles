#!/usr/bin/env zsh
# --- Termux Specific Environment Variables ---
if [[ -d $PREFIX ]]; then
	export SSH_AUTH_SOCK=$PREFIX/var/run/ssh-agent.socket   # SSH agent socket path
	export SSL_CERT_FILE=$PREFIX/etc/tls/cert.pem           # Path to SSL certificates
	export XDG_DATA_HOME=$HOME/.local/share                 # Unix base directory
	export TZ=Asia/Dhaka                                    # Set timezone
fi

# --- Editor & Pager ---
export EDITOR=hx         # Set Helix as default editor
export VISUAL=$EDITOR    # Set Visual editor
export PAGER=less        # Default pager for long outputs
export LESS="-R --mouse" # Enable mouse support on less

# --- Environment Variables ---
export DOTFILES=$HOME/dotfiles           	 # Path to dotfiles directory
export BAT_THEME=Dracula                 	 # Syntax highlighting theme
export UV_LINK_MODE=copy                 	 # Symlink mode for UV
export BUN_INSTALL=$HOME/.bun            	 # Bun installation directory
export PNPM_HOME=$HOME/.local/share/pnpm 	 # PNPM home
export COREPACK_HOME=$HOME/.local/share/corepack # Corepack home
export COREPACK_ENABLE_DOWNLOAD_PROMPT=0 	 # Disables the Corepack download prompt
export GOPATH=$HOME/go                   	 # Go workspace directory
export GOCACHE=$GOPATH/cache/go-build		 # Go cache directory
export CARGO_NET_GIT_FETCH_WITH_CLI=true 	 # Use system git for better auth/network stability

# --- Path Management ---
typeset -U path # Prevent duplicate PATH entries

# Set custom paths
path=(
	${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/opt/llvm/bin} # LLVM binaries (Homebrew)
	$PNPM_HOME       # pnpm global bin
	$BUN_INSTALL/bin # Bun binaries
	$HOME/.cargo/bin # Rust/Cargo binaries
	$GOPATH/bin      # Go binaries
	$HOME/.local/bin # Local user binaries
	$path
)

path=($^path(N/))

# --- Completions & Loaders ---
# Load Bun completions
[[ -s $BUN_INSTALL/_bun ]] && source $BUN_INSTALL/_bun

# Load fnm (Fast Node Manager) and auto-switch node versions on directory change
(($+commands[fnm])) && eval "$(fnm env --use-on-cd --shell zsh)"

# Homebrew command-not-found handler
if (($+commands[brew])) && [ -f "$(brew --repository)/Library/Homebrew/command-not-found/handler.sh" ]; then
  source "$(brew --repository)/Library/Homebrew/command-not-found/handler.sh"
fi

# Arch Linux pkgfile command-not-found handler
[[ -f /usr/share/doc/pkgfile/command-not-found.zsh ]] && source /usr/share/doc/pkgfile/command-not-found.zsh

# --- Sccache Configuration ---
if (($+commands[sccache])); then
	export RUSTC_WRAPPER=sccache
	export CC="sccache cc"
	export CXX="sccache c++"
	export SCCACHE_CACHE_SIZE="10G"
	export SCCACHE_DIR=$HOME/.local/share/sccache
fi

# --- Set fallback browser ---
(($+commands[firefox])) && export BROWSER=firefox
