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

I use the [brush] shell as my main shell, which is compatible with bash.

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

`setup.sh` runs the scripts you name, in the right order (Rust first, since
other scripts build tools with cargo), and stops at the first failure:

    # only some of them
    bash setup.sh base devel rust

    # everything this platform supports; others are skipped with a warning
    bash setup.sh all

    # print what would run, without changing anything (or -n)
    bash setup.sh --dry-run all

The scripts:

- **android**: Android CLI and SDK, emulator, Android Rust targets
- **base**: everyday command-line tools (git, tmux, ripgrep, etc)
- **devel**: compilers, build systems, debuggers, languages, libraries
- **embedded**: ARM toolchain, embedded Rust targets, probe-rs
- **gtk**: GTK 4 and libadwaita, Xvfb and mutter for headless UI tests
- **lean**: elan, the Lean toolchain manager
- **nix**: Nix, through the Determinate Systems installer
- **ollama**: ollama, for running language models locally
- **rust**: rustup, Rust targets, cargo tools, sccache, mold
- **writing**: mdbook, typst, zola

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

The tool installation scripts don't stow these configs. The one exception is
the Android setup script, which stows the `android` config before it first runs
the Android CLI, so the CLI never records usage metrics.

## Notes

- These dotfiles require a recent version of vim (9.1 or newer)
- The Zed and Alacritty config files need CommitMono and Inter to be installed.
- The scripts are safe to re-run. Installed packages are skipped. Rust tools,
  rustup, elan, Nix and the Android SDK get updated on every run. ollama is
  only installed once; `setup/ollama.sh` prints how to update it.
- After stowing the Bash config, open a new login shell. The profile is only
  read at startup. Similarly, after installing some of the tools, you may need
  to open a new shell so the configuration files are re-read.
- Machine-specific environment goes in `~/.profile.local`, which `~/.profile`
  loads and which isn't tracked here.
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
[android]: https://developer.android.com/cli
