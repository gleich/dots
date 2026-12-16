function fish_mode_prompt
    switch $fish_bind_mode
        case default
            set_color --bold f0ec02
            echo -n 'N '
        case visual
            set_color --bold 2b95ff
            echo -n 'V '
        case replace replace_one
            set_color --bold f30928
            echo -n 'R '
    end
    set_color normal
end
