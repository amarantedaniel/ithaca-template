#!/bin/bash
# A live macOS integration check. Run from a logged-in account.
set -euo pipefail
export LC_ALL=C
umask 077
case ${1:-fixture} in
  fixture) live=no ;;
  --claude) live=yes ;;
  *) exit 2 ;;
esac
cd "$(dirname "$0")"
domain=gui/$(id -u)
/bin/launchctl print "$domain" >/dev/null
temp=$(mktemp -d "$HOME/.ithaca-test.XXXXXXXX")
name=probe-$$
label=local.ithaca.job.$name
loaded=no
cleanup() {
  if [[ $loaded == yes ]]; then /bin/launchctl bootout "$domain/$label" || return 1; fi
  rm -rf "$temp"
}
trap cleanup EXIT
mkdir -p "$temp/Assistant/automations" "$temp/.local/bin" "$temp/Library/LaunchAgents"
cat > "$temp/.local/bin/claude" <<'STUB'
#!/bin/bash
set -eu
[[ $1 != auth ]] || exit 0
[[ $1 == --print && $(cat) == "local test" ]]
echo '{"result":"local fixture passed","is_error":false}'
STUB
cat > "$temp/.local/bin/launchctl" <<'STUB'
#!/bin/bash
case $1 in
  print) [[ $2 != gui/*/* ]] ;;
  bootstrap) exit 0 ;;
  *) exit 1 ;;
esac
STUB
chmod 700 "$temp"/.local/bin/*
fixture() { HOME="$temp" PATH="$temp/.local/bin:/usr/bin:/bin:/usr/sbin:/sbin" ./ithaca-job "$@"; }
fixture create "$name"
job="$temp/Assistant/automations/$name"
if [[ $live == yes ]]; then
  cli=$(PATH="$HOME/.local/bin:$PATH" type -P claude)
  [[ $cli == /* && -x $cli ]]
  echo 'Reply with the exact text local fixture passed and nothing else.' > "$job/instructions.md"
else
  echo 'local test' > "$job/instructions.md"
fi
at=$(date -v+2M +%H:%M)
fixture enable "$name" daily "$at" text
plist="$temp/Library/LaunchAgents/$label.plist"
plutil -insert EnvironmentVariables.HOME -string "$temp" "$plist"
if [[ $live == yes ]]; then
  # The fixture has its own HOME. Only Claude needs the signed-in user's Keychain context.
  plutil -insert EnvironmentVariables.OWNER_HOME -string "$HOME" "$plist"
  plutil -insert EnvironmentVariables.OWNER_CLI -string "$cli" "$plist"
  plutil -remove StartCalendarInterval "$plist"
  plutil -insert RunAtLoad -bool true "$plist"
  cat > "$temp/.local/bin/claude" <<'LIVE'
#!/bin/bash
export HOME="$OWNER_HOME"
exec "$OWNER_CLI" --safe-mode "$@"
LIVE
fi
mkfifo "$temp/events"
exec 3<> "$temp/events"
plutil -replace StandardOutPath -string "$temp/events" "$plist"
plutil -replace StandardErrorPath -string "$temp/errors" "$plist"
/bin/launchctl bootstrap "$domain" "$plist"
loaded=yes
if [[ $live == yes ]]; then
  echo 'Checking noninteractive Claude access from a temporary LaunchAgent.'
else
  echo "Waiting for calendar trigger at $at"
fi
while read -r -t 180 event <&3; do
  echo "$event"
  case $event in
    response_saved) grep -qx 'local fixture passed' "$job"/????-??-??.md; break ;;
    started) continue ;;
    *) exit 1 ;;
  esac
done
if [[ ${event:-} != response_saved ]]; then
  echo "No completion event. Check graphical login and Claude authentication." >&2
  /bin/launchctl print "$domain/$label" | grep -E 'runs =|last exit code' >&2
  exit 1
fi
/bin/launchctl bootout "$domain/$label"
loaded=no
if [[ $live == yes ]]; then
  echo 'Claude returned the expected reply. Temporary job unloaded.'
else
  echo 'Live calendar test passed. Temporary job unloaded.'
fi
