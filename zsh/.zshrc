# OPENSPEC:START
# OpenSpec shell completions configuration
fpath=("$HOME/.zsh/completions" $fpath)
# OPENSPEC:END

# set PATH so it includes user's private ~/.local/bin if it exists
if [ -d "$HOME/.local/bin" ] ; then
    PATH="$HOME/.local/bin:$PATH"
fi
if [ -d "$HOME/.local/opt/podman/bin" ] ; then
    PATH="$HOME/.local/opt/podman/bin:$PATH"
fi

# ── History ──────────────────────────────────────────────
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt EXTENDED_HISTORY       # timestamps + duration
setopt SHARE_HISTORY          # live share across sessions (implies INC_APPEND)
setopt HIST_IGNORE_DUPS       # skip consecutive duplicates
setopt HIST_IGNORE_ALL_DUPS   # drop older duplicate when new added
setopt HIST_FIND_NO_DUPS      # no dupes when searching
setopt HIST_IGNORE_SPACE      # commands prefixed with space not saved
setopt HIST_REDUCE_BLANKS     # trim whitespace
setopt HIST_VERIFY            # show before exec on !! expansion

# ── Zinit ────────────────────────────────────────────────
ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
source "${ZINIT_HOME}/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

# ── OMZ plugin snippets ──
# gitfast: source git's native prompt script first
source /Library/Developer/CommandLineTools/usr/share/git-core/git-prompt.sh
zinit snippet OMZP::gitfast
zinit snippet OMZP::aws
zinit snippet OMZP::brew
zinit snippet OMZP::docker
zinit snippet OMZP::encode64
zinit snippet OMZL::directories.zsh
zinit snippet OMZL::git.zsh
zinit snippet OMZP::git
zinit snippet OMZP::git-extras
zinit snippet OMZP::jsontools
zinit snippet OMZP::mvn
zinit snippet OMZP::node
zinit snippet OMZP::npm
zinit snippet OMZP::sudo
zinit snippet OMZP::urltools
zinit snippet OMZP::yarn

# ── Community plugins (turbo/async) ──
zinit ice wait lucid atload"_zsh_autosuggest_start"
zinit light zsh-users/zsh-autosuggestions

# extra completions (blockf lets zinit manage fpath)
zinit ice wait lucid blockf atpull"zinit creinstall -q ."
zinit light zsh-users/zsh-completions

# fzf-tab: replaces default completion menu with fzf
# must load after compinit (zicompinit) and before syntax-highlighting
zinit ice wait"1" lucid
zinit light Aloxaf/fzf-tab

# must be last
zinit ice wait lucid atinit"ZINIT[COMPINIT_OPTS]=-C; zicompinit; zicdreplay"
zinit light zsh-users/zsh-syntax-highlighting

# ── Vim mode (sync — must load after turbo plugins) ──────
function zvm_after_init() {
  source <(fzf --zsh)
  bindkey -s ^w "csw\n"
  # atuin: rebind Ctrl+R + Up arrow to SQLite-backed history search
  eval "$(atuin init zsh)"
}
zinit ice depth=1
zinit light jeffreytse/zsh-vi-mode

# ── Completions ───────────────────────────────────────────
autoload -Uz compinit
compinit
source <(jj util completion zsh)


# ── Aliases & Functions ───────────────────────────────────
gcbj() {
    read "ticket?JIRA ticket: "
    read "desc?Description: "
    desc=$(echo "$desc" | tr " " "-")
    git checkout -b "$(git config user.github)/$ticket/$desc"
}

