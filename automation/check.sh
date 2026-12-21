#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export LC_ALL=C
perl -c ithaca-job
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
export HOME="$temp/Home & Space"
export PATH="$HOME/.local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
mkdir -p "$HOME/.local/bin" "$HOME/Assistant/automations" "$HOME/Library/LaunchAgents"
cat > "$HOME/.local/bin/launchctl" <<'MOCK'
#!/bin/bash
set -eu
case $1 in
  print) [[ $2 == gui/*/* ]] && { test -f "$HOME/loaded"; exit; }; exit 0 ;;
  bootstrap) [[ -z ${FAIL_LOAD:-} ]] || exit 1; touch "$HOME/loaded" ;;
  bootout) rm "$HOME/loaded" ;;
  *) exit 2 ;;
esac
MOCK
cat > "$HOME/.local/bin/claude" <<'MOCK'
#!/bin/bash
set -eu
if [[ $1 == auth ]]; then echo private-auth; test -z "${SIGNED_OUT:-}"; exit; fi
[[ $* != *fixture-content* && $* == *"--permission-mode dontAsk"* ]] || exit 1
[[ $* == *--strict-mcp-config* && $* == *--restricted* && $* == *--no-session-persistence* ]] || exit 1
[[ $* == *"--no-chrome --tools Read,Glob,Grep"* ]] || exit 1
[[ $(cat) == fixture-content ]] || exit 2
echo private-diagnostic >&2
case ${RESULT:-ok} in
  ok) echo '{"is_error":false,"result":"fake output"}' ;;
  denied) echo '{"permission_denials":[{}],"result":"private-response"}' ;;
  fail) exit 3 ;;
  bad) echo 'invalid' ;;
esac
MOCK
chmod +x "$HOME/.local/bin/"*
expect_error() {
  if "$@" >/dev/null 2>&1; then echo "Unexpected success: $*" >&2; exit 1; fi
}
job=$HOME/Assistant/automations/example
agent=$HOME/Library/LaunchAgents/local.ithaca.job.example.plist
expect_error ./ithaca-job create ../bad
./ithaca-job create example
expect_error ./ithaca-job enable example daily 08:23 read
echo fixture-content > "$job/instructions.md"
expect_error ./ithaca-job create example
expect_error ./ithaca-job enable example daily 25:00 read
expect_error ./ithaca-job enable example bad 08:23 text
expect_error ./ithaca-job enable example daily 08:23 all
expect_error env SIGNED_OUT=1 ./ithaca-job enable example daily 08:23 text
expect_error env FAIL_LOAD=1 ./ithaca-job enable example daily 08:23 chrome
test ! -e "$agent"
./ithaca-job enable example mon 08:23 read
expect_error ./ithaca-job enable example daily 08:23 read
[[ $(stat -f %Lp "$agent") == 600 && $(stat -f %Lp "$job") == 700 ]]
[[ $(plutil -extract StartCalendarInterval.Weekday raw "$agent") == 1 ]]
[[ $(plutil -extract StartCalendarInterval.Hour raw "$agent") == 8 ]]
[[ $(plutil -extract StartCalendarInterval.Minute raw "$agent") == 23 ]]
if grep -q 'fixture-content' "$agent"; then exit 1; fi
[[ $(plutil -extract ProgramArguments.1 raw "$agent") == "$HOME/Library/Application Support/Ithaca/jobs/example" ]]
./ithaca-job status example | grep -q Loaded
perl - "$job" <<'PERL'
use strict;
use warnings;
use Fcntl qw(:flock);
use Digest::SHA qw(sha256_hex);
umask 0077;
require './ithaca-job';
my $job=shift;
my $dir="$ENV{HOME}/Assistant/automations";
my $cli="$ENV{HOME}/.local/bin/claude";
my $hash=sha256_hex("fixture-content\n");
my @args=($dir,$job,$cli,'read',$hash,'2026-01-01');
my $never=sub {die 'unexpected execution'};
open my $lock, '>', "$dir/.scheduled.lock" or die $!;
flock($lock,LOCK_EX|LOCK_NB) or die $!;
run_job(@args,$never);
close $lock;
run_job(@args,\&invoke) or die 'first run failed';
run_job(@args,$never);
die unless contents("$job/2026-01-01.md") eq "fake output\n";
die unless ((stat "$job/2026-01-01.md")[2]&0777)==0600;
my $i=2;
for my $result(qw(fail bad denied)){
    local $ENV{RESULT}=$result;
    $args[5]="2026-01-0".$i++;
    die if run_job(@args,\&invoke);
    die if -e "$job/$args[5].md";
}
$args[4]='changed';
run_job(@args,$never);
my $log=contents("$job/events.log");
for(qw(busy_skipped duplicate_skipped changed_skipped response_saved cli_failed invalid_response permission_denied)){
    die "missing $_" unless $log =~ /\b$_\b/;
}
die if $log =~ /private|fixture|fake output/;
PERL
echo modified >> "$agent"
expect_error ./ithaca-job disable example
cp "$job/definition.plist" "$agent"
./ithaca-job disable example
test ! -e "$agent"
test -f "$job/instructions.md"
./ithaca-job enable example daily 23:59 chrome
expect_error plutil -extract StartCalendarInterval.Weekday raw "$agent"
./ithaca-job disable example
echo 'Scheduler fixtures passed.'
