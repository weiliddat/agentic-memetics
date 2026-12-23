# agentic-memetics

Ideas, prompts, skills and guides for AI agents. Bootstrap agents to work my way.

- prompts/
  - [AGENTS.md](prompts/AGENTS.md): verbatim copy of my Amp Global AGENTS.md, versioned for comparison and refinement
  - [PUCK.md](prompts/PUCK.md): personal instructions for Amp's Puck meta agent, loaded in every Puck conversation
  - [independent-review.md](prompts/independent-review.md): saved Amp prompt that gets a piece of work reviewed by two independent reviewers, the design first and then defects, and reports the findings
- amp/skills/
  - [running-local-reviewers](amp/skills/running-local-reviewers/SKILL.md): run and resume Amp reviewer threads in the current checkout using Python 3 and the Amp CLI
  - [recording-demo-videos](amp/skills/recording-demo-videos/SKILL.md): record product demo videos of a web app with title cards, a step-by-step story card and an optional voiceover
- skills/
  - design-review: say what a piece of work is for and whether it makes sense, then whether it needs everything it contains and what a simpler version would be
  - critique: critically walk through the intent, effectiveness, execution, and tradeoffs of any piece of work, software first
  - thermo-nuclear-review: audit correctness, security, breakage, developer experience, and feature-gate leaks
  - thermo-nuclear-code-quality-review: audit structure, simplification, canonical ownership, reuse, and maintainability
  - thermos: combine both independent thermo audits, prioritizing findings and recording reasons for rejection or deferral
  - rethink: step back from a piece of work to propose what you'd build instead, or argue for keeping it, and trace other reviews' findings to the design decisions behind them
  - setup-pr-context: install shared branch-aware PR.md storage and additive checkout synchronization
  - maintain-pr-context: maintain the current branch's shared PR.md as the source of truth for Linear-linked work
  - code-walkthrough: walk through and explain a feature
  - tmux: run, watch, and interrupt long-lived processes on an isolated tmux server a human can also attach to

## Working with prompts

[prompts/AGENTS.md](prompts/AGENTS.md) mirrors my Amp Global AGENTS.md setting verbatim. [prompts/PUCK.md](prompts/PUCK.md) contains my personal instructions for Amp's Puck meta agent. The root [AGENTS.md](AGENTS.md) contains instructions for working in this repository.

[prompts/independent-review.md](prompts/independent-review.md) mirrors my saved Amp prompt of the same name verbatim. A saved prompt is a message I send by name, while an agent loads a skill when a task matches the skill's description. This one uses [design-review](skills/design-review/SKILL.md), [thermo-nuclear-review](skills/thermo-nuclear-review/SKILL.md) and [running-local-reviewers](amp/skills/running-local-reviewers/SKILL.md).

Local reviewers share the checkout, so they can inspect uncommitted work. Their threads appear in the sidebar while running and archive when finished. The report links to each conversation. Follow-ups temporarily restore archived threads. If you restore a thread yourself or ask to keep it visible, it stays in the sidebar.

Review pending prompt edits with `git diff -- prompts/` and past revisions with `git log -p -- prompts/<file>`. Copy a reviewed revision into the instruction file used by your agent environment (for Puck, its personal instructions setting; for a saved prompt, the prompt itself) when ready to adopt it.

## Using selected skills

Link individual skill directories into the location that makes sense for your harness and scope. Use `~/.agents/skills/` as the global default, or a project-local or harness-specific skills directory when appropriate. Keep the destination as a real directory with one symlink per selected skill, rather than linking this repository's entire `skills/` directory.

For example, from this repository's root:

```sh
mkdir -p "$HOME/.agents/skills"
ln -s "$(pwd)/skills/critique" "$HOME/.agents/skills/"
```

Repeat for the skills you want. Include any sibling skills they depend on; `thermos` needs both `thermo-nuclear-review` and `thermo-nuclear-code-quality-review`, and `maintain-pr-context` uses `setup-pr-context` for setup and repair.

For persistent personal Amp skills, copy the selected skill directories unchanged to the top level of the User Skills repository listed by `amp skills repositories`, then commit and push there. This is how `design-review`, `critique`, `rethink` and the thermos pack are installed; it is a separate copy, not an automatic sync from this repository. New threads pick up pushed revisions; use Amp's skill reload in an existing thread.

## Thermos reviews

Ask explicitly for `thermo-nuclear-review`, `thermo-nuclear-code-quality-review`, or `thermos`; generic review requests do not invoke them. Each reviewer forms its findings before reading PR discussion or another reviewer's output. `thermos` uses isolated reviewers when the harness supports them, with a sequential fallback that discloses any loss of independence. Its combined report includes prioritized, deduplicated findings and a later **Not worth fixing now** section explaining every rejected or deferred reviewer finding. `deep-thermos` and `deep-code-review` remain retired.

See [ACKNOWLEDGMENTS.md](ACKNOWLEDGMENTS.md) for third-party work adapted by this repository.
