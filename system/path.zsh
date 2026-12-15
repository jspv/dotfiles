# Single source of truth for PATH setup.
# Using path.zsh ensures this runs for both login and non-login shells (e.g. VS Code).

# Ensure path arrays do not contain duplicates.
typeset -gU cdpath fpath mailpath path

path=(
  $HOME/.local/bin(N)
  $HOME/bin(N)
  ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/bin}
  ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/sbin}
  /opt/local/{,s}bin(N)
  /usr/local/{,s}bin(N)
  $path
)
# Homebrew's shellenv runs in homebrew/path.zsh (sourced before this file).
