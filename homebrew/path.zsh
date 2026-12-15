# Put Homebrew on PATH for every interactive shell (login or not).
# Locates /opt/homebrew, /usr/local or a per-user ~/homebrew; see brew-prefix.sh.
# Loaded before the other topics' path.zsh (alphabetical), so they can use
# $HOMEBREW_PREFIX without calling brew.
source "$DOTFILES/homebrew/brew-prefix.sh"
dotfiles_brew_shellenv
