for _brew_prefix in /opt/homebrew /usr/local; do
    [[ -x "$_brew_prefix/bin/brew" ]] || continue
    export HOMEBREW_PREFIX="$_brew_prefix"
    export HOMEBREW_CELLAR="$_brew_prefix/Cellar"
    if [[ $_brew_prefix == /usr/local ]]; then
        export HOMEBREW_REPOSITORY="$_brew_prefix/Homebrew"
    else
        export HOMEBREW_REPOSITORY="$_brew_prefix"
    fi
    path=("$_brew_prefix/bin" "$_brew_prefix/sbin" $path)
    if [[ -n "${MANPATH-}" ]]; then
        export MANPATH="${MANPATH%"${MANPATH##*[!:]}"}"
        export MANPATH=":${MANPATH#"${MANPATH%%[!:]*}"}"
    fi
    export INFOPATH="$_brew_prefix/share/info:${INFOPATH:-}"
    break
done
unset _brew_prefix

if command -v gpg &>/dev/null; then
    [[ -t 0 ]] && export GPG_TTY=$TTY
    export SSH_AUTH_SOCK="$(gpgconf --list-dirs agent-ssh-socket 2>/dev/null)"
    # gpg-agent auto-launches on first use; don't block shell startup on
    # scdaemon/YubiKey enumeration (a cold ping can stall for seconds).
fi

path=("$HOME/.local/bin" "$HOME/.krew/bin" "$GOBIN" $path)

# Added by OrbStack: command-line tools and integration
# Comment this line if you don't want it to be added again.
source ~/.orbstack/shell/init.zsh 2>/dev/null || :
