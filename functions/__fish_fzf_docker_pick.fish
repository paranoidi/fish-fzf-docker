function __fish_fzf_docker_pick --description "Resolve a single running container id; auto-pick if exactly one filter match, otherwise fzf"
    set -l name_filter $argv[1]

    if test -n "$name_filter"
        set -l matches (docker ps --filter "name=$name_filter" --format '{{.ID}}')
        switch (count $matches)
            case 0
                echo "no running container matches name=$name_filter" >&2
                return 1
            case 1
                echo $matches[1]
                return 0
        end
    end

    set -l id (dps | head -n1)
    test -n "$id"; or return 1
    echo $id
end
