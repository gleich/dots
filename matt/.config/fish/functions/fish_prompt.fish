set -g __fish_git_prompt_showdirtystate 1
set -g __fish_git_prompt_showstashstate 1
set -g __fish_git_prompt_char_stateseparator ''
set -g __fish_git_prompt_char_dirtystate '*'
set -g __fish_git_prompt_char_stagedstate '+'
set -g __fish_git_prompt_char_stashstate '≡'
set -g __fish_git_prompt_color_branch 2b95ff
set -g __fish_git_prompt_color_dirtystate 808080
set -g __fish_git_prompt_color_stagedstate 808080
set -g __fish_git_prompt_color_stashstate 808080

function fish_prompt
    set -l last_status $status

    if fish_is_root_user
        set_color f0ec02
        echo -n '⚡ '
    end

    set_color normal
    echo -n (_prompt_path)

    echo -n (fish_git_prompt ' %s')

    set -l job_count (jobs -g | count)
    if test $job_count -gt 0
        set_color 808080
        echo -n " %$job_count"
    end

    if test $last_status -eq 0
        set_color 00d96b
    else
        set_color f30928
        echo -n " $last_status"
    end
    echo -n ' > '
    set_color normal
end

function _prompt_path
    set -l repo (command git rev-parse --show-toplevel --show-prefix 2>/dev/null)
    if test $status -ne 0
        prompt_pwd
        return
    end

    set -l path @(path basename $repo[1])
    set -l subdir (string trim -r -c / -- "$repo[2]")
    if test -n "$subdir"
        set path $path/(prompt_pwd $subdir)
    end
    echo $path
end
