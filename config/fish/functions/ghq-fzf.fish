function ghq-fzf --description ghq+fzf
    set -l path (ghq list | fzf --preview "eza -lhT --no-user --no-permissions --group-directories-first --level=1 --color=always $(ghq root)/{}")
    if test -n "$path"
        cd "$(ghq root)/$path"
    end
end
