#!/bin/sh
set -eu
set -o pipefail

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "Warning: dirty git workspace"
fi

mkdir -p /etc/nixos/
rm -rf /etc/nixos/*
cp -r ./nixos/* /etc/nixos/

echo "Success"
