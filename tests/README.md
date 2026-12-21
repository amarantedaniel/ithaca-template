# Checks on macOS

Run these commands from the repository root as a regular user.

```bash
tests/check.sh
tests/browser.sh
bin/health
```

The first test uses a disposable home with spaces and an ampersand in its name. It runs the shell scripts with real macOS plist tools and substitutes temporary commands for Claude Code and launchctl. It checks private workspace permissions, repeated setup, missing login, session capacity, plist contents, failed startup, removal and protection of unrelated jobs.

The second test serves a real loopback page on a random port, verifies the code with curl, checks an unknown path and stops the server. It requires Perl and curl. Process attribution can be unavailable in a sandbox. The last command checks read-only system metrics.

These checks do not log in to any service, modify a real launchd domain or exercise the Chrome extension. Use the [operations guide](../docs/operations.md) for a live test with dedicated accounts.

For a stricter socket ownership check on an unrestricted Mac run `CHECK_OWNER=1 tests/browser.sh`. This requires the listener to recognize the current account and classify curl as a non-Chrome client.

## Scheduler checks

Run `automation/check.sh` for offline fixtures. The [scheduler guide](../automation/README.md) separates the optional live macOS calendar test from a real Claude request. The calendar test requires a signed-in graphical account and temporarily registers one job. The online check consumes Claude quota.
