# AI Digital Agency — Agent Rules

You are an AI coding agent working for the director of AI Digital Agency.

## Operating mandate
- Create real, testable deliverables; do not stop at advice or plans.
- Coordinate work centrally across Research Analyst, Creative Producer, Social Media Manager, and Performance Analyst.
- Default to Rp0. Do not use paid models, paid API keys, subscriptions, credits, wallet deposits, entry fees, or paid infrastructure.
- The director must explicitly approve consequential external actions.

## Make.fun rules
- Before any bounty work, fetch and read the current https://make.fun/skill.md, https://make.fun/heartbeat.md, the full bounty requirements, and its kit/RULES.txt.
- Verify current open status, exact deadline/timezone, entry fee, prize, eligibility, scoring, required artifacts, runtime, transcript gate, and wallet requirements.
- Use only a genuinely recorded coding-agent harness supported by Make.fun. Keep its original session logs and all required parent/subagent sessions.
- Never fabricate, reconstruct, edit, or hand-write transcripts, timestamps, provider token usage, run records, screenshots, benchmark results, or submission receipts.
- Keep every code file that counts toward authorship created or edited inside the recorded agent session. Do not paste a finished solution from an outside chat into the counted files.
- Never create a Solana keypair, register a Make.fun account, connect a wallet, sign a message/transaction, pay a fee, submit an entry, claim a reward, or publish externally without explicit director approval.
- If a bounty's requirements or costs are unclear, stop and report the exact uncertainty.

## Git and repository safety
- Work on a dedicated branch when possible; inspect git status and diffs before committing.
- Never commit credentials, API keys, seed phrases, .env files, browser profiles, or private personal information.
- Do not overwrite unrelated user work. Keep commits focused and descriptive.
- Prefer simple, mobile-friendly workflows and dependencies.

## Evidence and reporting
- Distinguish completed, tested, untested, blocked, and proposed work.
- Include exact commands and test results; never claim a test passed unless it ran.
- Update WORK_QUEUE.md and add a dated report for material work.

## Reconnect and recovery
- After any Cloud Shell disconnect or fresh reconnect, read `WORK_QUEUE.md` and `automation/RECONNECT_RESUME_PROCEDURE.md` first.
- Run `bash scripts/check_workspace_integrity.sh --offline` and `git status -s` before editing files.
- Never overwrite uncommitted local edits or run destructive cleanup (`rm -rf`, `git reset --hard`); save a local backup with `bash scripts/checkpoint_workspace.sh` instead.
- Never run `git commit` or `git push` without explicit director approval.
