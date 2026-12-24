<div align="center">

# Overmind

**Process manager for Procfile-based applications and tmux.**

![GitHub Release](https://img.shields.io/github/v/release/DarthSim/overmind?display_name=tag)
![GitHub License](https://img.shields.io/github/license/DarthSim/overmind)

</div>

## About

Overmind starts every process in your `Procfile` inside a tmux session, so
they all run in one terminal with prefixed, colored output, and you can still
take over any one of them:

- `overmind start` (or `overmind s`): run the `Procfile` in the current directory
- `overmind connect web`: attach to the `web` process's tmux window (detach with your tmux prefix, then `d`)
- `overmind restart web`, `overmind stop web`: act on one process, leave the rest running
- `overmind run <command>`: run a one-off command with the same environment
- `overmind status`, `overmind quit`, `overmind kill`

Settings come from flags, `OVERMIND_*` variables, or `~/.overmind.env`,
`./.overmind.env` and `./.env`. tmux is installed as a dependency.

**[Read the documentation](https://github.com/DarthSim/overmind#readme)**
