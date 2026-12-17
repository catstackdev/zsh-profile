#!/bin/zsh
# ── Lifecycle ────────────────────────────────
alias zreload='source ~/.zshrc'
alias zreset='exec zsh'
alias zlogin='exec zsh -l'
alias zclean='exec zsh -f'

# ── Diagnostics ──────────────────────────────
alias ztest='zsh -n ~/.zshrc'
alias zbench='time zsh -i -c exit'
alias ztrace='zsh -xlic exit'

# ── Inspection ───────────────────────────────
alias zversion='print -r -- $ZSH_VERSION'
alias zpath='print -l $path'
alias zenv='env | sort'
alias zbind='bindkey'
alias zstyles='zstyle -L'
