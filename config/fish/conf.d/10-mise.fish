fish_add_path -g $HOME/.local/bin /opt/homebrew/bin /opt/homebrew/sbin $HOME/.docker/bin

# Homebrew 版 mise が仮に入っていても二重有効化を防ぐ
set -gx MISE_FISH_AUTO_ACTIVATE 0

if test -x "$HOME/.local/bin/mise"
    if status is-interactive
        "$HOME/.local/bin/mise" activate fish | source
    else
        "$HOME/.local/bin/mise" activate fish --shims | source
    end
end
