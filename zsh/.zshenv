export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"
typeset -U path

export EDITOR="nvim"
export VISUAL="nvim"

export HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
export HISTSIZE=10000
export SAVEHIST=10000

export LC_ALL=en_US.UTF-8
export LANG=en_US.UTF-8

# Man pages
export MANPAGER='nvim +Man!'

# go
export GOPATH="$HOME/go"
export GOBIN="$GOPATH/bin"
export GOCACHE="$XDG_CACHE_HOME/go-build"

# dotfiles
export CLICOLOR=1
export HOMEBREW_NO_AUTO_UPDATE=1
