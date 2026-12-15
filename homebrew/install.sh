#!/usr/bin/env bash
#
# Homebrew
#
# Installs Homebrew on macOS if it isn't already present.
#   - Admin users: the official installer (/opt/homebrew or /usr/local).
#   - Non-admin users, or when DOTFILES_BREW_PREFIX is set: an "untar
#     anywhere" install into ${DOTFILES_BREW_PREFIX:-~/homebrew}, no sudo.
#     Bottles are built for /opt/homebrew (13 chars) and can only be
#     relocated to a prefix no longer than that, so almost every formula
#     compiles from source in ~/homebrew. bin/dot therefore installs the
#     small homebrew/Brewfile.per-user there instead of the full Brewfile.

# Only run on macOS
if [[ "$(uname -s)" != "Darwin" ]]; then
  exit 0
fi

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
. "$DOTFILES_DIR/homebrew/brew-prefix.sh"

if dotfiles_find_brew; then
  exit 0
fi

if [[ "${DOTFILES_NO_NET:-0}" == "1" ]]; then
  echo "  Homebrew not found; skipping install (--no-net)."
  exit 0
fi

is_admin () {
  id -Gn | tr ' ' '\n' | grep -qx admin
}

if [[ -z "${DOTFILES_BREW_PREFIX:-}" ]] && is_admin; then
  echo "  Installing Homebrew (official installer)."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  exit 0
fi

prefix="$DOTFILES_USER_BREW_PREFIX"
echo "  Installing Homebrew for this user only, into $prefix."

if ! xcode-select -p &>/dev/null; then
  echo "  Xcode Command Line Tools are missing (needed for git and builds)."
  echo "  Run: xcode-select --install   — then re-run dot."
  exit 1
fi

if [[ -e "$prefix" && -n "$(ls -A "$prefix" 2>/dev/null)" ]]; then
  echo "  $prefix exists and is not empty, but has no Homebrew in it. Leaving it alone."
  exit 1
fi

mkdir -p "$prefix" || exit 1
if ! curl -fsSL https://github.com/Homebrew/brew/tarball/HEAD | tar xz --strip-components 1 -C "$prefix"; then
  echo "  Download failed; removing partial install at $prefix."
  rm -rf "$prefix"
  exit 1
fi

eval "$("$prefix/bin/brew" shellenv)"
brew update --force --quiet
chmod -R go-w "$prefix/share/zsh" 2>/dev/null

echo "  Homebrew installed at $prefix."
echo "  Note: prebuilt bottles only relocate to prefixes of <= 13 characters"
echo "  (like /opt/homebrew), so most formulae will compile from source here."
echo "  dot will install the small homebrew/Brewfile.per-user set here (override: ~/.Brewfile.local)."
exit 0
