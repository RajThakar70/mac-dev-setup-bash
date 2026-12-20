# ~/.zshrc: interactive zsh. Mirrors ~/.bash_profile and shares
# ~/.exports, ~/.aliases and ~/.functions with Bash.

# Homebrew env, in case this shell wasn't started as a login shell.
if [[ -z "${HOMEBREW_PREFIX:-}" ]]; then
    if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
fi
path=(~/bin $path)  # same as Bash: scripts from this repo's bin/, e.g. `toolbox`

###############################################################################
# Oh My Zsh                                                                   #
###############################################################################

export ZSH="$HOME/.oh-my-zsh"

# Empty theme = use the Dracula prompt from ~/.zsh_prompt (same look as the
# Bash prompt). Set a theme name here to use an Oh My Zsh theme instead.
# Themes: https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME=""

# Case-insensitive, hyphen-insensitive completion (like .inputrc's
# completion-ignore-case).
CASE_SENSITIVE="false"
HYPHEN_INSENSITIVE="true"

# Update Oh My Zsh automatically every 14 days.
zstyle ':omz:update' mode auto
zstyle ':omz:update' frequency 14

# Plugins: https://github.com/ohmyzsh/ohmyzsh/wiki/Plugins
plugins=(git gh brew macos docker python)

# Completions from Homebrew formulae and zsh-completions. Must be on FPATH
# before Oh My Zsh runs compinit.
if [[ -n "${HOMEBREW_PREFIX:-}" ]]; then
    FPATH="${HOMEBREW_PREFIX}/share/zsh-completions:${HOMEBREW_PREFIX}/share/zsh/site-functions:${FPATH}"
fi

if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
    source "$ZSH/oh-my-zsh.sh"
else
    print -P "%F{yellow}Oh My Zsh not found at $ZSH; run ./.dots zsh from the setup repo.%f"
    autoload -Uz compinit && compinit
fi

###############################################################################
# Shared dotfiles (same as Bash)                                              #
###############################################################################

# * ~/.path can be used to extend `$PATH`.
# * ~/.extra can be used for other settings you don't want to commit.
# Loaded after Oh My Zsh so these aliases win over plugin aliases.
for file in ~/.{path,exports,aliases,functions,extra}; do
    [[ -r "$file" && -f "$file" ]] && source "$file"
done
unset file

if [[ -z "${ZSH_THEME}" && -r ~/.zsh_prompt ]]; then
    source ~/.zsh_prompt
fi

###############################################################################
# Options (zsh equivalents of the shopt settings in .bash_profile)            #
###############################################################################

setopt NO_CASE_GLOB        # nocaseglob: case-insensitive globbing
setopt APPEND_HISTORY      # histappend: append to the history file
setopt HIST_IGNORE_SPACE   # HISTCONTROL=ignoreboth (part 1)
setopt HIST_IGNORE_DUPS    # HISTCONTROL=ignoreboth (part 2)
setopt AUTO_CD             # autocd: type a folder name to cd into it
# globstar: `**/*.txt` works in zsh out of the box.
# cdspell: zsh has no cd-only version; `setopt CORRECT` corrects all commands.

###############################################################################
# Key bindings (zsh equivalents of .inputrc)                                  #
###############################################################################

# Up/Down search history for what's already typed (Oh My Zsh binds the
# arrow keys this way too; this makes it explicit).
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search

# Alt/Meta + Delete deletes the next word
bindkey '^[[3;3~' kill-word

###############################################################################
# Completion tweaks                                                           #
###############################################################################

# Show all matches at once and mark file types, like `visible-stats`.
zstyle ':completion:*' list-prompt ''
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
setopt LIST_TYPES
# Don't complete hidden files unless the pattern starts with a dot
# (zsh's default; `setopt GLOB_DOTS` would change that).

# `g` is an alias for git, so it completes like git automatically.
# SSH/scp/sftp hostnames from ~/.ssh/config, `defaults` domains and `killall`
# app names are completed by zsh's built-in completion functions.

# fzf key bindings (Ctrl-R history, Ctrl-T files), zoxide (`z`) and mise (per-project
# tool versions), when installed
(( $+commands[fzf] )) && source <(fzf --zsh)
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
(( $+commands[mise] )) && eval "$(mise activate zsh)"

###############################################################################
# Plugins from Homebrew (installed by scripts/shell.sh)                      #
###############################################################################

if [[ -n "${HOMEBREW_PREFIX:-}" ]]; then
    [[ -r "${HOMEBREW_PREFIX}/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] &&
        source "${HOMEBREW_PREFIX}/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
    # Must be sourced last.
    [[ -r "${HOMEBREW_PREFIX}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] &&
        source "${HOMEBREW_PREFIX}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# Machine-specific zsh settings you don't want to commit.
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
true
