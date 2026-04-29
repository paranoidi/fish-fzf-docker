function dshell --description "Pick a running container via fzf and open an interactive shell"
    __fish_fzf_docker_check; or return

    set -l shell_cmd $argv[1]

    set -l id (dps | head -n1)
    or return

    test -n "$id"; or return

    echo "📦 Opening shell in $id (default: bash, fallback: sh)" >&2

    if test -n "$shell_cmd"
        docker exec -it $id $shell_cmd
        return $status
    end

    docker exec -it $id bash
    set -l rc $status
    if test $rc -ne 0
        echo "bash unavailable in $id (exit $rc), falling back to sh..." >&2
        docker exec -it $id sh
        return $status
    end

    return $rc
end
