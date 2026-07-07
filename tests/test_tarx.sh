#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/tarx_common.sh
source "$ROOT_DIR/lib/tarx_common.sh"

fail() {
  printf 'test failed: %s\n' "$*" >&2
  exit 1
}

assert_file() {
  local path="$1"
  [[ -f "$path" ]] || fail "missing file: $path"
}

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

is_safe_relpath 'dir/file.txt' || fail 'relative path accepted'
is_safe_relpath 'dir/' || fail 'directory path accepted'
if is_safe_relpath '/abs/file'; then fail 'absolute path rejected'; fi
if is_safe_relpath '../escape'; then fail 'parent path rejected'; fi
if is_safe_relpath 'a/../b'; then fail 'embedded parent rejected'; fi
if is_safe_relpath 'a//b'; then fail 'double slash rejected'; fi
if is_safe_relpath ''; then fail 'empty path rejected'; fi

mkdir -p "$tmp/work/src/dir"
printf 'alpha\n' > "$tmp/work/src/dir/a.txt"
printf 'beta\n' > "$tmp/work/src/b.txt"
(
  cd "$tmp/work"
  create_archive "$tmp/out.tar.gz" src
)
mkdir -p "$tmp/restore"
extract_archive "$tmp/out.tar.gz" "$tmp/restore"
assert_file "$tmp/restore/src/dir/a.txt"
assert_file "$tmp/restore/src/b.txt"
[[ "$(cat "$tmp/restore/src/dir/a.txt")" == 'alpha' ]] || fail 'file contents differ'

cat > "$tmp/limit.toml" <<'EOF'
[tarx]
max_members = '1'
EOF
load_config "$tmp/limit.toml"
if check_archive_paths "$tmp/out.tar.gz"; then fail 'member limit enforced'; fi

load_config "$tmp/missing.toml"
[[ "$TARX_MAX_MEMBERS" == '10000' ]] || fail 'default member limit'

printf 'ok\n'
