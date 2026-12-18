#!/usr/bin/env bash

script_dir="$HOME/Repos/scripts"
source "$script_dir/source-me/common-functions.sh"

_hashcard_decks_complete ()
{
  flash="$(~/.bin/read-ini-setting ~/.config/personal/services.conf flashcards flashcard-gen)"
  DIR_TO_COMPLETE="$flash" FILE_SUFFIX_TO_REMOVE=.md  _complete_files_and_dirs
}

complete -o filenames -F _hashcard_decks_complete hc-drill-deck

