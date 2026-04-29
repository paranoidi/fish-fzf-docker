function dexec --description "Pick a running container and run a command inside it"
    __fish_fzf_docker_check; or return

    argparse --name=dexec --ignore-unknown 'f/filter=' 'T/no-tty' 'w/workdir=' 'u/user=' -- $argv
    or return

    if test (count $argv) -eq 0
        echo "dexec: missing command (use -- to separate flags)" >&2
        echo "usage: dexec [-f NAME] [-T] [-w DIR] [-u USER] -- CMD [ARGS...]" >&2
        return 2
    end

    set -l id (__fish_fzf_docker_pick $_flag_filter)
    or return

    set -l exec_args -i
    set -q _flag_no_tty; or set -a exec_args -t
    set -q _flag_workdir; and set -a exec_args -w $_flag_workdir
    set -q _flag_user; and set -a exec_args -u $_flag_user

    echo "📦 Running in $id: docker exec $exec_args $id $argv" >&2
    docker exec $exec_args $id $argv
end
