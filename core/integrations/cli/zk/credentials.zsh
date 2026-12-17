#!/bin/zsh

# --------------------------------------------------
# Credential helper
# --------------------------------------------------

_zk_credential() {
  local category="$1"
  local svc="$2"
  local label="$3"
  local login="${4:-}"
  local note_path
  local note
  local secret_ref

  # Validate arguments
  if [[ -z "$svc" || -z "$label" ]]; then
    echo "Usage: ${category} <service> <label> [login]"
    return 1
  fi

  if [[ -z "$ZK_NOTEBOOK_DIR" ]]; then
    echo "Error: ZK_NOTEBOOK_DIR is not set"
    return 1
  fi

  # Validate category
  if [[ "$category" != "accounts" && "$category" != "servers" ]]; then
    echo "Error: Invalid category: $category"
    return 1
  fi

  # Prevent invalid directory names
  if [[ "$svc" == "." || "$svc" == ".." ||
    "$label" == "." || "$label" == ".." ||
    "$svc" == */* || "$label" == */* ]]; then
    echo "Error: Service and label must be simple names"
    return 1
  fi

  # Check dependencies
  if ! command -v python3 >/dev/null 2>&1; then
    echo "Error: python3 is not installed"
    return 1
  fi

  if ! command -v zk >/dev/null 2>&1; then
    echo "Error: zk command not found"
    return 1
  fi

  # Create service directory
  mkdir -p "$ZK_NOTEBOOK_DIR/$category/$svc" || {
    echo "Error: Could not create service directory"
    return 1
  }

  # Create note
  note_path=$(
    zk new "$category/$svc" \
      --title "$svc $label" \
      --template account.md \
      --no-input \
      --print-path
  ) || {
    echo "Error: Could not create zk note"
    return 1
  }

  # Resolve note path
  if [[ "$note_path" = /* ]]; then
    note="$note_path"
  else
    note="$ZK_NOTEBOOK_DIR/$note_path"
  fi

  if [[ ! -f "$note" ]]; then
    echo "Error: Note not found: $note"
    return 1
  fi

  # Build gopass reference
  secret_ref="pass:$category/$svc/$label"

  # Update YAML frontmatter
  if ! python3 - "$note" "$svc" "$login" "$secret_ref" <<'PY'
import json
import re
import sys
from pathlib import Path

note = Path(sys.argv[1])
service = sys.argv[2]
login = sys.argv[3]
secret = sys.argv[4]

content = note.read_text()

# Update these YAML fields
updates = {
    "service": service,
    "login": login,
    "secret": secret,
}

for key, value in updates.items():
    replacement = f"{key}: {json.dumps(value)}"
    pattern = rf"(?m)^{re.escape(key)}\s*:.*$"

    if re.search(pattern, content):
        content = re.sub(
            pattern,
            lambda _: replacement,
            content,
            count=1,
        )
    else:
        content = content.rstrip("\n") + "\n" + replacement + "\n"

note.write_text(content)
PY
  then
    echo "Error: Could not update note"
    return 1
  fi

  # Open note in editor
  (
    cd "$ZK_NOTEBOOK_DIR" || exit 1
    "${EDITOR:-nvim}" "$note"
  )
}

# --------------------------------------------------
# Public commands
# --------------------------------------------------

zkacc() {
  _zk_credential accounts "$@"
}

zkserver() {
  _zk_credential servers "$@"
}
