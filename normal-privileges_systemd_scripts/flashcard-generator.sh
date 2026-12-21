#!/usr/bin/env bash

set -o pipefail  # propagate errors
set -u  # exit on undefined
set -e  # exit on non-zero return value
#set -f  # disable globbing/filename expansion
shopt -s failglob  # error on unexpaned globs

cleanup () {
  rm -r "$tmpdir_rumdl"
  set +x
}
trap cleanup EXIT
tmpdir_rumdl="$(mktemp -d)"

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

for f in "$docx"/*.docx; do

  if [[ "$f" =~ .*scratchpad.* ]]; then
    echo "[.] skip docx conversion for voc $f"  >&2
    continue
  else
    echo "[.] voc $f"  >&2
  fi

  docx2txt "$f" |& grep -vE 'Text extracted from|\s*' || true
done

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

  # remove the prefix
  new_name="$(basename "$f" | sed 's#vocabulary - ##')"
  tr -d '\r' < "$f" > "$voc"/"$new_name"
done


# regenerate flashcards
gen_failures=/tmp/flashcard-gen-failures.txt
echo >&2
echo "Open $gen_failures to check for txt to md translation failures"  >&2
echo -n > "$gen_failures"
for f in "$voc"/*.txt; do
  echo --- >> "$gen_failures"
  echo "$f:" >> "$gen_failures";
  ~/Repos/python/tools/bin/flashcard-gen "$f" > "$flash"/"$(basename "$f" | sed -r 's#.txt$#.md#')" 2>> "$gen_failures"
done


if command -v rumdl >/dev/null 2>&1; then

  rumdl_log="$tmpdir_rumdl"/rudml_run.txt


  echo >&2
  echo -n '[.] running rumdl check (markdown linter)' >&2

  if ! rumdl check --disable MD012,MD032,MD009,MD013,MD041,MD064,MD038 "$flash" 2>&1 > "$rumdl_log"; then
    if [ "$(uname)" != Darwin ]; then
      ntf send -t 'flashcard-gen failure' "rumdl errors: $(echo; sed 's#.*flashcards/##' "$rumdl_log")"
    else
      echo >&2; sed 's#.*flashcards/##' "$rumdl_log" >&2
    fi
  else
    echo >&2
  fi

else
  echo "[.] rumdl not installed, skipping markdown lint" >&2
fi
