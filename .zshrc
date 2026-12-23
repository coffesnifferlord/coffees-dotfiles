# History
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS

# Completion
autoload -Uz compinit
compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# Key bindings (history substring search)
# Up/Down arrows
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey "$terminfo[kcuu1]" history-substring-search-up 2>/dev/null
bindkey "$terminfo[kcud1]" history-substring-search-down 2>/dev/null

# Prompt: arrow
PROMPT='→ '


# Plugins (syntax-highlighting must be sourced last)
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

export PATH="$HOME/.cargo/bin:$PATH"


# >>> grok installer >>>
export PATH="$HOME/.grok/bin:$PATH"
fpath=(~/.grok/completions/zsh $fpath)
autoload -Uz compinit && compinit -C
# <<< grok installer <<<



# >>> lyrics launcher >>>
# (removed stale lyrics() wrapper that pointed at a deleted install.sh checkout and shadowed ~/.local/bin/lyrics)
# <<< lyrics launcher <<<
export PATH="$HOME/.local/bin:$PATH"

alias kk="/home/water/.local/bin/kk"
alias kkk="/home/water/.local/bin/kkk"
alias ff="fastfetch"
alias help="/home/water/.local/bin/tui-help"
alias ot="obsidian-tui /home/water/Documents/LifeOS"

# Cloudflare WARP
alias warp='warp-cli'
