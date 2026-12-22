---
name: running-local-reviewers
description: Runs and resumes independent reviewers as visible Amp child threads in the current checkout. Use when the user or their saved prompt explicitly requests local Amp CLI reviewers, including follow-up rounds.
---

# Running local reviewers

Use `scripts/reviewer.py` from this skill for both new reviews and follow-ups. Run it from the root of the checkout under review. The caller chooses the reviewers, questions, models, effort and how to use the findings.

## Agree on the target

Give each reviewer the same factual context, the comparison baseline and its assignment. Name the review skill to load if one was requested. For work in progress, identify the relevant staged, unstaged and untracked files. No commit or push is needed. For a PR, verify the checkout matches the requested head before starting.

Keep the checkout stable until the round finishes. If it changes, recheck affected findings. Keep your conclusions and other reviews out of the first round. A returning reviewer remembers earlier discussions, so use a new thread when the user wants a fresh opinion.

Local reviewers share your access. These instructions cannot isolate untrusted code. If the review requires executing untrusted code, stop and ask for an isolated environment.

Mention any running app, portal or disposable test data that can help verify the work. The script adds `reviewer-instructions.md` to the initial brief and supplies the absolute checkout path, a fresh scratch directory and a unique browser session name on every turn.

## Run and follow up

Use the script's absolute path. For example, with `$reviewer` set to that path and `$dir` to the coordinator's scratch directory:

```sh
python3 "$reviewer" start --title 'Design review · Import validation' \
  --model anthropic/claude-fable-5-2 --effort high < "$dir/design.md"

python3 "$reviewer" continue "$thread_id" < "$dir/follow-up.md"
```

Omit model and effort when unspecified. Start independent reviewers in parallel with separate shell calls and short initial waits. Share each URL as it appears, link the conversations in the final report and retain the role, thread ID and target for later rounds.

New reviewers archive when they finish. Use `start --keep-visible` only when the user asks to keep a reviewer in the sidebar. Pass archived reviewer IDs directly to `continue`: the script restores them for the turn and archives them again afterwards. It leaves already visible reviewers visible. Do not restore them yourself before continuing.

Use `wait_for_threads` for long waits and `shell_command_status` to collect each process exit and report. Quiet output is normal while the reviewer works. Check that the report answers the assignment before counting it as complete. If a run fails, inspect the thread before retrying, preserve partial findings and disclose missing coverage. Never silently substitute another reviewer.

For follow-ups, use `continue` with the exact idle thread ID. State whether to review the full new target or answer a specific question. Do not use `send_thread_message`: the local executor exits after each turn. If a message is already pending, check its status rather than sending it twice. Use `get_thread_status` to verify the model if needed; the CLI's initial event can misreport it on continuation.
