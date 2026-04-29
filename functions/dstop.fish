function dstop --description "Pick running container(s) via fzf and stop or kill them"
    __fish_fzf_docker_check; or return

    argparse --name=dstop 'k/kill' -- $argv
    or return

    set -l ids (dps)
    or return

    test -n "$ids[1]"; or return

    set -l verb stop
    set -q _flag_kill && set verb kill

    echo "📦 Docker $verb on:"
    for id in $ids
        echo "  $id"
    end

    docker $verb $ids
end
