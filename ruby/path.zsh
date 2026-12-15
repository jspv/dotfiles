# Add Homebrew Ruby to PATH (prefer over system Ruby)
if [[ -n "$HOMEBREW_PREFIX" ]]; then
  path=("$HOMEBREW_PREFIX/opt/ruby/bin" $path)
fi
