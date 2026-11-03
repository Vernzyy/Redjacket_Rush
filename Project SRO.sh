#!/bin/sh
printf '\033c\033]0;%s\a' Project SRO
base_path="$(dirname "$(realpath "$0")")"
"$base_path/Project SRO.x86_64" "$@"
