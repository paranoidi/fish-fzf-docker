function __fish_fzf_docker_check --description "Verify docker is installed and the daemon is reachable"
    if not command -q docker
        echo "docker: command not installed" >&2
        return 127
    end

    if not docker info >/dev/null 2>&1
        echo "docker daemon not reachable — is it running?" >&2
        return 1
    end
end
