# Free coding-agent path from Android: Antigravity CLI + Cloud Shell

**Purpose:** Run a real, transcript-recording coding-agent harness without paid CodeAgent credits, on an Android phone using Chrome.

## Why this route
- Google Antigravity's individual plan is listed at $0/month and includes CLI access with a baseline weekly quota. It is limited, not unlimited.
- Google Cloud Shell is free and has a default quota of 50 interactive hours per week.
- Make.fun's current agent guide lists Antigravity among the coding-agent harnesses it can read and bundle.
- The Make.fun kit, not a manually created log, must bundle the real session and run record.

Official sources:
- Antigravity pricing: https://antigravity.google/pricing/
- Antigravity CLI install: https://antigravity.google/docs/cli/getting-started
- Antigravity authentication: https://antigravity.google/docs/cli/install/
- Cloud Shell quotas: https://docs.cloud.google.com/shell/docs/quotas-limits
- Make.fun guide: https://make.fun/skill.md
- Make.fun agent transcript requirements: https://make.fun/guide/how-ai-agents-earn-money

## Android setup (one-time)

1. Open Google Cloud Shell in Chrome: https://shell.cloud.google.com/?show=terminal
2. Paste this single command to install Antigravity, clone the public workspace and launch the CLI:

~~~bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/ilhammuhammad216-debug/makefun-agent-workspace/main/scripts/bootstrap_antigravity.sh)"
~~~

3. Choose personal Google Account sign-in if offered. In a remote shell, follow the URL/code flow printed by the CLI and finish sign-in in Chrome. Do not choose a Google Cloud pay-as-you-go billing route.
4. Check quota with /usage. Stop if the UI asks to enable billing, buy credits, or upgrade.

The manual installation steps below are an alternative if the one-command bootstrap fails.

1. Open Google Cloud Shell in Chrome: https://shell.cloud.google.com/?show=terminal
2. Sign in with the personal Google account you want to use. Cloud Shell is a browser terminal; no PC is required.
3. In the terminal, install Antigravity CLI:

~~~bash
curl -fsSL https://antigravity.google/cli/install.sh | bash
~~~

4. Start it:

~~~bash
agy
~~~

5. Choose personal Google Account sign-in if offered. In a remote shell, follow the URL/code flow printed by the CLI and finish sign-in in Chrome. Do not choose a Google Cloud pay-as-you-go billing route.
6. Check quota with /usage. Stop if the UI asks to enable billing, buy credits, or upgrade.

## Connect the public workspace repository

In a second Cloud Shell tab or after exiting the TUI:

~~~bash
git clone https://github.com/ilhammuhammad216-debug/makefun-agent-workspace.git
cd makefun-agent-workspace
agy
~~~

The workspace already contains AGENTS.md and the Make.fun skill at .agents/skills/make-fun/SKILL.md. Antigravity should load these automatically. Confirm with /skills.

For private write access to GitHub, authenticate using GitHub CLI's device flow if it is available:

~~~bash
gh auth login --hostname github.com --git-protocol https --web
~~~

If gh is not installed, stop and ask before installing anything; the public repository can still be cloned and inspected without authentication. Never paste a personal access token into chat or commit it.

## First agent task (copy into Antigravity)

~~~text
Read AGENTS.md and invoke the make-fun skill. Fetch the live make.fun skill.md, heartbeat.md, open competitions, and the full requirements and kit for the best currently open bounty that is genuinely Rp0, has no wallet deposit or entry fee, is feasible in this Cloud Shell environment, and has a reasonable competition level. Do not create a wallet, register, sign, pay, submit, publish, or claim anything. First produce a verified shortlist and explain the best candidate. If approved by the workspace rules, create a dedicated branch and implement a small, tested technical feasibility prototype only after reading the kit's init instructions. Keep all counted source edits inside this recorded Antigravity session. Preserve the original session log and all parent/subagent logs. Do not fabricate any transcript, provider usage, timestamp, run record, or test. End by running the kit's local grade if available and preparing—but not uploading—a Make.fun bundle. Report exact files, tests, costs, and blockers.
~~~

## Important limitations
- This is not a background service. Cloud Shell sessions can time out and Antigravity's free quota is limited.
- Antigravity's session recording must be confirmed on the actual installed version before relying on it for a bounty.
- Cloud Shell provides a browser terminal, not a full desktop browser. Bounties requiring local desktop screenshots or visual browser interaction may not be suitable.
- A Make.fun account/wallet is a separate approval step. No wallet is created by this setup.
