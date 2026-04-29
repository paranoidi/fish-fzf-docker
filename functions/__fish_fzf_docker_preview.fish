function __fish_fzf_docker_preview --description "Render docker container fzf previews"
    set -l mode $argv[1]
    set -l cid $argv[2]

    test -n "$cid"; or return 1

    switch $mode
        case info
            printf "\033[1;36m─── %s ───\033[0m\n" "$cid"
            docker inspect --format "Name:     {{.Name}}" "$cid" 2>/dev/null
            docker inspect --format "Image:    {{.Config.Image}}" "$cid" 2>/dev/null
            docker inspect --format "Status:   {{.State.Status}} (exit {{.State.ExitCode}}, restarts {{.RestartCount}})" "$cid" 2>/dev/null
            docker inspect --format "Started:  {{.State.StartedAt}}" "$cid" 2>/dev/null

            set -l health (docker inspect --format "{{if .State.Health}}{{.State.Health.Status}}{{end}}" "$cid" 2>/dev/null)
            test -n "$health"; and echo "Health:   $health"

            set -l cmd (docker inspect --format '{{.Path}} {{join .Args " "}}' "$cid" 2>/dev/null)
            string match -rq '\S' -- "$cmd"; and echo "Cmd:      $cmd"

            set -l entrypoint (docker inspect --format '{{join .Config.Entrypoint " "}}' "$cid" 2>/dev/null)
            test -n "$entrypoint"; and echo "Entry:    $entrypoint"

            set -l workdir (docker inspect --format "{{.Config.WorkingDir}}" "$cid" 2>/dev/null)
            test -n "$workdir"; and echo "WorkDir:  $workdir"

            set -l user (docker inspect --format "{{.Config.User}}" "$cid" 2>/dev/null)
            test -n "$user"; and echo "User:     $user"

            set -l restart_policy (docker inspect --format "{{.HostConfig.RestartPolicy.Name}}" "$cid" 2>/dev/null)
            test "$restart_policy" != no; and test -n "$restart_policy"; and echo "Restart:  $restart_policy"
            echo ""

            set -l networks (docker inspect --format '{{range $k,$v := .NetworkSettings.Networks}}{{$k}}: {{$v.IPAddress}}{{println}}{{end}}' "$cid" 2>/dev/null | string collect)
            __fish_fzf_docker_preview_section networks "$networks"

            set -l ports (docker inspect --format '{{range $p,$b := .NetworkSettings.Ports}}{{$p}}{{if $b}} -> {{(index $b 0).HostIp}}:{{(index $b 0).HostPort}}{{end}}{{println}}{{end}}' "$cid" 2>/dev/null | string collect)
            __fish_fzf_docker_preview_section ports "$ports"

            set -l mounts (docker inspect --format "{{range .Mounts}}{{.Type}}  {{.Source}} -> {{.Destination}}{{println}}{{end}}" "$cid" 2>/dev/null | string collect)
            __fish_fzf_docker_preview_section mounts "$mounts"

            set -l stats (docker stats --no-stream --format "CPU: {{.CPUPerc}}  MEM: {{.MemUsage}} ({{.MemPerc}})  NET: {{.NetIO}}  BLOCK: {{.BlockIO}}" "$cid" 2>/dev/null | string collect)
            __fish_fzf_docker_preview_section stats "$stats"
        case logs
            printf "\033[1;36m─── logs %s (live, Ctrl-I to stop) ───\033[0m\n" "$cid"
            docker logs --tail 200 -f "$cid" 2>&1
        case env
            printf "\033[1;36m─── env %s ───\033[0m\n" "$cid"
            set -l env (docker inspect --format "{{range .Config.Env}}{{.}}{{println}}{{end}}" "$cid" 2>/dev/null | string collect)

            if string match -rq '\S' -- "$env"
                printf "%s\n" "$env"
            else
                printf "(no environment variables)\n"
            end
        case '*'
            echo "unknown preview mode: $mode" >&2
            return 2
    end
end

function __fish_fzf_docker_preview_section --argument-names title body
    string match -rq '\S' -- "$body"; or return

    printf "\033[1;36m─── %s ───\033[0m\n%s\n\n" "$title" "$body"
end
