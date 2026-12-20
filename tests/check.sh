#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
for script in bin/ithaca bin/health tests/*.sh; do bash -n "$script"; done
/usr/bin/perl -c bin/browser-check
plutil -lint templates/*.plist
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/Example & User"
export PATH="$tmp/mock:/usr/bin:/bin:/usr/sbin:/sbin"
mkdir -p "$tmp/mock" "$HOME/.local/bin"
cat > "$tmp/mock/launchctl" <<'MOCK'
#!/bin/bash
set -eu
case "$1" in
  print)
    case "$2" in
      gui/*/*) test -f "$HOME/${2##*/}" && echo 'state = running' || exit 1 ;;
      gui/*) exit 0 ;;
      *) exit 2 ;;
    esac ;;
  bootstrap)
    [[ -z ${FAIL_REMOTE:-} || $3 != *remote.plist ]] || exit 1
    touch "$HOME/$(basename "$3" .plist)" ;;
  bootout) rm "$HOME/${2##*/}" ;;
  *) exit 2 ;;
esac
MOCK
cat > "$HOME/.local/bin/claude" <<'MOCK'
#!/bin/bash
case "$*" in
  'auth status') test -z "${SIGNED_OUT:-}" ;;
  'remote-control --help') echo '--spawn --capacity --[no-]chrome --name' ;;
  *) exit 2 ;;
esac
MOCK
chmod +x "$tmp/mock/launchctl" "$HOME/.local/bin/claude"
expect_failure() {
  if "$@" >/dev/null 2>&1; then echo "Unexpected success: $*" >&2; exit 1; fi
}
agent="$HOME/Library/LaunchAgents/local.ithaca.remote.plist"
expect_failure bin/ithaca enable
bin/ithaca setup
[[ $(stat -f %Lp "$HOME/Assistant") == 700 ]]
for folder in inbox output documents tools automations logs; do
  test -d "$HOME/Assistant/$folder"
done
echo Personal >> "$HOME/Assistant/CLAUDE.md"
bin/ithaca setup
grep -qx Personal "$HOME/Assistant/CLAUDE.md"
mv "$HOME/Assistant/CLAUDE.md" "$HOME/preserved"
ln -s "$HOME/preserved" "$HOME/Assistant/CLAUDE.md"
expect_failure bin/ithaca enable
unlink "$HOME/Assistant/CLAUDE.md"
mv "$HOME/preserved" "$HOME/Assistant/CLAUDE.md"
expect_failure bin/ithaca enable 0
expect_failure bin/ithaca enable -1
expect_failure env SIGNED_OUT=1 bin/ithaca enable
for limit in 1 3; do
  if [[ $limit == 1 ]]; then bin/ithaca enable; else bin/ithaca enable "$limit"; fi
  [[ $(plutil -extract ProgramArguments.5 raw "$agent") == "$limit" ]]
  [[ $(plutil -extract WorkingDirectory raw "$agent") == "$HOME/Assistant" ]]
  [[ $(plutil -extract ProgramArguments.0 raw "$agent") == "$HOME/.local/bin/claude" ]]
  [[ $(plutil -extract ProgramArguments.8 raw "$agent") == "Ithaca $(id -un)" ]]
  [[ $(stat -f %Lp "$agent") == 600 ]]
  expect_failure bin/ithaca enable
  bin/ithaca status | grep 'state = running'
  bin/ithaca disable
  test ! -e "$agent"
done
expect_failure env FAIL_REMOTE=1 bin/ithaca enable
test ! -e "$agent"
test ! -e "$HOME/Library/LaunchAgents/local.ithaca.chrome.plist"
test ! -e "$HOME/local.ithaca.chrome"
bin/ithaca disable
echo unrelated > "$agent"
expect_failure bin/ithaca enable
expect_failure bin/ithaca disable
grep -qx unrelated "$agent"
grep -qx Personal "$HOME/Assistant/CLAUDE.md"
echo "All fixture checks passed."
