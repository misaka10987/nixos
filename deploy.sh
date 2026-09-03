#!/bin/sh
set -eu
set -o pipefail

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "warning: unclean git workspace"
fi

mkdir -p /etc/nixos/
rm -rf /etc/nixos/*
cp ./nixos/* /etc/nixos/
