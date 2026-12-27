#!/usr/bin/env bash
set -eu
set -o pipefail

# # Arguments
# `$0` - name of the script
# `$1` , `$2` , ... , `${10}` - the n-th argument passed to the script
# `$#` - number of arguments passed to the script
# `$@` - all arguments passed to the script as separate words, can be safely passed to another command
main() {
    if ! git diff --quiet || ! git diff --cached --quiet; then
        echo "Warning: dirty git workspace"
    fi

    sudo mkdir -p /etc/nixos/
    sudo rm -rf /etc/nixos/*
    sudo cp -r ./nixos/* /etc/nixos/
}

main $@
