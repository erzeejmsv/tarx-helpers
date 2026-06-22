# shellcheck shell=bash

die() {
  printf 'tarx: %s\n' "$*" >&2
  exit 1
}

load_config() {
  local file="$1"
  TARX_CREATE_FLAGS="-czf"
  TARX_EXTRACT_FLAGS="-xzf"
  TARX_MAX_MEMBERS="10000"

  [[ -f "$file" ]] || return 0

  local line key value
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%%#*}"
    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    [[ -z "$line" ]] && continue
    [[ "$line" == \[*\] ]] && continue
    [[ "$line" == *=* ]] || continue

    key="${line%%=*}"
    value="${line#*=}"
    key="${key%"${key##*[![:space:]]}"}"
    key="${key#"${key%%[![:space:]]*}"}"
    value="${value#"${value%%[![:space:]]*}"}"
    value="${value%"${value##*[![:space:]]}"}"
    value="${value%\'}"
    value="${value#\'}"
    value="${value%\"}"
    value="${value#\"}"

    case "$key" in
      create_flags) TARX_CREATE_FLAGS="$value" ;;
      extract_flags) TARX_EXTRACT_FLAGS="$value" ;;
      max_members) TARX_MAX_MEMBERS="$value" ;;
    esac
  done < "$file"
}

is_safe_relpath() {
  local path="$1"
  [[ -n "$path" ]] || return 1
  [[ "$path" != /* ]] || return 1
  [[ "$path" != *'//'* ]] || return 1

  local trimmed="${path%/}"
  [[ -n "$trimmed" ]] || return 1

  local -a parts
  IFS='/' read -r -a parts <<< "$trimmed"
  local part
  for part in "${parts[@]}"; do
    [[ -n "$part" ]] || return 1
    [[ "$part" != "." && "$part" != ".." ]] || return 1
  done
  return 0
}

check_archive_paths() {
  local archive="$1"
  local listing
  listing="$(tar -tf "$archive")" || return 1

  local count=0 entry
  while IFS= read -r entry; do
    count=$((count + 1))
    if (( count > TARX_MAX_MEMBERS )); then
      printf 'tarx: archive exceeds max_members=%s\n' "$TARX_MAX_MEMBERS" >&2
      return 1
    fi
    if ! is_safe_relpath "$entry"; then
      printf 'tarx: unsafe archive path: %s\n' "$entry" >&2
      return 1
    fi
  done <<< "$listing"
  return 0
}

create_archive() {
  local archive="$1"
  shift
  (( $# > 0 )) || die "create needs at least one path"

  local path
  for path in "$@"; do
    [[ -e "$path" ]] || die "missing path: $path"
    is_safe_relpath "$path" || die "unsafe input path: $path"
  done

  # shellcheck disable=SC2086
  tar $TARX_CREATE_FLAGS "$archive" "$@" || die "tar create failed"
}

extract_archive() {
  local archive="$1"
  local dest="$2"
  [[ -f "$archive" ]] || die "archive not found: $archive"
  mkdir -p -- "$dest" || die "cannot create destination: $dest"
  check_archive_paths "$archive" || die "archive rejected"
  # shellcheck disable=SC2086
  tar $TARX_EXTRACT_FLAGS -C "$dest" "$archive" || die "tar extract failed"
}

list_archive() {
  local archive="$1"
  [[ -f "$archive" ]] || die "archive not found: $archive"
  tar -tf "$archive"
}
