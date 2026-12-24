#!/usr/bin/env bash
#homework
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/config.sh"
source "$SCRIPT_DIR/logger.sh"
source "$SCRIPT_DIR/notifier.sh"

SUCCESS=0

tmp=$(mktemp -d)

log INFO "Backup has been started"

#watchdog
"$SCRIPT_DIR/watchdog.sh" $$ &
WATCHDOG_PID=$!

SUCCESS=1

SRC="${1:?user: $0 <folder> [where]}"
DEST="${2:-$HOME/backups}"

#helpers
row() { printf '%s%*s %s\n' "$1" $((22 - ${#1})) '' "$2"; }

json_get() {   
  printf '%s\n' "$2" | sed -n "/\"$1\": *\"/{s/.*\"$1\": *\"\([^\"]*\)\".*/\1/;p;q}"
}

human() {
    local b=$1 i=0 frac=0 units=(B KB MB GB TB)
    while (( b >= 1024 && i < 4 )); do
    frac=$(( (b % 1024) * 10 / 1024 ))
    b=$(( b / 1024 ))
    i=$(( i + 1 ))
    done
    if( i == 0); then echo "$b B"; else echo "$b.frac ${units=[$i]}"; fi
}

[[ -d "$SRC" ]] || { echo "error: Duq lox eq, ha mek el '$SRC' - isn't a folder" >&2; exit 1; }
mkdir -p "$DEST/.fim"

src_abs=$(cd "$SRC" && pwd -P)
dest_abs=$(cd "$DEST" && pwd -P)
if [[ "${dest_abs,,}/" == "${src_abs,,}/"* ]]; then
  echo "err" >&2
  exit 1;
fi

#archive file
STAMP=$(date +%Y%m%d-%H%M%S)
NAME="backup_$STAMP"
ARCHIVE="$DEST/$NAME.tar.gz"
key=$(printf '%s' "${src_abs,,}" | sha256sum | cut -c1-12)
base="$DEST/.fim/$key.sha"

scan_files() {
  (cd "$src_abs" && find . -type f -exec sha256sum {} +) > "$tmp/now.sha" || {
    echo "err: failed to read part of the files, busy with another program" >&2
    exit 1
  }
  find "$src_abs" -type f -printf '%s\t%TY-%Tm-%Td %TH:%TM\t%P\n' > "$tmp/list.tsv"
}

file_status() {
  local n total size when path cnt ext
  n=$(wc -l < "$tmp/list.tsv")
  if (( n==0 )); then
    echo "Axi banken datarka"
    return 0
  fi
  total=$(awk -F'\t' '{s += $1} END {print s + 0}' "$tmp/list.tsv")
  row "Files:"        "$n"
  row "Size:"  "$(human "$total")"

  IFS=$'\t' read -r size when path < <(sort -t$'\t' -k2,2r "$tmp/list.tsv" | head -n 1)
  row "Changed the last:" "$when  $path"

  echo "Largest:"
  while IFS=$'\t' read -r size when path; do
    printf '  %-10s %s\n' "$(human "$size")" "$path"
  done < <(sort -t$'\t' -k1,1nr "$tmp/list.tsv" | head -n 5)

  echo "Type:"
  while IFS=$'\t' read -r cnt ext; do
    printf '  %-6s %s\n' "$cnt" "$ext"
    done < <(awk -F'\t' '{
      f = $3; sub(/.*\//, "", f)
      k = split(f, p, ".")
      e = (k > 1 && p[1] != "") ? "." tolower(p[k]) : "(without expansion)"
      c[e]++
    } END { for (e in c) printf "%d\t%s\n", c[e], e }' "$tmp/list.tsv" |
    sort -t$'\t' -k1,1nr | head -n 5)
}

fim_report(){
  local changes new chg del
  if [[ ! -f "$base" ]]; then
    echo "There is no gays(standard) yet"
    return 0
  fi
  awk '
    NR == FNR { old[substr($0, 67)] = substr($0, 1, 64); next }
    {
      p = substr($0, 67); h = substr($0, 1, 64)
      if (!(p in old))        print "NEW    " p
      else if (old[p] != h)   print "CHANGED  " p
      seen[p] = 1
    }
    END { for (p in old) if (!(p in seen)) print "DELETED   " p }
  ' "$tmp/now.sha" | sort > "$tmp/fim.txt"

  changes=$(wc -l < "$tmp/fim.txt")
  if (( changes == 0)); then
    echo "no changes"
    return 0;
  fi
  cat "$tmp/fim.txt"
  new=$(grep -c '^NEW' "$tmp/fim.txt" || true)
  chg=$(grep -c '^CHANGED' "$tmp/fim.txt" || true)
  del=$(grep -c '^DELETED' "$tmp/fim.txt" || true)
  echo "Total: New $new, changed $chg, deleted $del"
}

show_identity
echo
scan_files
echo "=============== Status ==============="
row "Folder:" "$src_abs"
file_status
echo
echo "=============== FIM ==============="
fim_report
echo
echo "=============== backup ==============="
echo "archiving $src_abs ..."
tar -czf "$ARCHIVE" -C "$src_abs" .
(cd "$DEST" && sha256sum "$NAME.tar.gz" > "$NAME.tar.gz.sha256")
cp "$tmp/now.sha" "$base"

notify \
"Backup completed" \
"Archive created successfully."
kill "$WATCHDOG_PID" 2>/dev/null || true
echo "Ready: $ARCHIVE"
log INFO "Backup finished successfully: $ARCHIVE"