#!/usr/bin/env bash

[[ $- != *i* ]] && return
if [ -n "$TMUX_FAILURE" ]; then
  # abort `tmux refresh-client`
  # AND do not modify `PROMPT_COMMAND` or `PS1`
  return
fi

unset PS1
# !! remember to escape dollar signs, otherwise PS1 caches the output !!
# export PS1="[ $GREEN\w$NC ]\n$ "



# IMPORTANT: remember we overwrite this on Mac OS
if ! declare -F _ps1 >/dev/null; then
  _ps1 () {
    if [[ "$PWD" =~ .*/THISWONTMATCH-EVER ]]; then
      if [ -n "$PS1_TAGGED" ]; then
        :
      else
        :
      fi
      PS1_TAGGED=true
    fi
    PS1="$(bash-helper)"
  }
fi

if [ -n "$ZSH" ]; then
  precmd () {
    _ps1
  }

  eval "$(direnv hook zsh 2>/dev/null || true)"
  eval "$(gh completion -s zsh 2>/dev/null || true)"
else
  # Assume BASH

  # looks like if we do not set this a 33k file expands to 433k!
  #
  shopt -s histappend

  unset PROMPT_COMMAND
  export PROMPT_COMMAND="_ps1; history -a; history -n"

  ######## leave these ↓ here - will modify PROMPT_COMMAND
  #
  source ~/Repos/scripts/source-me/direnv.sh
  eval "$(gh completion -s bash 2>/dev/null || true)"
fi
