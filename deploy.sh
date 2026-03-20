#!/bin/sh
set -eu
set -o pipefail

mkdir -p /etc/nixos/
cp ./nixos/* /etc/nixos/
nixos-rebuild switch
