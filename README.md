# Dotfiles

This repository contains my dotfiles (configuration files for the tools I use)
and installation scripts for tools I commonly use. I try to keep my
configuration files neat and concise, only keeping the bits I actually use.
This repository mainly exists for my convenience, but you can use it as a
starting point if you like.

Currently, this repo contains dotfiles for the following tools:

- [Alacritty][alacritty] terminal emulator
- [bash] shell
- [Zed] editor
- [Helix] editor
- [git] version-control system
- [tmux] terminal multiplexer
- [vim] editor
- [android] command-line tool configuration (disables metrics)
- `sandbox`: runs coding agents inside [bubblewrap] (Linux only)

I use the [brush] shell as my main shell, which is compatible with bash.

Several of the configs assume the [srcery] colorscheme. I have configured that
in Alacritty, vim and tmux.

## Cloning

Clone this repository in your home folder. You can name it whatever you like,
but it'll only work if it's in your home folder.

    # clone the repo and its submodules into your home folder
    git clone --recurse-submodules https://github.com/xfbs/dotfiles ~/.dotfiles

This clones over HTTPS, which works on a fresh machine without an SSH key. To
push later, switch the remote to SSH:

    git -C ~/.dotfiles remote set-url origin git@github.com:xfbs/dotfiles

## Tools

To install tools, there are shell scripts in the `setup/` folder. Every script
installs a set of dependencies. It's recommended to read the scripts before
running them, so you know what they install. The scripts should work on Linux,
macOS and to some extent on FreeBSD.

On FreeBSD, install bash first, since the scripts need it:

    pkg install bash

`setup.sh` runs the scripts you name, in the right order (Homebrew first, then
Rust, since other scripts build tools with cargo), and stops at the first
failure:

    # only some of them
    bash setup.sh base devel rust

    # everything this platform supports
    bash setup.sh all

    # print what would run, without changing anything (or -n)
    bash setup.sh --dry-run all

    # upgrade system packages and update what's installed, install nothing new
    bash setup.sh --update all

    # remove what the scripts installed outside the system package manager
    bash setup.sh --remove lean android

The scripts:

- **brew**: Homebrew, on macOS
- **base**: everyday command-line tools (git, tmux, ripgrep, etc)
- **tailscale**: Tailscale, from its own repository on Fedora and Debian
- **writing**: mdbook, typst, zola
- **devel**: compilers, build systems, debuggers, languages, libraries
- **nix**: Nix, through the Determinate Systems installer
- **gtk**: GTK 4 and libadwaita, Xvfb and mutter for headless UI tests
- **rust**: rustup, Rust targets, cargo tools, sccache, mold
- **embedded**: ARM toolchain, embedded Rust targets, probe-rs
- **android**: Android CLI and SDK, emulator, Android Rust targets
- **claude**: Claude Code, from the latest release channel
- **lean**: elan, the Lean toolchain manager
- **ollama**: ollama, for running language models locally

Each script can also run on its own, as `bash setup/NAME.sh`.

## Configs

Activate the configs with `stow`:

    stow bash
    stow vim
    stow tmux
    stow git
    stow alacritty
    stow zed
    stow helix
    stow sandbox

The tool installation scripts don't stow these configs. The one exception is
the Android setup script, which stows the `android` config before it first runs
the Android CLI, so the CLI never records usage metrics.

Most configs are set up to use XDG paths, meaning that configuration files land
in `~/.config`. This keeps my home directory relatively neat, without having a
hundred stray files lying around.

### Alacritty

The terminal emulator I mainly use. It's configured with the [srcery]
colorscheme and the [CommitMono] font. I keep font configs and theme configs in
separate config files under `.config/alacritty/fonts` and
`.config/alacritty/themes`, so that I can easily switch between them. I also
configured a visual bell rather than an audible one.

### tmux

Uses sensible tmux defaults, with Vim-style key bindings, the [srcery] theme,
and a couple of popups. Plugins are loaded as git submodules. The prefix is
Ctrl-B, unless tmux is in a nested session, then it becomes Ctrl-A. I
explicitly disable mouse support, because it breaks the way I scroll in Vim.
tmux uses the brush shell if that is installed, otherwise your login shell.

For the keybindings, think of the H, J, K, L keys as arrows (H left, L right, J
down, K up).

