#!/bin/zsh

_cc_source_once "core.zsh"
_cc_source_once "picker.zsh"
_cc_source_once "notes.zsh"
_cc_source_once "projects.zsh"
_cc_source_once "credentials.zsh"
# _cc_source_once "navigation.zsh"

#!/bin/zsh

# zkk() { cd "$ZK_NOTEBOOK_DIR/${1:-}"; }

# zks() {
#   local ref
#   ref=$(zk list --interactive --format '{{path}}' "$ZK_NOTEBOOK_DIR/accounts" "$ZK_NOTEBOOK_DIR/servers" |
#     xargs grep -h '^secret: pass:' | sed 's/^secret: pass://')
#   [[ -n $ref ]] && gopass show -c "$ref"
# }
