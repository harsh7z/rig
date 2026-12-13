# Enable Powerlevel10k instant prompt.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

# Plugins
plugins=(git zsh-autosuggestions zsh-interactive-cd zsh-syntax-highlighting)

source $ZSH/oh-my-zsh.sh

# ───────────────────────────────
#  Aliases
# ───────────────────────────────
alias zshconfig="vim ~/.zshrc"
alias ohmyzsh="vim ~/.oh-my-zsh"

# ───────────────────────────────
#  Local binaries (jobfind, etc.)
# ───────────────────────────────
export PATH="$HOME/bin:$PATH"

# ───────────────────────────────
#  Powerlevel10k
# ───────────────────────────────
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Claude Code native install (auto-updates)
export PATH="$HOME/.local/bin:$PATH"

# Claude Code shortcut
alias cc="claude"
