#!/bin/sh
set -eu
set -o pipefail

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "warning: unclean git workspace"
  exit 1
fi

mkdir -p /etc/nixos/
cp ./nixos/* /etc/nixos/
nixos-rebuild switch
