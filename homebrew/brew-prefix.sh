# shellcheck shell=sh
#
# Locate Homebrew on macOS. Sourced by bash scripts and zsh startup files,
# so keep this POSIX sh (no bashisms, no zsh-isms). Not auto-sourced: the
# .sh extension keeps it out of the zshrc *.zsh discovery.
#
#   . "$DOTFILES/homebrew/brew-prefix.sh"
#   dotfiles_find_brew && echo "$BREW_PREFIX"   # sets BREW_PREFIX, 0 if found
#   dotfiles_brew_shellenv                      # brew shellenv + cask appdir
#
# Search order:
#   1. $HOMEBREW_PREFIX (set by an earlier `brew shellenv`, or by hand in
#      ~/.zprofile.local / the environment to force a location)
#   2. /opt/homebrew (Apple Silicon), /usr/local (Intel)
#   3. $DOTFILES_BREW_PREFIX, ~/homebrew (per-user install, no admin needed)
#   4. any real brew on $PATH (skips the ~/bin/brew wrapper)
#
# Linux is intentionally unsupported: the functions return 1 there.

# Default location for a per-user (non-admin) install.
DOTFILES_USER_BREW_PREFIX="${DOTFILES_BREW_PREFIX:-$HOME/homebrew}"

_dotfiles_is_brew_prefix () {
  # A real Homebrew prefix has bin/brew plus the Homebrew library, either
  # in the prefix itself (/opt/homebrew, ~/homebrew) or in a Homebrew/
  # subdirectory (Intel /usr/local). The dotfiles bin/brew wrapper has neither.
  [ -x "$1/bin/brew" ] || return 1
  [ -d "$1/Library/Homebrew" ] || [ -d "$1/Homebrew/Library/Homebrew" ]
}

dotfiles_find_brew () {
  BREW_PREFIX=""
  case "${OSTYPE:-$(uname -s)}" in
    darwin*|Darwin*) ;;
    *) return 1 ;;
  esac

  for _dfb_p in "$HOMEBREW_PREFIX" /opt/homebrew /usr/local "$DOTFILES_USER_BREW_PREFIX"; do
    if [ -n "$_dfb_p" ] && _dotfiles_is_brew_prefix "$_dfb_p"; then
      BREW_PREFIX="$_dfb_p"
      unset _dfb_p
      return 0
    fi
  done

  # Fall back to scanning $PATH for a brew that lives in a real prefix.
  _dfb_rest="$PATH:"
  while [ -n "$_dfb_rest" ]; do
    _dfb_d="${_dfb_rest%%:*}"
    _dfb_rest="${_dfb_rest#*:}"
    _dfb_p="${_dfb_d%/bin}"
    if [ "$_dfb_p" != "$_dfb_d" ] && [ -n "$_dfb_p" ] && _dotfiles_is_brew_prefix "$_dfb_p"; then
      BREW_PREFIX="$_dfb_p"
      unset _dfb_p _dfb_d _dfb_rest
      return 0
    fi
  done
  unset _dfb_p _dfb_d _dfb_rest
  return 1
}

dotfiles_brew_shellenv () {
  # Put Homebrew on PATH (HOMEBREW_PREFIX, MANPATH, ...) for the current shell.
  dotfiles_find_brew || return 1
  eval "$("$BREW_PREFIX/bin/brew" shellenv)"

  # Without admin rights casks can't write to /Applications; send them to
  # ~/Applications instead. Respect an explicit HOMEBREW_CASK_OPTS.
  if [ -z "${HOMEBREW_CASK_OPTS:-}" ] && [ ! -w /Applications ]; then
    export HOMEBREW_CASK_OPTS="--appdir=$HOME/Applications"
  fi

  # Abort stalled downloads instead of hanging (see homebrew/curlrc).
  if [ -z "${HOMEBREW_CURLRC:-}" ] && [ -f "$HOME/.dotfiles/homebrew/curlrc" ]; then
    export HOMEBREW_CURLRC="$HOME/.dotfiles/homebrew/curlrc"
  fi
}
