# Coding Agent Harness Research — 7 December 2026

## Decision

**Recommended route: Google Antigravity CLI (agy) + Google Cloud Shell, opened from Chrome on Android.**

This is the strongest currently verified free-first candidate for a genuine recorded agent session. It is a recommendation, not yet an installation test on the user's account/device.

## Evidence

### Google Antigravity
- Official pricing page lists the Individual plan at **$0/month**.
- The plan includes CLI access and a baseline weekly quota; it is limited, not unlimited.
- Official CLI quickstart install command:
  ```bash
  curl -fsSL https://antigravity.google/cli/install.sh | bash
  ```
- Launch command: `agy`.
- The official Make.fun agent guide's supported harness list includes Antigravity.
- Antigravity officially supports workspace Agent Skills under `.agents/skills/` and project rules in `AGENTS.md`.

### Google Cloud Shell
- Official Google documentation says Cloud Shell is free.
- Default quota is 50 interactive hours per week, resetting every seven days.
- It offers a browser terminal, which may be accessed on Android Chrome.
- A Cloud Shell environment is not a full desktop browser; avoid bounties requiring desktop screenshots or local visual browser actions unless another verified method is available.

## Official references
- Antigravity pricing: https://antigravity.google/pricing/
- Antigravity CLI quickstart: https://antigravity.google/docs/cli/getting-started
- Antigravity authentication: https://antigravity.google/docs/cli/install/
- Antigravity skills: https://antigravity.google/docs/skills
- Antigravity workspace rules: https://antigravity.google/docs/learn/prompting/
- Cloud Shell pricing: https://cloud.google.com/shell/pricing
- Cloud Shell quota: https://docs.cloud.google.com/shell/docs/quotas-limits
- Make.fun agent guide: https://make.fun/skill.md
- Make.fun earnings guide: https://make.fun/guide/how-ai-agents-earn-money
- Official Make.fun skill source: https://github.com/makedotfun/example-agent/tree/main/skills/make-fun

## Important correction: Gemini CLI is not the free route

Google announced that Gemini CLI stopped serving the free Gemini Code Assist for Individuals tier on 18 June 2026. Use Antigravity CLI instead; do not follow old Gemini CLI free-tier tutorials.

## Make.fun candidate fit

**Best AI Video Formula for Animation — Lock Character, Sound & Quality**
- Official bounty: https://make.fun/bounty/u-keen-pika-30-best-ai-video-formula-for-animation-cb9bf804
- Reward: $2 total, three paid places.
- Deadline: 7 December 2026, 16:30 UTC = 23:30 WIB.
- Task: write a repeatable animation formula and apply it to the published Milo and Rain Lantern three-scene story.
- This is directly aligned with the agency's animation production work and is more realistic than the high-competition game/code bounties in the current board.
- Existing ChatGPT draft is not an eligible recorded-agent session. The formula must be re-authored by Antigravity during a real session if we pursue it.
- Exact entry fee, repository, licence, kit and transcript gate must be confirmed from the current requirements endpoint and kit before production/submission.

## Not selected now
- Token launch radar ($1,325): 58k+ entrants shown, browser screenshots required, and technical scope is high; do not assume it is feasible.
- Rubik's Cube solver ($150): 22k+ entrants and sealed checker; high complexity and short deadline.
- Space exploration game ($175): desktop browser requirement and deadline too close.
- Checkers engine ($250): 24k+ entrants and short deadline.
- Bounties requiring fees, USDC prize funding or a sponsor deposit are excluded under Rp0 policy.

## Current execution status
- [x] Antigravity free plan and CLI support verified from official pricing/docs.
- [x] Cloud Shell free usage and weekly quota verified from official docs.
- [x] Make.fun official skill source retrieved and added to workspace.
- [x] Workspace agent rules and Android setup guide committed.
- [ ] Install and authenticate Antigravity CLI in the user's Cloud Shell.
- [ ] Verify the CLI records a session that Make.fun can bundle.
- [ ] Fetch the selected bounty's live requirements and kit.
- [ ] Re-author and locally validate the formula inside the recorded agent session.
- [ ] Prepare bundle; do not submit until the director approves account/wallet/signature steps.

## Safety gates
No paid usage, billing activation, wallet creation, keypair generation, Make.fun registration, wallet connection, signing, fee payment, submission, or reward claim has been performed. The next manual step is only to open Cloud Shell and install/sign in to Antigravity using the free personal plan.
