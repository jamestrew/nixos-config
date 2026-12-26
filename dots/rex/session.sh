#!/usr/bin/env bash
# Rex closes the temporary split when this command exits.
set -euo pipefail
export PATH="/run/current-system/sw/bin:/etc/profiles/per-user/$USER/bin:$PATH"
# Client IDs are server-specific. The picker pane belongs to the invoking
# app on this server, even when the key binding ran on another host.
client=$(rex block inspect "$REX_BLOCK" --json | jq -er '.block.owner // empty')
directory=$1
label=${2:-}

pause_on_error() {
    printf '\nPress Enter to close this pane. '
    read -r _ || true
}
trap pause_on_error ERR

if [[ -z $label ]]; then
    cd -- "$directory"
    selection=$(fd --follow --type d --max-depth 1 --strip-cwd-prefix --print0 |
        fzf --read0 --reverse --header="Select from ${directory##*/} >") || {
        case $? in
            1|130) exit 0 ;; # Empty list or cancelled.
            *) pause_on_error; exit 1 ;;
        esac
    }
    selection=${selection%/}
    [[ -n $selection ]] || exit 0
    directory=$(realpath "$directory/$selection")
    label=${selection//./_}
fi

# Only reuse exact labels. Rex also accepts partial IDs on the command line.
session=$(rex ls --json | jq -r --arg label "$label" '
    first(.sessions[] | select(.label == $label) | .session_id) // empty')
if [[ -z $session ]]; then
    session=$(rex new --cwd "$directory" --json "$label" | jq -er .session_id)
fi
if ! rex -C "$client" do session.select session_id="$session"; then
    printf '\nSession "%s" is ready. Use Cmd+K to select it.\n' "$label"
    pause_on_error
    exit 1
fi
