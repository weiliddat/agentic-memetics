---
name: quick-review
description: Walks the user through a piece of work and says whether to go ahead with it, looking for what a follow-up change couldn't put right, such as lost access, wrong data or something wrong sent to a customer. Covers a PR, a branch, uncommitted changes or a plan. Use only when the user explicitly asks for quick-review or a quick review by name.
---

# Quick review

Walk the user through a piece of work and tell them whether you'd go ahead with it. The work is the changes in the current conversation, including uncommitted ones, unless they name a PR, a branch or a plan.

Do this yourself, without separate reviewers. Form your own view from the stated goal and the code, and leave other people's and bots' reviews of the work unread. Don't change the work or post anything unless separately asked.

## Walkthrough

Start with what the work is for, what changes for the people who use or run it, and how it works, so that the user could explain it to someone else.

## Whether it does its job

Compare the result with what was asked for. Read the full request, such as the ticket's own description and comments rather than a summary or a copy, and check each thing it asks for and each fact it gives about the systems, data and people involved. Judge by what someone would actually get in real use. Raise anything missing or unlikely to work even when a follow-up could fix it. It doesn't have to stop the work from going ahead, but the user should know before deciding.

## What would be hard to put right later

Most bugs and design issues can be fixed in a follow-up, and refactoring is cheap. For each problem, ask: if this goes out, would we notice, and would a follow-up change then put everything right? Look hardest where either answer is no:

- People lose access they need, or get access they shouldn't have.
- Data is lost or saved wrong, or saved in a shape that will be hard to extend, change or migrate.
- Something wrong leaves our system, such as an email or a write to a customer's system, or a person or an agent decides based on something wrong or incomplete that looks fine to them.
- Other code, customers or integrations start to depend on a contract we'd want to change.
- A rollout, a retry or two things running at once leaves damage that doesn't clear up on its own. Errors and delays while old and new versions overlap are fine when the work waits or fails safely and then completes. When it wouldn't, prefer having the old version refuse work it doesn't understand, so that the new one picks it up, over adding locks, leases or multi-phase deployments.

Work from what the change actually does to the world. Go through each place where it saves, deletes or sends something, including requests from the frontend and saves that happen as a side effect of another action, and each thing it hands to a person or an agent to decide on. Compare what goes out now with what went out before, including fields that are no longer sent, and read the code that receives it, because existing code that was harmless can break when its callers change. For each one, consider what it replaces, what is left behind when a step fails or stops halfway, and whether that sorts itself out.

Before you say something has to be fixed first, trace the real path that leads to it, or reproduce it when that is cheap, and say which you did.

## Design

Step back on the design too: how you would have built it, and whether something that already exists does the job. Raise a design point when it gets more expensive once other code or data depends on it, or when a much simpler approach exists.

## Answer

Say in plain words whether it does what was asked for, whether you'd go ahead, what you'd fix first and why it can't wait, and briefly what is worth following up on. "Nothing has to be fixed first" is a complete answer. Say what you didn't check when it affects how far the user can rely on this.
