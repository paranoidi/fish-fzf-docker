function dps --description "Pick docker container(s) via fzf, print selected id(s) to stdout"
    __fish_fzf_docker_check; or return

    argparse --name=dps 'a/all' -- $argv
    or return

    set -l ps_flags
    if set -q _flag_all
        set ps_flags -a
    end

    set -l functions_dir (path dirname -- (functions --details (status function)))
    set -l preview_command 'set -p fish_function_path $argv[1]; __fish_fzf_docker_preview info $argv[2]'
    set -l logs_preview_command 'set -p fish_function_path $argv[1]; __fish_fzf_docker_preview logs $argv[2]'
    set -l env_preview_command 'set -p fish_function_path $argv[1]; __fish_fzf_docker_preview env $argv[2]'
    set -l preview "fish -c "(string escape -- $preview_command)" -- "(string escape -- $functions_dir)" {1}"
    set -l logs_preview "fish -c "(string escape -- $logs_preview_command)" -- "(string escape -- $functions_dir)" {1}"
    set -l env_preview "fish -c "(string escape -- $env_preview_command)" -- "(string escape -- $functions_dir)" {1}"

    set -l selected (
        begin
            printf 'ID\tNAMES\tIMAGE\tSTATUS\tPORTS\n'
            docker ps $ps_flags --format '{{.ID}}\t{{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
        end | __fish_fzf_docker_ps_format | \
        __fish_fzf_docker_fzf --multi \
            --height=60% \
            --reverse \
            --border \
            --header-lines=1 \
            --ansi \
            --delimiter=\t \
            --with-nth=4 \
            --accept-nth=1 \
            --prompt="container> " \
            --border-label=" Ctrl-S info · Ctrl-L logs · Ctrl-E env · Ctrl-P toggle preview " \
            --preview=$preview \
            --preview-window=right:60%:wrap \
            --bind="ctrl-p:toggle-preview" \
            --bind="ctrl-e:change-preview($env_preview)+change-preview-window(right,60%,wrap,nofollow)" \
            --bind="ctrl-l:change-preview($logs_preview)+change-preview-window(right,60%,wrap,follow)" \
            --bind="ctrl-s:change-preview($preview)+change-preview-window(right,60%,wrap,nofollow)"
    )

    test $status -eq 0; or return

    printf '%s\n' $selected
end
