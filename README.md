# Dotfiles

These are my dotfiles. These configurations are what I use on a daily basis. I
keep them as basic as possible.

Currently, this repo contains dotfiles for the following tools:

- [Alacritty][alacritty] terminal emulator
- [bash] shell
- [Zed] editor
- [git] version-control system
- [tmux] terminal multiplexer
- [vim] editor

I use the [brush] shell as my main shell, which is compatible with bash.

## Usage

### Dependencies

Depending on which system you use, you need to install a few packages.

    # macOS
    brew install stow git tmux vim brush

    # Fedora
    sudo dnf install stow git tmux vim
    cargo install brush

    # Debian
    sudo apt install stow git tmux vim
    cargo install brush


### Installation

Clone this repository in your home folder. You can name it whatever you like,
but it'll only work if it's in your home folder.


    # clone the repo somewhere under $HOME
    git clone git@github.com:xfbs/dotfiles ~/.dotfiles

    # fetch and setup the submodules
    cd ~/.dotfiles
    git submodule update --init

Activate the configs with `stow`:

    stow bash
    stow vim
    stow tmux
    stow git

## Notes

- These dotfiles require a recent version of vim (9.1 or newer)
- The Zed and Alacritty config files need CommitMono and Inter to be installed.

## License

Licensed as [MIT](LICENSE.md).

[Alacritty]: https://alacritty.org/
[bash]: https://www.gnu.org/software/bash/
[Zed]: https://zed.dev/
[git]: https://git-scm.com/
[tmux]: https://github.com/tmux/tmux/wiki
[vim]: https://www.vim.org/
[brush]: https://brush.sh/
