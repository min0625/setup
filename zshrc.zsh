# Zsh configuration file
# shellcheck disable=SC2148  # This is a zsh config file; shellcheck cannot infer zsh for sourced zshrc files.

# Locale
export LANG="zh_TW.UTF-8"
# export LANG="en_US.UTF-8"
# export LC_ALL="zh_TW.UTF-8"
# export LC_ALL="en_US.UTF-8"

# Environment
# export MIN_ZSHRC_DIR="$(dirname "$(realpath "${0}")")"

# Aliases
alias gls='gls -F --color=auto --group-directories-first'
alias ls='gls' # GNU ls
# alias ls='ls -F --color=auto'
alias ll='ls -l'
alias grep='grep --color'
alias mkdir='mkdir -p'
alias cp='cp -i -r'
alias mv='mv -i'
alias rm='rm -i'
alias k9s='LANG="en_US.UTF-8" k9s' # k9s must be in `en_US.UTF-8` locale.
alias docker-compose='docker compose'
alias shell='command' # bypass aliases/functions to call the real binary directly (e.g. `shell git`)

# Time Format
export TIMEFMT=$'\nCPU\t%P\nuser\t%*U\nsystem\t%*S\ntotal\t%*E'

# User Local Bin
export PATH="${PATH}:${HOME}/.local/bin"

# Homebrew
if [[ -x "/opt/homebrew/bin/brew" ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x "/usr/local/bin/brew" ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
elif [[ -x "/home/linuxbrew/.linuxbrew/bin/brew" ]]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
elif command -v brew >/dev/null 2>&1; then
    eval "$(brew shellenv)"
else
    if [[ -o interactive ]]; then
        print -u2 "warning: Homebrew not found; skipping shellenv initialization."
    fi
fi

# export MIN_BREW_PREFIX="$(brew --prefix)"

# GNU Util
# Install: brew install coreutils
# export PATH="$(brew --prefix coreutils)/libexec/gnubin:${PATH}"
# export PATH="/opt/homebrew/opt/coreutils/libexec/gnubin:${PATH}"

# Prompt
# shellcheck disable=SC2154,SC2016,SC2034  # PROMPT is evaluated by zsh prompt subsystem and not used directly in shell script flow.
PROMPT='%F{green}%n%f %F{blue}%~%f %F{magenta}$(git_prompt_info)%f %# '

autoload -Uz vcs_info

zstyle ':vcs_info:git:*' formats '%F{magenta}(%b)%f'
zstyle ':vcs_info:git:*' actionformats '%F{magenta}(%b|%a)%f'
zstyle ':vcs_info:git:*' enable git

git_prompt_info() {
    [[ -n "${vcs_info_msg_0_}" ]] && print -n "${vcs_info_msg_0_}"
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd vcs_info

# Auto Completion
autoload -Uz compinit && compinit -i
# zstyle ':completion:*' menu select
zstyle ':completion:*:*:*:*:*' menu select
zstyle ':completion:*' list-colors ''

# setopt menu_complete # auto select the first completion entry.
setopt prompt_subst
setopt auto_cd
setopt auto_menu # show completion menu on successive tab press
setopt complete_in_word
setopt always_to_end

# History
export HISTFILE="${HOME}/.zsh_history"
export HISTSIZE=100000
export SAVEHIST=100000
setopt hist_ignore_dups     # do not record duplicated consecutive entries
setopt hist_ignore_all_dups # remove older duplicate entries from history
setopt hist_save_no_dups    # do not save duplicates when writing history file
setopt share_history        # share history across all zsh sessions

# Auto Suggestion via Homebrew
# Install: brew install zsh-autosuggestions
if command -v brew >/dev/null 2>&1; then
    autosuggest_script="$(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
    if [[ -f "${autosuggest_script}" ]]; then
        # shellcheck disable=SC1090  # script is an optional Homebrew-installed plugin file loaded at runtime.
        source "${autosuggest_script}"
    fi
fi

# export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#ff00ff,bg=cyan,bold,underline"
export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='underline'
export ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=100

# Docker
# Fix Docker on Apple silicon.
# export DOCKER_DEFAULT_PLATFORM='linux/amd64'
# export DOCKER_DEFAULT_PLATFORM=''

# Mise
# Prevent mise from overriding GOBIN so the manual GOBIN below takes effect.
export MISE_GO_SET_GOBIN=false
if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate zsh)"
    # eval "$(mise activate zsh --shims)"
fi

# Go
export GOPATH="${HOME}/go"
export GOMODCACHE="${GOPATH}/pkg/mod"
export GOBIN="${GOPATH}/bin"
export PATH="${PATH}:${GOBIN}"
export GOPRIVATE="github.com/min0625,gitlab.com/min0625"

if command -v uv >/dev/null 2>&1; then
    eval "$(uv generate-shell-completion zsh)"
fi

if command -v uvx >/dev/null 2>&1; then
    eval "$(uvx --generate-shell-completion zsh)"
fi

# AWS V2
# Install: brew install awscli
alias -- aws-sso-login='aws sso login'
alias -- aws.my-core-dev='AWS_PROFILE="my-core-dev" aws'
alias -- aws.my-core-prod='AWS_PROFILE="my-core-prod" aws'

# GCP
# Install: brew install --cask gcloud-cli
alias -- gcloud-auth-login='gcloud auth login'
alias -- gcloud-auth-revoke='gcloud auth revoke'
alias -- gcloud-auth-login-default='gcloud auth application-default login'
alias -- gcloud-auth-revoke-default='gcloud auth application-default revoke'

# Azure
# Install: brew install azure-cli
alias -- az-login='az login'
