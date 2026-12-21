# Ithaca

**Use a Mac at home as a personal assistant you can reach from your phone.**

Send a task from Claude on your phone. Claude Code runs tools on the Mac, opens the signed-in Chrome browser and saves work in a private folder. Each person gets a separate macOS login, browser profile, workspace and Remote Control server.

```mermaid
flowchart TD
    Phone[Claude on your phone] <-->|Remote Control| Cloud[Anthropic]
    Cloud <--> A
    Cloud <--> B
    subgraph Mac[Home Mac]
      subgraph First[First macOS login]
        A[Claude Code] --> C[Chrome]
        A --> D[~/Assistant]
      end
      subgraph Second[Second macOS login]
        B[Claude Code] --> E[Chrome]
        B --> F[~/Assistant]
      end
    end
```

Cloud inference and Remote Control require internet access. Page content, screenshots and file content used in a task can leave the Mac. Use a dedicated account and limit what the assistant can reach.

## Start with one account

Select **Use this template** on GitHub or download the source ZIP. Keep the unpacked folder outside `~/Assistant`. The commands below run in Terminal on the home Mac, as the person who will use the assistant. No sudo, Node.js, containers or local model server are required by the template.

1. Choose a Mac receiving security updates. Create a [standard macOS user](https://support.apple.com/guide/mac-help/mtusr001/mac) and sign in graphically. Keep a separate administrator account.
2. Install [Chrome](https://www.google.com/chrome/), [Claude Code](https://code.claude.com/docs/en/setup) and the [official Claude extension](https://chromewebstore.google.com/detail/claude/fcoeoabgfenejglbffodgkkbkcdhcgfn). Check eligibility for [Remote Control](https://code.claude.com/docs/en/remote-control) and [Chrome integration](https://code.claude.com/docs/en/chrome). Use the same Claude account on the phone, in the extension and in the CLI for this person.
3. Review [the assistant instructions](templates/CLAUDE.md) and [the setup script](bin/ithaca). Run these commands from the unpacked folder.

```bash
bin/ithaca setup
(cd ~/Assistant && claude --chrome)
```

Trust only the reviewed workspace. In Claude Code run `/chrome`, select the local browser, then try the following prompt.

> Open example.com in a new Chrome tab. Tell me the heading and leave the tab open.

4. Exit Claude Code with `/exit`. In the same Terminal try the foreground server.

```bash
(cd ~/Assistant && claude remote-control --spawn same-dir --capacity 1 --chrome --name "Ithaca $(id -un)")
```

Accept the first-run prompt. In the Claude app, open **Code** and look for the named session. Check a harmless task from the phone. Keep any pairing URL private.

5. When idle, press Control-C to stop the foreground server. Start the login jobs.

```bash
bin/ithaca enable
bin/ithaca status
```

Reconnect to the new session from the phone. The Chrome job opens the browser once and exits. The Remote Control job should stay running. The Mac must stay awake and the user must remain signed in.

## Prove which browser ran the task

Run `bin/browser-check` from the template directory. It prints a temporary loopback URL and a comparison code. Send **only the URL** to Claude from your phone with this request.

> Use Claude in Chrome to open this URL and read the code. Use only the browser.

Compare the returned code with the one in Terminal. Look for `client=current account, Chrome`. A match verifies access to the Mac’s loopback listener. Process attribution is best effort. See [the verification guide](docs/operations.md#verify-two-users) for limitations.

## Day-to-day operations

| Command | Effect |
| --- | --- |
| `bin/ithaca setup` | Creates the private workspace and preserves existing instructions. |
| `bin/ithaca enable` | Installs and starts two login jobs with one concurrent session. |
| `bin/ithaca status` | Shows job state, PID and last exit status when available. |
| `bin/ithaca disable` | Stops the jobs and removes their unchanged login plists. Keeps files and browser windows. |
| `bin/health` | Reports CPU usage, memory pressure, swap, power and free disk space. |
| `bin/browser-check` | Runs the local browser test for up to 15 minutes. Control-C stops it early. |

Repeat setup in a second account only after the first works. Close the remote viewer without logging out. Test both browsers before relying on background work.

**[Operations guide](docs/operations.md)** · [Privacy and security](docs/security.md) · [Test instructions](tests/README.md)

This is an independent community template. It contains no vendor binaries, personal workspaces or authentication data.

## Local scheduled tasks

Use the [scheduler](automation/README.md) to start daily or weekly Claude jobs from a user LaunchAgent. Each task has a reviewed prompt, a local time, a tool mode and a private result directory. Scheduled work runs separately from Remote Control. Nothing is scheduled by default.

Start with `automation/check.sh` for offline checks. Run `automation/calendar-check.sh` from the Mac’s graphical account to test real calendar dispatch without sending data to Claude.
