#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
pid=
cleanup() {
  if [[ -n $pid ]]; then kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; fi
  rm -rf "$tmp"
}
trap cleanup EXIT
mkfifo "$tmp/output"
bin/browser-check > "$tmp/output" &
pid=$!
exec 3< "$tmp/output"
read -r -t 10 _ url _ <&3
read -r -t 10 _ _ code <&3
[[ $url == http://127.0.0.1:*/check && $code =~ ^[0-9A-Fa-f]{8}$ ]]
curl --noproxy '*' -fsS --max-time 10 "$url" | grep -q "<h1>$code</h1>"
read -r -t 10 result <&3
[[ $result == *"path=check client="* ]]
if [[ ${CHECK_OWNER:-0} == 1 ]]; then [[ $result == *"client=current account, other" ]]; fi
[[ $(curl --noproxy '*' -sS -o /dev/null -w '%{http_code}' --max-time 10 "${url%check}other") == 404 ]]
echo 'Loopback check passed.'
