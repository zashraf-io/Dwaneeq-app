#!/bin/sh
# Fails if private data or secrets are about to be published.
#   sh tool/check_private.sh            checks what is staged for commit
#   sh tool/check_private.sh <commit>   checks that commit
# Only file names are printed, never the secret itself.
commit="$1"
failed=0

if [ -n "$commit" ]; then
  names=$(git -c core.quotepath=off ls-tree -r --full-tree --name-only "$commit") || exit 2
else
  names=$(git -c core.quotepath=off ls-files --cached) || exit 2
fi

report() {
  echo "BLOCKED: $1"
  echo "$2" | sed 's/^/  /'
  failed=1
}

bad=$(printf '%s\n' "$names" | grep -iE \
  -e '\.(db|sqlite|sqlite3|csv|jks|keystore|p12|pfx|pem|age|apk|aab)$' \
  -e '\.(db|sqlite|sqlite3)[-.]' \
  -e '(^|/)\.env($|\.)' \
  -e '(^|/)key\.properties$' \
  -e 'notes[^/]*\.txt$' \
  -e '\.dwaneeq\.json$' \
  -e '(^|/)service-account[^/]*\.json$' \
  -e '(^|/)private/' | grep -vE '(^|/)\.env\.example$')
[ -n "$bad" ] && report "private file type" "$bad"

# $1 = description, $2 = pattern
search() {
  if [ -n "$commit" ]; then
    found=$(git grep -laE -e "$2" "$commit" -- ':/')
  else
    found=$(git grep -laE --cached -e "$2" -- ':/')
  fi
  status=$?
  if [ "$status" -gt 1 ]; then
    echo "The check itself failed: $1"
    exit 2
  fi
  [ -n "$found" ] && report "$1" "$found"
}

search "SQLite database (any file name)" '^SQLite format [3]'
search "private key" '-----BEGIN [A-Z ]*PRIVATE KEY'
search "backup decryption key" 'AGE-SECRET-KEY-1[0-9A-Z]{20}'
search "Supabase secret key" 'sb_secret_[A-Za-z0-9_-]{10}'
search "login token or old-style Supabase key" 'eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}'
search "database address with password" 'postgres(ql)?://[^:/@[:space:]]+:[^@[:space:]]+@'
search "GitHub token" '(gh[pousr]_[A-Za-z0-9]{30}|github_pat_[A-Za-z0-9_]{30})'
search "Google client secret" 'GOCSPX-[A-Za-z0-9_-]{20}'

if [ "$failed" -ne 0 ]; then
  echo
  echo "Nothing was published. Unstage the file with: git rm --cached <file>"
  exit 1
fi