- `prefix h/j/k/l`: jumps between panes
- `prefix H/J/K/L`: resizes the current pane
- `prefix C-h/C-l`: switches windows
- `prefix </>`: moves the current window
- `prefix |/-`: horizontal/vertical split

Two floating panes I configured:

- `prefix u`: shows htop
- `prefix S`: shows a floating terminal

### vim

A minimal config: mostly the defaults from tpope's [vim-sensible], plus a few
plugins. Plugins are git submodules rather than managed by a plugin manager.
Everything lives under XDG paths (`~/.config/vim`, with viminfo in
`~/.local/state/vim`), which needs vim 9.1 or newer.

- [srcery] colorscheme, the same as in tmux and Alacritty
- ctrlp: fuzzy file finder (`C-p`), respecting `.gitignore`
- better-whitespace: highlights trailing whitespace
- editorconfig and comment: built into vim (`gcc` toggles a comment)
- two-space indentation with spaces, spell checking on, no swap files

### git

Signs every commit with an SSH key (a FIDO security key) and rebases on pull.
The default branch is `main`, and git-lfs is set up. The name, email and
signing key are mine, so change them if you use this config.

- `~/.config/git/config.local`: untracked per-machine overrides
- `~/.config/git/ignore`: global ignores (macOS `.DS_Store`, Claude's local
  settings)

### bash

I mostly use [brush], which is compatible with bash, so this config works for
either. These files live in the home folder, since bash doesn't read XDG paths.

- `.profile`: environment variables and `PATH`, in plain POSIX sh. Untracked
  per-machine settings go in `~/.profile.local`.
- `.bashrc`: interactive settings: history, completion, colors, prompt.
  Untracked per-machine additions go in `~/.bashrc.d/`.
- `.bash_profile`: loads both, for login shells.

### sandbox

A script in the local binary path that runs a command, usually a coding agent,
inside a [bubblewrap] sandbox. Linux only. The base setup script installs
bubblewrap.

    cd ~/Projects/foo
    sandbox claude
    sandbox --rw ~/.cargo opencode

It is setup to mount the root filesystem as read-only, only mounts the current
working directory as read-write, along with a private temp folder. It hides
some sensitive config files. It has network access, but no access to sudo, the
SSH agent, tmux or D-Bus. For more details, read the script itself.

## Workflow

I tend to work on macOS or on Linux. I usually work on a laptop (either a
macbook or a thinkpad), and I have a few stationary Linux machines that I can
log into remotely for long-running work, things that need a bit more horsepower
for compilation, or things that only run on Linux. I use [Tailscale] to connect
to them.

I always work inside tmux. Per project, I have one window in tmux, which I
label with the project name. Every window is a split view, one side being vim
and the other side being a shell, or sometimes an AI assistant, depending on
what I'm doing.

## Updating

The `update.sh` script allows you to update the dotfiles. It will update the
repository (pulling in new changes) and update tools you have installed.

    bash update.sh

NB: If there are new dotfiles added to existing configs, you may still need
to run `stow` on them in order to link them.

## Notes

- These dotfiles require a recent version of vim (9.1 or newer)
- The Zed and Alacritty config files need [CommitMono] and Inter to be installed.
- The scripts are safe to re-run. Installed packages are skipped. Rust tools,
  rustup, elan, Nix, Claude Code and the Android SDK get updated on every run.
  ollama is only installed once. `setup/ollama.sh` prints how to update it.
- After stowing the Bash config, open a new login shell. The profile is only
  read at startup. Similarly, after installing some of the tools, you may need
  to open a new shell so the configuration files are re-read.
- Some tools aren't available for every operating system or architecture
  (Debian, FreeBSD, aarch64). The scripts skip them there with a warning.

## License

Licensed as [MIT](LICENSE.md).

[Alacritty]: https://alacritty.org/
[bash]: https://www.gnu.org/software/bash/
[Zed]: https://zed.dev/
[Helix]: https://helix-editor.com/
[git]: https://git-scm.com/
[tmux]: https://github.com/tmux/tmux/wiki
[vim]: https://www.vim.org/
[brush]: https://brush.sh/
[vim-sensible]: https://github.com/tpope/vim-sensible
[android]: https://developer.android.com/cli
[srcery]: https://srcery.sh/
[CommitMono]: https://commitmono.com/
[Tailscale]: https://tailscale.com/
[bubblewrap]: https://github.com/containers/bubblewrap
