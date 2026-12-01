#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_dir="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-zsh-tests.XXXXXXXX")"
trap 'rm -rf "$test_dir"' EXIT
zsh="$(command -v zsh)"

new_home() {
    home="$test_dir/$1"
    mkdir -p "$home/.config/zsh"
    cp "$repo/zsh/.zshenv" "$home/.zshenv"
    cp "$repo/zsh/.config/zsh/.zshrc" "$home/.config/zsh/.zshrc"
}

run_shell() {
    env -i HOME="$home" PATH=/usr/bin:/bin:/usr/sbin:/sbin TERM=dumb "$@" \
        "$zsh" -i -c '
            [[ "$HISTFILE" == "${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history" ]] &&
            [[ "$HISTSIZE" == 10000 && "$SAVEHIST" == 10000 ]] &&
            (( $+functions[compdef] ))
        '
}

new_home migration
printf 'legacy command\n' > "$home/.config/zsh/.zhistory"
run_shell
[[ "$(cat "$home/.local/state/zsh/history")" == 'legacy command' ]]
[[ -f "$home/.config/zsh/.zhistory" ]]
[[ -f "$home/.cache/zsh/.zcompdump" ]]
echo "PASS: migrate history and create completion dump"

if [[ "$(uname -s)" == Darwin ]]; then
    new_home macos-history
    printf 'active macOS history\n' > "$home/.config/zsh/.zsh_history"
    printf 'older history\n' > "$home/.config/zsh/.zhistory"
    run_shell
    [[ "$(cat "$home/.local/state/zsh/history")" == 'active macOS history' ]]
    [[ -f "$home/.config/zsh/.zsh_history" ]]
    echo "PASS: migrate active macOS history"
fi

new_home existing-history
mkdir -p "$home/.local/state/zsh"
printf 'legacy command\n' > "$home/.config/zsh/.zhistory"
printf 'existing command\n' > "$home/.local/state/zsh/history"
run_shell
[[ "$(cat "$home/.local/state/zsh/history")" == 'existing command' ]]
[[ "$(cat "$home/.config/zsh/.zhistory")" == 'legacy command' ]]
echo "PASS: existing history is not overwritten"

new_home custom-paths
printf 'legacy command\n' > "$home/.config/zsh/.zhistory"
run_shell XDG_STATE_HOME="$home/custom-state" ZSH_COMPDUMP="$home/custom-cache/dump"
[[ "$(cat "$home/custom-state/zsh/history")" == 'legacy command' ]]
[[ -f "$home/custom-cache/dump" ]]
echo "PASS: custom state and completion paths"

new_home directory-error
printf 'legacy command\n' > "$home/.config/zsh/.zhistory"
touch "$home/.local"
if run_shell > "$home/output" 2>&1; then
    echo "FAIL: shell accepted an unusable state directory" >&2
    exit 1
fi
[[ "$(cat "$home/.config/zsh/.zhistory")" == 'legacy command' ]]
echo "PASS: state directory failure preserves existing history"
