# Dotfiles

These are my dotfiles. These configurations are what I use on a daily basis. I
keep them as basic as possible.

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

## Usage

This repository comes with scripts to install the packages I use on a daily
basis, and configuration for them. 

### Cloning

Clone this repository in your home folder. You can name it whatever you like,
but it'll only work if it's in your home folder.

    # clone the repo and its submodules somewhere under $HOME
    git clone --recurse-submodules https://github.com/xfbs/dotfiles ~/.dotfiles

This clones over HTTPS, which works on a fresh machine without an SSH key. To
push later, switch the remote to SSH:

    git -C ~/.dotfiles remote set-url origin git@github.com:xfbs/dotfiles

### Tools

To install tools, there are shell scripts in the `setup/` folder. Every script
installs a set of dependencies. It's recommended to read the scripts before
running them, so you know what they install. The scripts should work on Linux,
macOS and to some extent on FreeBSD.

On FreeBSD, install bash first, since the scripts need it:

    pkg install bash

It's recommended to run the Rust setup first, because many of the installation
scripts need a Rust toolchain to build and install Rust-based tools.

    # rust toolchains and utilities
    bash setup/rust.sh

    # base utilities
    bash setup/base.sh

    # development tools (compilers, build systems, etc)
    bash setup/devel.sh

    # android development tools (android cli, emulator; needs rust.sh)
    bash setup/android.sh

    # everything needed for embedded development (rust targets, tools; needs rust.sh)
    bash setup/embedded.sh

    # everything needed to build and test GTK applications
    bash setup/gtk.sh

    # everything needed for writing and publishing
    bash setup/writing.sh

### Installation

Activate the configs with `stow`:

    stow bash
    stow vim
    stow tmux
    stow git
    stow alacritty
    stow zed
    stow helix

The `android` config is stowed by `setup/android.sh`, before it first runs
the Android CLI.

## Notes

- These dotfiles require a recent version of vim (9.1 or newer)
- The Zed and Alacritty config files need CommitMono and Inter to be installed.
- The scripts are safe to re-run. Installed packages are skipped. Rust tools,
  rustup and the Android SDK get updated on every run.
- Some packages are not packaged for all operating systems or architectures
  (Debian, FreeBSD, aarch64) and are skipped there.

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
