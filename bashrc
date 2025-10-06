# NOTE: It is recommended to make language settings in ~/.profile rather than
# here, since multilingual X sessions would not work properly if LANG is over-
# ridden in every subshell.

test -s ~/.alias && . ~/.alias || true

PATH=$PATH:"$HOME"/.bin
PATH=$PATH:"$HOME"/go/bin

# Aliases
alias vim="nvim"
alias python="python3.13"

# Binds 
bind '"\C-f": "sessionizer\n"'
