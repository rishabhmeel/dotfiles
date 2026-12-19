#!/bin/bash
read -r -d '' pin
stored=$(cat /home/rishabhmeel/.config/hypr/.pin_hash)
hash=$(printf 'mysalt:%s' "$pin" | sha256sum | cut -d' ' -f1)
[ "$hash" = "$stored" ]
