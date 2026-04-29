function dclean --description "Interactively prune dangling images, stopped containers, and unused volumes"
    __fish_fzf_docker_check; or return

    echo "━━━ docker disk usage ━━━"
    docker system df
    echo ""

    set -l dangling_count (docker images -f dangling=true -q | wc -l | string trim)
    set -l stopped_count (docker ps -a -f status=exited -f status=created -q | wc -l | string trim)
    set -l volume_count (docker volume ls -f dangling=true -q | wc -l | string trim)

    read -l -P "Prune $dangling_count dangling image(s)? [y/N] " ans
    if test "$ans" = y -o "$ans" = Y
        docker image prune -f
    end

    read -l -P "Prune $stopped_count stopped container(s)? [y/N] " ans
    if test "$ans" = y -o "$ans" = Y
        docker container prune -f
    end

    read -l -P "Prune $volume_count unused volume(s)? [y/N] " ans
    if test "$ans" = y -o "$ans" = Y
        docker volume prune -f
    end

    echo ""
    echo "━━━ after cleanup ━━━"
    docker system df
end
