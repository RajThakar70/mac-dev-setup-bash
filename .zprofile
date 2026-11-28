# ~/.zprofile: zsh login shells (the zsh counterpart of ~/.bash_profile's
# environment part). Interactive settings live in ~/.zshrc.

# Homebrew: /opt/homebrew on Apple Silicon, /usr/local on Intel. Sets PATH,
# MANPATH, FPATH and HOMEBREW_PREFIX.
if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

# Add `~/bin` to the `$PATH`
export PATH="$HOME/bin:$PATH"
