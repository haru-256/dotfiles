# The following lines were added by Docker Desktop to add commands to your PATH.
export PATH="$PATH:/Users/haru256/.docker/bin"
# End of Docker Desktop section.

# 以下の問題でmac標準の/usr/bin/curl は古いCAを見るのでbrew経由のcurlを使用。Keg-onlyなので自分でpathを通す
# https://emudhra.com/en/faq/request-ca-certificate-ssl-tls-emudhra
fish_add_path /opt/homebrew/opt/curl/bin

fish_add_path $HOME/.local/bin
fish_add_path /usr/local/sbin

# homebrew
fish_add_path /opt/homebrew/bin
fish_add_path /opt/homebrew/sbin

# asdf
# set -x ASDF_DATA_DIR $HOME/.asdf
# fish_add_path $ASDF_DATA_DIR/shims

# fig
fish_add_path $HOME/.fig/bin

# fish completions
# https://docs.brew.sh/Shell-Completion#configuring-completions-in-fish
if test -d (brew --prefix)"/share/fish/completions"
    set -p fish_complete_path (brew --prefix)/share/fish/completions
end
if test -d (brew --prefix)"/share/fish/vendor_completions.d"
    set -p fish_complete_path (brew --prefix)/share/fish/vendor_completions.d
end

# ssh
eval (ssh-agent -c) >/dev/null
# ssh-add ~/.ssh/id_ed25519 >/dev/null 2>&1
/usr/bin/ssh-add -K ~/.ssh/id_ed25519 >/dev/null 2>&1 # add private key to ssh-agent

set -x LANG ja_JP.UTF-8

# zlib, bzip2
# set -x LDFLAGS -L/usr/local/opt/zlib/lib
# set -x CPPFLAGS -I/usr/local/opt/zlib/include
# set -x PKG_CONFIG_PATH /usr/local/opt/zlib/lib/pkgconfig
# set -x LDFLAGS -L/usr/local/opt/bzip2/lib $LDFLAGS
# set -x CPPFLAGS -I/usr/local/opt/bzip2/include $CPPFLAGS
# fish_add_path /usr/local/opt/bzip2/bin

# brew cleanup
set -x HOMEBREW_NO_INSTALL_CLEANUP 1

# run this function at logout
function on_exit --on-process %self
    ssh-agent -k >/dev/null 2>&1 # kill ssh-agent
end

# direnv
#eval (direnv hook fish) # occuring Error
direnv hook fish | source

# starship
starship init fish | source

# fish color settings
# set -x fish_color_command magenta
# set -x fish_color_param normal
# set -x fish_color_option green
# set -x fish_color_operator yellow
# set -x fish_color_quote yellow
# set -x fish_color_error red

# alias
if type -q eza
    alias g="git"
end
if type -q eza
    alias e="eza"
end
if type -q terraform
    alias tf="terraform"
end
if type -q terraformer
    alias tf="terraformer"
end
if type -q kubectl
    alias k="kubectl"
end
alias snowsql=/Applications/SnowSQL.app/Contents/MacOS/snowsql
if type -q glow
    alias md="glow -p -"
end
alias cdr="cd (git rev-parse --show-toplevel)"

# theme
fish_config theme choose "Catppuccin Mocha"

# add path for gcloud
source "$(brew --prefix)/share/google-cloud-sdk/path.fish.inc"

set -x COLORTERM truecolor

# java
fish_add_path /opt/homebrew/opt/openjdk/bin
set -gx CPPFLAGS -I/opt/homebrew/opt/openjdk/include

# rust
# fish_add_path "$HOME/.cargo/bin"

# golang
# https://github.com/asdf-community/asdf-golang?tab=readme-ov-file#goroot
# source ~/.asdf/plugins/golang/set-env.fish

# fzf
# dracura
# set -x FZF_DEFAULT_OPTS "--layout=reverse --border=rounded --color=fg:#f8f8f2,bg:#282a36,hl:#bd93f9 --color=fg+:#f8f8f2,bg+:#44475a,hl+:#bd93f9 --color=info:#ffb86c,prompt:#50fa7b,pointer:#ff79c6 --color=marker:#ff79c6,spinner:#ffb86c,header:#6272a4"
# catppuccin mocha (https://github.com/catppuccin/fzf)
set -x FZF_DEFAULT_OPTS "\
--layout=reverse \
--border=rounded \
--color=bg+:#313244,bg:#1E1E2E,spinner:#F5E0DC,hl:#F38BA8 \
--color=fg:#CDD6F4,header:#F38BA8,info:#CBA6F7,pointer:#F5E0DC \
--color=marker:#B4BEFE,fg+:#CDD6F4,prompt:#CBA6F7,hl+:#F38BA8 \
--color=selected-bg:#45475A \
--color=border:#6C7086,label:#CDD6F4"
# bind for ghq + fzf
bind \c] "ghq-fzf && commandline -f repaint"

# for __fish_use_subcommand
fish_add_path /opt/homebrew/Cellar/fish/4.0.0/share/fish/functions

alias oc="OPENCODE_ENABLE_EXA=1 opencode"
fish_add_path --prepend --move "$HOME/.local/bin"

# https://github.com/sheeki03/tirith
tirith init --shell fish | source
