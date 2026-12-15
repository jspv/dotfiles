# Add npm global bin to PATH
if [[ -n "$HOMEBREW_PREFIX" ]]; then
  path=("$HOMEBREW_PREFIX/share/npm/bin" $path)
fi