alias nx="yarn nx"
alias v="nvim"
alias c="claude agents"
alias cu="cursor"
alias ca="cursor-agent"
alias co="code"
alias oc="opencode"
cw() {
  local default_branch
  default_branch=$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's@^refs/remotes/origin/@@')
  default_branch=${default_branch:-main}
  git fetch origin "$default_branch" && claude --worktree "$@"
}
alias lg="lazygit"
lgw() { cmux new-workspace && sleep 0.2 && cmux send "lazygit\n" }
btopw() { cmux new-workspace && sleep 0.2 && cmux send "btop\n" }
csw() {
  local selection
  selection=$(cmux list-workspaces 2>/dev/null \
    | sed 's/^\* /  /' \
    | sed 's/  \[selected\]//' \
    | fzf --prompt="workspace> " --ansi)
  [[ -z $selection ]] && return
  local ref
  ref=$(echo "$selection" | grep -o 'workspace:[0-9]*')
  [[ -n $ref ]] && cmux select-workspace --workspace "$ref"
}
# ── Zellij tab title: show running command ────────────────
if [[ -n $ZELLIJ ]]; then
  _zellij_tab_rename() {
    zellij action rename-tab "${1%% *}" 2>/dev/null
  }
  _zellij_tab_reset() {
    zellij action rename-tab "$(basename $PWD)" 2>/dev/null
  }
  add-zsh-hook preexec _zellij_tab_rename
  add-zsh-hook precmd _zellij_tab_reset
fi

alias ta="tmux attach"
alias za="zellij attach"
alias zs="zellij-sessionizer"
alias nxr='cd $(git rev-parse --show-toplevel) && yarn nx'

# ── Environment ───────────────────────────────────────────
# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# NX
NX_TUI_AUTO_EXIT=true
NX_TUI=false

#compdef gt
###-begin-gt-completions-###
#
# yargs command completion script
#
# Installation: gt completion >> ~/.zshrc
#    or gt completion >> ~/.zprofile on OSX.
#
_gt_yargs_completions()
{
  local reply
  local si=$IFS
  IFS=$'
' reply=($(COMP_CWORD="$((CURRENT-1))" COMP_LINE="$BUFFER" COMP_POINT="$CURSOR" gt --get-yargs-completions "${words[@]}"))
  IFS=$si
  _describe 'values' reply
}
compdef _gt_yargs_completions gt
###-end-gt-completions-###

# Private and work-only settings. Not committed: create this file locally.
[ -s "$HOME/.config/.faire" ] && source "$HOME/.config/.faire"

export JAVA_HOME="$(/usr/libexec/java_home -v 21 2>/dev/null)"
export PATH="/opt/homebrew/opt/mysql-client/bin:$PATH"


# for remote desktop - cursor mode
export VSCODE_BIN=/Applications/Cursor.app/Contents/Resources/app/bin/cursor
export EDITOR="nvim"

export PYENV_ROOT="$HOME/.pyenv"
command -v pyenv >/dev/null || export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"
eval "$(pyenv virtualenv-init -)"
alias docker='podman'

if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init zsh)"; fi

export PATH="/opt/homebrew/bin:$HOME/.cargo/bin:$PATH"

eval "$(fnm env --use-on-cd --shell zsh)"
# ── Starship (always last) ────────────────────────────────
eval "$(starship init zsh)"

# Mole shell completion
if output="$(mole completion zsh 2>/dev/null)"; then eval "$output"; fi

# qmd: force node runtime (bun's SQLite lacks sqlite-vec extension support)
alias qmd='env -u BUN_INSTALL qmd'

# Comma-separated hook IDs to disable
export ECC_DISABLED_HOOKS="stop:desktop-notify"


export CAVEMAN_DEFAULT_MODE=ultra

# Ponytail default mode
export PONYTAIL_DEFAULT_MODE=ultra

# opencode
export PATH=$HOME/.opencode/bin:$PATH


# Added by LM Studio CLI (lms)
export PATH="$PATH:$HOME/.lmstudio/bin"
# End of LM Studio CLI section

# Added by FDT installer
export PATH="$HOME/.local/bin:$PATH"

# Slack MCP (pre-registered OAuth client) requires the registered redirect port
export MCP_OAUTH_CALLBACK_PORT=3118
export AGENT_CLI_CREDENTIAL_STORE=file

# Herdr started with an old token that blocks claude.ai connectors; drop it in every new shell
unset CLAUDE_CODE_OAUTH_TOKEN
