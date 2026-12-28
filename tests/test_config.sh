#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/tarx_common.sh
source "$ROOT_DIR/lib/tarx_common.sh"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

cat > "$tmp/tarx.toml" <<'EOF'
[tarx]
create_flags = '-czf'
extract_flags = '-xzf'
max_members = '7'
EOF

load_config "$tmp/tarx.toml"
[[ "$TARX_CREATE_FLAGS" == '-czf' ]] || { echo 'create flags mismatch' >&2; exit 1; }
[[ "$TARX_EXTRACT_FLAGS" == '-xzf' ]] || { echo 'extract flags mismatch' >&2; exit 1; }
[[ "$TARX_MAX_MEMBERS" == '7' ]] || { echo 'member limit mismatch' >&2; exit 1; }
printf 'ok\n'
