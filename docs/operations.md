# Operating the home Mac

## What runs where

The template uses the current username and home directory. It installs no system daemon. The login jobs belong to the current graphical session. SSH on its own cannot create that desktop.

| Location | Purpose |
| --- | --- |
| `~/Assistant` | Private workspace with instructions, inbox, output, documents, tools, automations and logs |
| `~/Library/LaunchAgents/local.ithaca.chrome.plist` | Opens Chrome in this user’s desktop at login |
| `~/Library/LaunchAgents/local.ithaca.remote.plist` | Runs Claude Code from the workspace at login |
| `~/Library/Application Support/Ithaca` | Copies of the installed definitions for safe removal |

An unsuccessful Remote Control exit requests a relaunch. The job has a 120-second throttle. A clean exit can leave it stopped. A running process does not guarantee phone connectivity. Confirm with a fresh task. Browser recovery after a crash may require manually reopening Chrome.

## Verify two users

1. Set up two standard accounts with distinct sign-ins. Keep both logged in with Fast User Switching or independent graphical logins. Screen Sharing capabilities vary across machines and macOS versions.
2. Run `bin/browser-check` in each account. Give each phone its own URL. Keep both comparison codes private until you have the responses.
3. Disconnect the viewers. Send both requests and compare the results with the Terminal output. The temporary server is bound to IPv4 loopback. Any local process can reach the URL. The code is a test value, never a credential.
4. Check for the expected account and Chrome label on each server. If macOS restricts socket metadata or Chrome uses a different path, attribution may say unknown or other. A code alone cannot prove which account made the request. Stop and investigate if a different account appears.
5. Use different harmless pages and observe both windows during simultaneous tasks to check for cross-account actions. Request timestamps alone cannot establish overlap. Test sensitive sites only after checking identities. Avoid actual purchases and submissions in tests.

## Remote access and power

Use [Screen Sharing](https://support.apple.com/guide/mac-help/mh11848/mac) for interactive sign-in. Enable it in System Settings on the host. Limit it to specific accounts. Keep legacy VNC passwords off. If using a private network such as [Tailscale](https://tailscale.com/docs/install/mac), review access rules and inbound settings on each client. Keep a trusted LAN fallback. Phone Remote Control can work without a VPN.

Check [Mac sleep settings](https://support.apple.com/guide/mac-help/mchle41a6ccd/mac) with the machine on power. A short supervised test can use `caffeinate -i` in a separate Terminal until Control-C. Closing a laptop lid can suspend the computer despite an idle assertion. Test actual connectivity before moving it out of reach. Keep ventilation clear.

After a cold restart, plan for local disk unlock and graphical logins. Do not assume the VPN, keychain, browser or Remote Control is available before login. Keep FileVault and login protections enabled. Only test reboot when someone can recover the computer.

## Capacity and troubleshooting

Start with one session per account. Check `bin/health` at idle and under realistic work. Watch sustained memory pressure, swap growth and responsiveness. Enable Chrome Memory Saver where appropriate. Extra sessions in one account share files and a browser. They can overwrite work or act in the same tabs.

To change capacity, finish active work, run `bin/ithaca disable` and then `bin/ithaca enable 2` for two sessions. To restore the default, disable and enable without a number. These commands disconnect the current server. Before retrying interrupted actions, check for receipts or existing output.

If the phone loses contact, check `bin/ithaca status`, internet access and the logged-in user. An inactive Chrome opener is expected. If Remote Control repeatedly exits, disable the jobs and repeat the foreground test in the README. Check `claude auth status` privately, then `/chrome` inside Claude Code. Review permissions and sign in again if required. If the CLI path changes after an update, reinstall the jobs from the new shell.

## Remove

Run `bin/ithaca disable` as each owner while logged in. This leaves Chrome open and retains workspace files and the reference copies in Application Support. If the definitions differ, inspect them before removal. For complete retirement, review saved data and sign out of each service. Revoke connected devices separately.

## Local automation

Follow the [scheduler guide](../automation/README.md) to prepare, approve and verify a local task. Calendar jobs have their own lifecycle. Disabling Remote Control leaves them registered. Disable each job separately before retiring an account.
