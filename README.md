# fish-fzf-docker

Docker helpers for fish powered by `fzf`.

## Install

```fish
fisher install paranoidi/fish-fzf-docker
```

## Requirements

- fish
- Docker CLI with a reachable Docker daemon
- fzf

## Commands

- `dps [-a|--all]`: pick one or more containers and print their IDs.
- `dshell [shell]`: pick a running container and open an interactive shell.
- `dstop [-k|--kill]`: pick running containers and stop or kill them.
- `dclean`: interactively prune dangling images, stopped containers, and unused volumes.
- `dexec [-f NAME] [-T] [-w DIR] [-u USER] -- CMD [ARGS...]`: run a command in a picked container.
- `dhelp`: show command and keybinding help.

## Fish keybindings

- `Ctrl-Alt-D`: pick Docker containers at the command line.
