for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    [[ -x $_brew ]] || continue
    eval "$("$_brew" shellenv)"
    break
done
unset _brew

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
