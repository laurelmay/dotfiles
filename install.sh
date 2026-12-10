#!/bin/sh
#
# Installs the named packages into $HOME. Each package is a directory in this repository that
# contains a `links` file, a `setup` script or both.
#
# `links` lists one symlink per line as `<path in package> <destination>`. A leading `~/` in the
# destination expands to $HOME, and blank lines and lines starting with `#` are ignored. An
# existing symlink at the destination is replaced, but an existing file or directory is left in
# place and reported.
#
# `setup` is an executable script that runs from the package directory after its links are
# created, with DOTFILES set to the repository root.

set -u

DOTFILES=$(cd "$(dirname "$0")" && pwd)
export DOTFILES

usage() {
  echo "usage: $0 <package>..."
  echo
  echo "packages:"
  for dir in "$DOTFILES"/*/; do
    pkg=$(basename "$dir")
    if [ -f "$dir/links" ] || [ -x "$dir/setup" ]; then
      echo "  $pkg"
    fi
  done
}

link() {
  src=$1
  dest=$2
  if [ ! -e "$src" ]; then
    echo "error: $src does not exist" >&2
    return 1
  fi
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    echo "skipped: $dest already exists and is not a symlink" >&2
    return 1
  fi
  mkdir -p "$(dirname "$dest")" && ln -sfn "$src" "$dest" && echo "linked: $dest"
}

install_package() {
  dir=$DOTFILES/$1
  if [ ! -f "$dir/links" ] && [ ! -x "$dir/setup" ]; then
    echo "error: unknown package '$1'" >&2
    return 1
  fi

  ok=0
  if [ -f "$dir/links" ]; then
    while read -r src dest; do
      case $src in '' | '#'*) continue ;; esac
      case $dest in '~/'*) dest=$HOME/${dest#\~/} ;; esac
      link "$dir/$src" "$dest" || ok=1
    done < "$dir/links"
  fi

  if [ -x "$dir/setup" ]; then
    (cd "$dir" && ./setup) || ok=1
  fi
  return $ok
}

if [ $# -eq 0 ]; then
  usage
  exit 1
fi

status=0
for pkg in "$@"; do
  echo "==> $pkg"
  install_package "$pkg" || status=1
done
exit $status
