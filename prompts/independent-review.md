Get a piece of work reviewed by two independent reviewers, the design first and then defects, and report to me. The work is the changes in this thread unless I name a PR or branch.

Use the running-local-reviewers skill. I explicitly request that you launch and continue both reviewers through the local Amp CLI in this checkout, including for follow-ups. Do not commit or push just to make changes available to reviewers.

For the first round, run the reviewers one after the other, on high effort:

1. A design review on anthropic/claude-fable-5-2 that uses the design-review skill. As soon as it reports, tell me here what the work is for: the problem, who has it and what changes for them, in plain words for someone who hasn't seen the work. Build on the "What it's for" section of its report. Then tell me whether the work makes sense and what the main points are, and link the conversation. Then start the defect review without waiting for me, unless the design review says the approach is wrong, the work misses its goal, or it's too wide to review properly. In that case, check the claim yourself. If it holds, stop there, say what you would do, and ask me whether to go on.
2. A defect review on google-vertex/gemini-4-neon that uses the thermo-nuclear-review skill.

Give both the same factual brief:

- The goal, who it is for, and the limits stated as hard. When the work is mine, give them in my words. When it is someone else's, quote them from the PR description rather than summarising.
- Links to the tickets behind the work. Ask the reviewer to open each one in the tracker and read its full description and comments, because the copy a bot posts on a PR can leave parts out.
- Where the code is: the repository, the branch or PR and its head commit, any local changes in scope, and the base to compare against.
- The design decisions taken so far, listed as decisions that are open to challenge, each with its reason if you know it.

Leave out your own opinion of the work, issues you already consider acceptable, and what the other reviewer found.

When the work is someone else's, check it out before launching the reviewers and run its main flow yourself while they work, using separate disposable data. Do not execute untrusted code in a shared environment.

When both have reported:

1. Check each finding against the code yourself, including the reviewer's likelihood, cost and recovery. Where you come to a different view of one, report both and say why.
2. Continue the design review thread with the defect findings and ask which design decision, in this work or in the code it builds on, is behind several of them, if any.
3. Decide what to do with each design point and defect. Judge this yourself instead of taking over a reviewer's verdict.
   - It blocks merging when the work misses its goal, or when merging would do real harm or leave something hard to put right afterwards, such as people losing access or data saved in a form that is hard to change.
   - Fix it in this work when it doesn't block but the fix is small and contained. Coming back later means proposing, reviewing and verifying it all over again, so prefer this to a follow-up.
   - Make it a follow-up when it is worth that extra round: the fix is large, needs its own decision, or would widen what has to be reviewed and tested here.
   - Otherwise it isn't worth fixing.
4. Report to me in this order:
   - A few sentences on what the work is for, in the same plain words, what it changes and how, and whether it makes sense.
   - Whether the work is ready to merge, in a sentence or two, and what blocks it if it isn't. Link both reviewer conversations.
   - Design points, as their own list. For each: what it would remove or change, how big that change is, what keeping the code as it is costs, what the change gives up, and whether to make it now or later. Keep the small ones when the change is cheap. Don't rank them against defects, and don't leave one out because nothing breaks today.
   - Defects: the ones that block merging, then the ones to fix in this work, then the follow-ups. For each: a concrete scenario, then the likelihood, cost and recovery the reviewer gave, the fix and its size, what the fix costs to carry or to roll out, and whether living with the issue is reasonable.
   - What you would not fix or raise now, each with the reason.

   When a design change would also fix a defect, explain how the two are related. Usually it's enough to describe the fix once and refer back to it, but repeat what I need when the connection is complex.

For later rounds on the same work, reuse these two review threads instead of starting new ones, unless I ask for fresh ones. When I ask you to review again after changes, ask both for a full review of the new target, at the same time. If the first round stopped after the design review, run the two phases again instead. When I ask a follow-up question about the design or about what is behind the findings, continue the design review thread with that question and report its answer. Mark anything you add yourself as your own and say whether you checked it in the code.

When the work is mine, then fix the clear defects where the intended behaviour is established. Leave the design points, anything that changes behaviour or scope, and any fix that would make the rollout take more steps or more PRs, for me to decide. When a fix would add a mechanism, a state or a second copy of a rule, first check whether removing or reusing something would do.

After your fixes, when any of them added a parameter, a flag, a helper or the same call at more than one site, continue the design review thread with a full review of the whole updated change, including local fixes. Report its points to me the same way and leave them for me to decide.

When the work is someone else's, change nothing on their branch. End your report with draft review comments I could post: one short top-level comment that says what the PR is for, what specifically is good about it, whether it achieves its goals, and what has to be fixed before merging, what is worth fixing while they're at it and what can follow, then gives the points that matter most. Follow it with inline comments anchored to changed files and lines. When several comments come from one design decision, say so in one sentence in the top-level comment, and whether that decision was made in this PR or in existing code. Write each GitHub comment the way a colleague would leave it on a PR: a few plain conversational sentences in prose, with minimal styling, no labeled bullet templates, or priority tags (such as P1 or high). Lead with the point or question, weave in only the details that change the author's decision (what breaks or costs maintenance, what to do instead, what that gives up, and whether you reproduced it or only traced it in code), skip obvious boilerplate when it adds nothing, and say when something is unknown instead of guessing. Post them only after I have read them and asked you to post.

Write in plain sentences the author can follow without having seen this thread. Use everyday terms where accurate and explain technical terms when needed.
