function gc --wraps="git commit" --description "git commit (with -m when a message is provided)"
    if test (count $argv) -eq 0
        git commit
    else if string match -q -- '-*' $argv[1]
        git commit $argv
    else
        git commit -m $argv
    end
end
