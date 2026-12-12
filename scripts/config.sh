#!/usr/bin/env bash
set -euo pipefail

CONFIG="../scripts/app_config.sh"

JUMP_HOST_IP=$(terraform output -raw jump_host_ip_address)

if [[ -z "$JUMP_HOST_IP" ]]; then
  echo "jump_host_ip_address is empty, aborting" >&2
  exit 1
fi

OLD_IP=$(awk '/HostName/ {print $2; exit}' "$CONFIG")
echo "old: $OLD_IP"
echo "new: $JUMP_HOST_IP"

# Replace the value on the first HostName line, keeping its indentation
sed -i -E "0,/^([[:space:]]*HostName[[:space:]]+).*/s//\1${JUMP_HOST_IP}/" "$CONFIG"

grep HostName "$CONFIG"