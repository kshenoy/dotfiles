# dotfiles

Personal dotfiles — public half of a two-repo split:

| Repo | Contents |
|------|----------|
| `dotfiles/` (this repo) | bash, fish, tmux, herdr, vim, fzf, starship, bat, alacritty, ghostty, git, vscode |
| `dotfiles-priv/` | Per-host Claude config, Emacs config, archived TI scripts, services host tmux overrides |

## Structure

```
bash/         bashrc, aliases, completions, readline (inputrc), key-bindings
fish/         config.fish (comment only), conf.d/ (numbered, one file per topic), functions/
fzf/          fzf.bash (setup), fzf_functions.bash, key-bindings.bash, themes/
git/          config, ignore
tmux/         tmux.conf, tmuxw.bash (wrapper), tmux_completion.bash
herdr/        config.toml (terminal workspace manager; replacing tmux)
vim/          vimrc, gvimrc, plugin packs
alacritty/    Terminal config
ghostty/      Terminal config
starship/     Prompt config
bat/          Syntax highlighting config
vscode/       settings.json, keybindings.json, extensions.txt (lean VSCodeVim setup)
claude/       Claude Code instructions and settings (settings.json is generated; see claude/CLAUDE.md)
scripts/      standalone helper scripts, some linked into ~/.local/bin
```

Other directories (`ctags/`, `ripgrep/`, `unison/`, `vnc/`, `xfce4/`, `Xresources`, `xinitrc`,
`Brewfile`) hold the matching tool's config.

## Installing

`make <target>` links one tool's config from this repo into place (`make all` does everything). Targets are
idempotent: an existing link or directory is left alone, and each recipe is a plain `ln -svTf` or a clone, so
`make -n <target>` shows exactly what will happen first.

Link only what is tracked where a tool keeps its own state beside its config, as `fish` (`fish_variables`, `themes/`,
Fisher plugins) and `herdr` (sockets, logs, sessions) do. Link the whole directory where it holds only config.

`setup_root` links the same directories into the root account's home on a machine where the main user owns them.

## How it loads

The main entry point is `bash/bashrc`, which sources modular files in order:

```
bashrc
├── ~/.bashrc_local_init      (this machine only: work env, module loads, FZF_HOME/FZF_GIT_HOME)
├── aliases.sh
├── completions.sh
├── key-bindings.sh
├── utils/alert.sh
├── utils/man.sh
├── utils/navigation.sh
├── utils/path.sh
├── fzf/fzf.bash        (sources fzf_functions.bash, key-bindings.bash)
└── ~/.bashrc_local_override  (this machine only: work-specific overrides)
```

## Fish

`conf.d/` files are sourced in the order of their numeric prefix, so the prefix is the load order:

| File | Role |
|------|------|
| `00-host-init.fish` | Per-host settings, selected by `hostname -s`: `FZF_GIT_HOME`, Homebrew, host functions. |
| `10-env.fish`, `20-path.fish` | Environment variables and `PATH`. |
| `30-theme.fish`, `40-starship.fish`, `50-zoxide.fish` | Interactive-only setup. |
| `60-fzf.fish` | fzf and fzf-git.sh integration, with the `C-f` bindings. |
| `70-key-bindings.fish` | Remaining key bindings. |

To add a machine, add a `case <hostname>` to the switch in `00-host-init.fish`. Check `hostname -s` on the machine
first.

## Key conventions

**fzf bindings** use a `C-f` prefix instead of fzf's defaults (`C-t`/`M-c`).
Git bindings use `C-g` via fzf-git.sh. See `fzf/key-bindings.bash` and `fish/conf.d/60-fzf.fish`. The
`C-g C-g C-s` / `C-g C-g C-h` chords run `git st` / `git lg` in both shells.

**Function naming** uses `-` as namespace separator for public functions (`fzf-git-status`, etc.)
matching fzf-git.sh conventions — bare `::` is invalid in POSIX/sh mode. A leading `__` marks a
private helper not meant to be called directly (`tmuxw`'s `__exe`/`__rename_pane`/etc.,
`bash/utils/query.sh`'s `__help`/`__parse_args`/etc.).

**FZF_HOME** points to the fzf install (`~/.local/install/fzf`); **FZF_GIT_HOME** independently
points to the fzf-git.sh install (`~/.local/share/fzf-git.sh`). Both silently no-op if unset. Bash returns from
`fzf/fzf.bash` early without `FZF_HOME` (no fzf setup at all); Fish loads fzf whenever it is installed and sets
`FZF_GIT_HOME` per host in `00-host-init.fish`.
