#!/usr/bin/env bash

set -euo pipefail

[[ "$(uname -s)" == Darwin ]] || exit 0
umask 077

ssh_dir=/Users/doug.ludlow/.ssh
socket="$ssh_dir/github-agent.sock"
label=local.dotfiles.github-ssh-agent
domain="gui/$(id -u)"
plist="/Users/doug.ludlow/Library/LaunchAgents/$label.plist"

if ! /bin/launchctl print "$domain/$label" >/dev/null 2>&1; then
    /bin/launchctl bootstrap "$domain" "$plist"
fi
for attempt in {1..50}; do
    [[ -S "$socket" ]] && break
    sleep 0.1
done
SSH_AUTH_SOCK="$socket" /usr/bin/ssh-add --apple-use-keychain "$ssh_dir/id_ed25519"

config="$ssh_dir/config"
include='Include ~/.ssh/codex-github.conf'
if [[ -L "$config" ]]; then
    config=$(/bin/realpath "$config")
fi
if [[ -f "$config" && "$(head -n 1 "$config")" == "$include" ]]; then
    exit 0
fi

staged=$(mktemp "${config}.XXXXXX")
trap 'rm -f "$staged"' EXIT
printf '%s\n' "$include" > "$staged"
if [[ -f "$config" ]]; then
    awk -v include="$include" '$0 != include' "$config" >> "$staged"
    chmod "$(stat -f '%Lp' "$config")" "$staged"
fi
mv -f "$staged" "$config"
