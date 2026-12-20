function ts --wraps="tmux new -A -t" --description="create or attach tmux session"
    tmux new -A -t $(pwd | path basename)
end

