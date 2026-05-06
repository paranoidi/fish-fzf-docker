function _fzf_search_docker --description "Pick a docker container and insert its name or short id into the commandline"
    if not command -q docker
        echo >&2
        echo "docker: command not installed" >&2
        commandline --function repaint
        return
    end

    if not docker info >/dev/null 2>&1
        echo >&2
        echo "docker daemon not reachable — is it running?" >&2
        commandline --function repaint
        return
    end

    set -l functions_dir (path dirname -- (functions --details (status function)))
    set -l preview_command 'set -p fish_function_path $argv[1]; __fish_fzf_docker_preview info $argv[2]'
    set -l logs_preview_command 'set -p fish_function_path $argv[1]; __fish_fzf_docker_preview logs $argv[2]'
    set -l env_preview_command 'set -p fish_function_path $argv[1]; __fish_fzf_docker_preview env $argv[2]'
    set -l preview "fish -c "(string escape -- $preview_command)" -- "(string escape -- $functions_dir)" {1}"
    set -l logs_preview "fish -c "(string escape -- $logs_preview_command)" -- "(string escape -- $functions_dir)" {1}"
    set -l env_preview "fish -c "(string escape -- $env_preview_command)" -- "(string escape -- $functions_dir)" {1}"

    set -l ctrl_i_bind 'ctrl-i:become(sh -c \'printf "%s\n" {+1}\')'

    set -l result (
        begin
            printf 'ID\tNAMES\tIMAGE\tSTATUS\n'
            docker ps -a --format '{{.ID}}\t{{.Names}}\t{{.Image}}\t{{.Status}}'
        end | __fish_fzf_docker_ps_format | \
        __fish_fzf_docker_fzf --multi \
            --height=60% \
            --reverse \
            --border \
            --header-lines=1 \
            --ansi \
            --delimiter=\t \
            --with-nth=4 \
            --prompt="docker> " \
            --accept-nth=2 \
            --border-label=" Enter=name · Ctrl-I=id · Ctrl-S info · Ctrl-L logs · Ctrl-E env · Ctrl-P toggle preview " \
            --preview=$preview \
            --preview-window=right:60%:wrap \
            --bind=$ctrl_i_bind \
            --bind="ctrl-e:change-preview($env_preview)+change-preview-window(right,60%,wrap,nofollow)" \
            --bind="ctrl-l:change-preview($logs_preview)+change-preview-window(right,60%,wrap,follow)" \
            --bind="ctrl-s:change-preview($preview)+change-preview-window(right,60%,wrap,nofollow)" \
            $fzf_docker_opts
    )

    test $status -eq 0; or begin
        commandline --function repaint
        return
    end

    test (count $result) -gt 0; or begin
        commandline --function repaint
        return
    end

    commandline --current-token --replace -- (string join ' ' $result)
    commandline --function repaint
end
