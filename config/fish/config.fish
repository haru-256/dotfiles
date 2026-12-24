# The following lines were added by Docker Desktop to add commands to your PATH.
export PATH="$PATH:/Users/haru256/.docker/bin"
# End of Docker Desktop section.

# macOS 標準の /usr/bin/curl は古い CA を見るため Homebrew 版 curl を使う（keg-only）
# https://emudhra.com/en/faq/request-ca-certificate-ssl-tls-emudhra
fish_add_path -g /opt/homebrew/opt/curl/bin
fish_add_path -g /opt/homebrew/opt/openjdk/bin
fish_add_path -g $HOME/.docker/bin

# Homebrew 版 Fish が起動時に登録済みの補完パスはそのまま使う。
for dir in /opt/homebrew/share/fish/{completions,vendor_completions.d}
    if test -d "$dir"; and not contains -- "$dir" $fish_complete_path
        set -p fish_complete_path "$dir"
    end
end

set -gx LANG ja_JP.UTF-8
set -gx LC_MESSAGES C
set -gx COLORTERM truecolor
set -gx HOMEBREW_NO_INSTALL_CLEANUP 1

# catppuccin mocha (https://github.com/catppuccin/fzf)
set -gx FZF_DEFAULT_OPTS "\
--layout=reverse \
--border=rounded \
--color=bg+:#313244,bg:#1E1E2E,spinner:#F5E0DC,hl:#F38BA8 \
--color=fg:#CDD6F4,header:#F38BA8,info:#CBA6F7,pointer:#F5E0DC \
--color=marker:#B4BEFE,fg+:#CDD6F4,prompt:#CBA6F7,hl+:#F38BA8 \
--color=selected-bg:#45475A \
--color=border:#6C7086,label:#CDD6F4"

if status is-interactive
    # theme（Fish 4.4+ 標準同梱）
    fish_config theme choose catppuccin-mocha

    # prompt / hooks
    if type -q direnv
        direnv hook fish | source
    end
    if type -q starship
        starship init fish | source
    end
    if type -q fzf
        fzf --fish | source
    end
    if type -q zoxide
        zoxide init fish | source
    end
    if type -q tirith
        tirith init --shell fish | source
    end

    # keybindings
    bind \c] "ghq-fzf && commandline -f repaint"

    # aliases
    if type -q git
        alias g="git"
    end
    if type -q eza
        alias e="eza"
    end
    if type -q terraform
        alias tf="terraform"
    end
    if type -q kubectl
        alias k="kubectl"
    end
    if type -q nvim
        alias vim="nvim"
    end
    if type -q glow
        alias md="glow -p -"
    end
    alias oc="OPENCODE_ENABLE_EXA=1 opencode"
end

# Added by Devin
fish_add_path /Users/haru256/.codeium/windsurf/bin
