#!/bin/sh
# Operate on each enumerated NVIDIA GPU after the driver is ready.
set -u
smi=$1
if [ ! -x "$smi" ] || ! command -v timeout >/dev/null 2>&1; then
  echo 'persistence: nvidia-smi or timeout unavailable; skipped'
  exit 1
fi
attempt=0
while [ "$attempt" -lt 6 ]; do
  list=$(timeout 10 "$smi" --query-gpu=uuid,name --format=csv,noheader,nounits 2>&1) && break
  attempt=$((attempt + 1))
  echo "persistence: GPU query failed (attempt $attempt): $list"
  [ "$attempt" -ge 6 ] || sleep 5
done
if [ "$attempt" -ge 6 ]; then exit 1; fi
printf '%s\n' "$list" | (
errors=0
found=0
while IFS=, read -r uuid name; do
  uuid=$(printf '%s' "$uuid" | tr -d '[:space:]')
  name=$(printf '%s' "$name" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
  case "$uuid" in GPU-*) id=${uuid#GPU-} ;; *) echo "persistence: invalid GPU UUID: $uuid"; errors=1; continue ;; esac
  case "$id" in ''|*[!a-fA-F0-9-]*) echo "persistence: invalid GPU UUID: $uuid"; errors=1; continue ;; esac
  found=$((found + 1))
  if timeout 10 "$smi" -i "$uuid" -pm 1; then
    state=$(timeout 10 "$smi" -i "$uuid" --query-gpu=persistence_mode --format=csv,noheader,nounits 2>&1) || state='query failed'
    echo "persistence: $uuid ($name) persistence=$state (P8 not guaranteed)"
    case "$state" in Enabled|enabled) ;; *) errors=1 ;; esac
  else
    echo "persistence: $uuid ($name) enable failed; driver start continues"
    errors=1
  fi
done
[ "$found" -gt 0 ] || { echo 'persistence: no GPUs detected'; exit 1; }
[ "$errors" -eq 0 ]
)
