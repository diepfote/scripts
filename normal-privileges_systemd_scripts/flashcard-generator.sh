#!/usr/bin/env bash

set -o pipefail  # propagate errors
set -u  # exit on undefined
set -e  # exit on non-zero return value
#set -f  # disable globbing/filename expansion
shopt -s failglob  # error on unexpaned globs


docx="$(~/.bin/read-ini-setting ~/.config/personal/services.conf docx flashcard-gen)"
voc="$(~/.bin/read-ini-setting ~/.config/personal/services.conf voc flashcard-gen)"
flash="$(~/.bin/read-ini-setting ~/.config/personal/services.conf flashcards flashcard-gen)"


# ----------------
# gdrive sync START

# remove stale files
rm "$docx"/*.txt

# sync docx files (Sani and Vocabulary) from google drive to the local machine
#
# only sync .docx in the root dir, anything else is ignored
rclone sync gdrive: "$docx"  --filter "+ /*.docx" --filter "- **"

for f in "$docx"/*.docx; do docx2txt "$f"; done

# gdrive sync END
# ----------------

for f in "$docx"/"Flashcards -"*.txt; do
  echo "[.] flash $f"  >&2
  # remove the prefix
  # replace all slashes with dashes
  # replace ext: ".docx" to ".md"
  new_name="$(basename "$f" | sed 's#Flashcards - ## ; s#／#-#g ; s#.txt#.md#')"
  tr -d '\r' < "$f" > "${flash}/${new_name}"
done

for f in "$docx"/"vocabulary -"*.txt; do
  if [[ "$f" =~ .*scratchpad.* ]]; then
    echo "[.] skip voc $f"  >&2
    continue
  else
    echo "[.] voc $f"  >&2
  fi

  # remove the prefix
  new_name="$(basename "$f" | sed 's#vocabulary - ##')"
  tr -d '\r' < "$f" > "$voc"/"$new_name"
done


# regenerate flashcards
for f in "$voc"/*.txt; do echo ---; echo "$f:"; ~/Repos/python/tools/bin/flashcard-gen "$f" > "$flash"/"$(basename "$f" | sed -r 's#.txt$#.md#')"; done 


