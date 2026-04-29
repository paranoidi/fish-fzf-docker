if status is-interactive
    for mode in default insert
        bind --mode $mode \e\cD _fzf_search_docker
    end
end
