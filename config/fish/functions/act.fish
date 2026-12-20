function act --wraps="act --container-architecture linux/amd64" --description "Run your GitHub Actions locally"
    command act --container-architecture linux/amd64 $argv
end
