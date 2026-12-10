#!/usr/bin/env bash
# Writes app/google-services.json from $GOOGLE_SERVICES_JSON (raw JSON or base64)
# and fails with a clear message if it isn't valid JSON.
set -euo pipefail
out=app/google-services.json
value="$GOOGLE_SERVICES_JSON"
trimmed="$(printf '%s' "$value" | sed -e 's/^[[:space:]]*//')"
if [ "${trimmed:0:1}" != "{" ] && decoded="$(printf '%s' "$value" | base64 --decode 2>/dev/null)"; then
  value="$decoded"
fi
printf '%s' "$value" > "$out"
if ! count="$(jq -s 'length' "$out" 2>&1)"; then
  echo "::error::GOOGLE_SERVICES_JSON is not valid JSON ($count). Paste the file's contents exactly once, with nothing before or after it."
  exit 1
fi
if [ "$count" != "1" ]; then
  echo "::error::GOOGLE_SERVICES_JSON holds $count JSON objects instead of 1 (was the file pasted more than once?). Paste its contents exactly once."
  exit 1
fi
for pkg in com.ilieinc.dontsleep com.ilieinc.dontsleep.test; do
  if ! jq -e --arg p "$pkg" '.client[].client_info.android_client_info.package_name | select(. == $p)' "$out" >/dev/null; then
    echo "::warning::google-services.json has no client for $pkg."
  fi
done
