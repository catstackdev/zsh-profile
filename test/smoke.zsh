#!/bin/zsh

# Run with zsh .config/zsh/test/smoke.zsh from the checkout.
if [[ "${1-}" != --check ]]; then
  exec zsh -ic 'source "$1" --check' zsh "${0:A}"
fi

_cc_smoke_fail() {
  print -ru2 -- "FAIL $*"
  exit 1
}

[[ "${ZSH_CONFIG_DIR-}" == "${${(%):-%x}:A:h:h}" ]] ||
  _cc_smoke_fail "The active Zsh profile must point to this checkout."

if (($+commands[atuin])); then
  # This command-mode shell does not display a first prompt.
  if (($+functions[_cc_atuin_rebind_ctrl_r])); then
    _cc_atuin_rebind_ctrl_r
  fi
  [[ "$(bindkey '^r')" == *' atuin-search' ]] ||
    _cc_smoke_fail "Ctrl-R should invoke Atuin."
  print -r -- "PASS Ctrl-R invokes Atuin"
else
  print -r -- "SKIP Ctrl-R (Atuin unavailable)"
fi

if [[ -n "${FZF_TAB_HOME-}" ]]; then
  [[ "$(bindkey '^i')" == *' fzf-tab-complete' ]] ||
    _cc_smoke_fail "Tab should invoke fzf-tab."
  print -r -- "PASS Tab invokes fzf-tab"
else
  print -r -- "SKIP Tab (fzf-tab unavailable)"
fi

local preview preview_output
zstyle -s ':fzf-tab:complete:ps:options' fzf-preview preview ||
  _cc_smoke_fail "The ps preview style is missing."
preview_output=$(
  builtin cd -q /tmp || exit 1
  local word=-A
  eval "$preview"
) || _cc_smoke_fail "The ps preview failed outside the checkout."
[[ "$preview_output" == *'Display all processes'* ]] ||
  _cc_smoke_fail "The ps preview returned unexpected output."
print -r -- "PASS ps preview works outside the checkout"

[[ "${functions[update]-}" == *'_cc_lazy::invoke'* ]] ||
  _cc_smoke_fail "The update module should load on first use."
update --help >/dev/null || _cc_smoke_fail "The lazy update command failed."
[[ "${functions[update]-}" != *'_cc_lazy::invoke'* ]] ||
  _cc_smoke_fail "The update wrapper was not replaced."
print -r -- "PASS update loads on first use"

# Replace the updater operations so dispatch checks never upgrade packages.
local -a calls
local component plan
for component in macos brew omz npm gems rust cargo go; do
  functions[_update::$component]='calls+=("${0#_update::}")'
done

plan=$(update) || _cc_smoke_fail "The update plan failed."
[[ "$plan" == *'Update plan (in order)'* && "$plan" == *'update --all'* ]] ||
  _cc_smoke_fail "A bare update should show the plan."
update >/dev/null || _cc_smoke_fail "The update plan failed."
((${#calls} == 0)) || _cc_smoke_fail "A bare update ran an updater."
update brew >/dev/null || _cc_smoke_fail "The update brew dispatch failed."
[[ "${(j: :)calls}" == brew ]] || _cc_smoke_fail "update brew ran other updaters."
calls=()
if update --all brew >/dev/null 2>&1; then
  _cc_smoke_fail "update accepted --all with a component."
fi
((${#calls} == 0)) || _cc_smoke_fail "Invalid arguments ran an updater."
update --all >/dev/null || _cc_smoke_fail "The update --all dispatch failed."
[[ "${(j: :)calls}" == 'macos brew omz npm gems rust cargo go' ]] ||
  _cc_smoke_fail "update --all ran an unexpected plan."
print -r -- "PASS update previews by default and dispatches explicit requests"
