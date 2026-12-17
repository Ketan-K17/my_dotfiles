# Vi mode (set before fzf so fzf's keybindings aren't wiped)
bindkey -v
export KEYTIMEOUT=1

# History
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE

# Completion
autoload -Uz compinit && compinit

# Personal scripts (save_session, load_session, ...)
export PATH="$HOME/dotfiles/bin:$PATH"
_load_session() { compadd -- ${SESSIONS_DIR:-$HOME/Desktop/sessions}/*.txt(N:t:r) }
compdef _load_session load_session

# Editor
export EDITOR=nvim
export VISUAL=nvim

# Aliases
alias ls='eza --icons'
alias ll='eza -l --icons --git'
alias la='eza -la --icons --git'
alias cat='bat --paging=never'
alias v='nvim'
alias lg='lazygit'

# Wi-Fi: `wifi` turns it off if on, else turns it on and joins Sandhya
wifi() {
  local iface=en0 ssid="Sandhya"
  if networksetup -getairportpower $iface | grep -q "On"; then
    networksetup -setairportpower $iface off && echo "Wi-Fi off"
  else
    networksetup -setairportpower $iface on
    sleep 2   # give the radio a moment to come up
    networksetup -setairportnetwork $iface "$ssid" && echo "Connected to $ssid"
  fi
}

# fzf: Ctrl-R history, Ctrl-T files, Alt-C directories
source <(fzf --zsh)
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND='fd --type f --hidden --exclude .git . ~/Desktop ~/Downloads ~/Developer'
export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'

# zoxide: `z proj` jumps to a frequent directory
eval "$(zoxide init zsh)"

# Prompt
eval "$(starship init zsh)"

# Machine-specific settings and secrets (not tracked)
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# Plugins (syntax-highlighting must stay last)
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

eval "$(clii shell-init)"

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/ketankunkalikar/.lmstudio/bin"
# End of LM Studio CLI section

alias python=python3
