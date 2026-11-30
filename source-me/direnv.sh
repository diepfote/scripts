#!/usr/bin/env bash

# Q: WHY?
# A: Make long running .envrc loads cancellable

eval "$(direnv hook bash 2>/dev/null || true)"

# the real _direnv_hook logic now lives in _drenv_hook_orig
# (effectively a rename)
_direnv_hook_orig=$(declare -f _direnv_hook)
eval "${_direnv_hook_orig/_direnv_hook/_direnv_hook_inner}"

# what is called in `PROMPT_COMMAND`,
# so we do not have to update the name in there
# (it works out of the box)
#
_direnv_hook() {
  trap 'direnv deny' INT  # do not reload direnv on CTRL-C, just stop
_direnv_hook_inner "$@"
  local ret=$?
  trap - INT
  return $ret
}
