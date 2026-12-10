#!/bin/sh
set -e
git config --global --add safe.directory "$GITHUB_WORKSPACE"
git config --global --add safe.directory "$GITHUB_WORKSPACE/./.git"

# An untracked Makefile was put there by an earlier step (see below).
if [ ! -f Makefile ] || [ -n "$(git ls-files --others -- Makefile)" ]; then
  export PRE_SETUP=true
fi
if [ "$1" = "setup" ]; then
  echo "Running setup"
  exec make -f lib/setup.mk
fi
if [ ! -f Makefile ]; then
  echo "Cloning i-d-template into lib for default configuration."
  echo "Note: Until setup is complete, the editor's copy will not be updated."
  git clone https://github.com/martinthomson/i-d-template lib
  cp lib/template/Makefile Makefile
fi
if [ "$PRE_SETUP" = "true" ]; then
  case "$1" in
    gh-pages|ghpages|gh-archive|gh-issues)
      echo "Setup is not complete: skipping $1."
      exit 0
      ;;
  esac
fi

make .targets.mk
exec make "$@"
