# Vi mode (set before fzf so fzf's keybindings aren't wiped)
bindkey -v
export KEYTIMEOUT=1

# History
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE
alias history='fc -il 1'                          # full list, with timestamps
bindkey -M viins '^P' up-line-or-history
bindkey -M viins '^N' down-line-or-history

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
    # macOS auto-joins known networks on power-up; a manual join racing it
    # fails with -3900, so wait for that first and only join if it doesn't happen
    local i
    for i in {1..10}; do
      ipconfig getifaddr $iface >/dev/null && { echo "Wi-Fi on, connected"; return; }
      sleep 1
    done
    # networksetup exits 0 even on failure, so check its output instead
    local out=$(networksetup -setairportnetwork $iface "$ssid" 2>&1)
    if [[ -n $out ]]; then
      echo "$out" >&2; return 1
    fi
    echo "Connected to $ssid"
  fi
}

# Bluetooth (needs `brew install blueutil`):
#   bt              fzf picker of paired devices (● connected); pick one to toggle it
#   bt earphones    connect/disconnect the OnePlus Buds Pro 3
#   bt headphones   connect/disconnect the Sony WH-CH720N
#   bt on|off       turn Bluetooth on/off
# Connecting turns Bluetooth on first. To add a label, put its address
# (from `blueutil --paired`) in _bt_devices below.
typeset -A _bt_devices=(
  earphones  40-72-18-3e-8e-7a  # OnePlus Buds Pro 3
  headphones a8-e6-e8-0b-78-11  # Sony WH-CH720N
)
bt() {
  local addr
  case $1 in
    on|off) blueutil --power $1 && echo "Bluetooth $1"; return ;;
    "")
      # one "<addr>\t● name" line per paired device, ● marking connected ones
      addr=$(blueutil --paired --format json \
        | jq -r '.[] | "\(.address)\t\(if .connected then "●" else "○" end) \(.name)"' \
        | fzf --delimiter='\t' --with-nth=2 --height=~10 --reverse --prompt='bt> ' \
        | cut -f1)
      [[ -n $addr ]] || return ;;
    *)
      addr=${_bt_devices[$1]}
      [[ -n $addr ]] || { echo "usage: bt [on|off|${(kj:|:)_bt_devices}]" >&2; return 1; } ;;
  esac

  if [[ $(blueutil --is-connected $addr) == 1 ]]; then
    blueutil --disconnect $addr && echo "Disconnected ${1:-$addr}"
  else
    [[ $(blueutil --power) == 1 ]] || { blueutil --power 1; sleep 1; }
    blueutil --connect $addr && echo "Connected ${1:-$addr}"
  fi
}
_bt() { compadd -- on off ${(k)_bt_devices} }
compdef _bt bt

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

export JAVA_HOME=$(/usr/libexec/java_home)
export PATH=$JAVA_HOME/bin:$PATH
