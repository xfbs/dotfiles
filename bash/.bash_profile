# ~/.bash_profile
#
# Bash login shells. Load the environment, then the interactive config.

if [ -f ~/.profile ]; then
    . ~/.profile
fi

if [ -f ~/.bashrc ]; then
    . ~/.bashrc
fi
