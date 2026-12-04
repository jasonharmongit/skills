---
name: resolve-pr-comments
description: Invoke only when resolve-pr-comments is mentioned by name. Triages a pull request's unresolved review threads and discussion comments, closes the settled threads, and applies the remaining fixes in one pass before reporting.
metadata:
  author: jasonharmon
  dependencies: doctor
---

## Steps

1. Find the PR for the current branch with `gh pr view`. In one GraphQL query, fetch discussion comments, review bodies, and every review thread with its `PRRT_…` id, resolved and outdated state, path, line, and each comment's author, body, and `databaseId`.
2. Read the branch diff from `git merge-base HEAD origin/main`, including uncommitted changes. Read the PR title, body, and linked ticket to pin the **core intent** of the branch. Read resolved threads and their replies too: they show which findings in discussion comments the branch already settled.
3. Triage each unresolved inline thread, and each finding in a discussion comment that is neither a Linear ticket linkback (`linear-linkback`) nor wrapped in `<details>`, against the current code. Skip bullets that are only non-actionable affirmations (for example bot summaries that report no bugs or no issues). **Self-service**: before a verdict, run every factual check and verification step you can perform with the tools you have (shell, dev server, browser, production read replica, Sentry, and similar). Complete that work before the report. Do not defer runnable checks to the user or list them under **Settled** as procedural homework. Give every finding one verdict:
   - **settled**: already addressed, obsolete, not worth changing, a formatting-only request, a race with a rare window and a low-stakes outcome (including concurrency on manual-only entry points), **deploy drift** (in-flight jobs or workflows started before deploy lack a step the release adds; settle when the event is low volume, the window is brief, and the realistic harm is bounded noise such as a false alert—not wrong persistence, billing, or auth), a change that only handles a case the current code does not reach, **dead code** (the finding applies only to compatibility or in-flight paths the product no longer schedules or routes to; confirm in code or domain docs before settling), an existing-data edge case with no matching rows on the read replica, **unrealistic reachability** (the failure requires inputs, configuration, or circumstances outside how the product is actually operated; technically possible, not realistic use), or **boot config validation** (fail-fast checks on application config or env-derived values at process startup). Never **apply** those findings.
   - **flag**: a choice only the user can make, a fact you could not answer after running the checks **self-service** allows, or a **scope shift** (the suggested fix would skip, bypass, or replace behavior the branch deliberately ships, often because the review optimizes noise, cost, or abuse on an incidental path). Report scope shifts under **Flagged** with the tradeoff; leave the tree unchanged and the thread open until finish. A comment that specifically asks to add or change documentation is **apply**.
   - **apply**: the current code can reach the failure under realistic use, the change is worth making, and it **preserves core intent** (hardening, tests, ordering, anchoring, etc. without undoing what the PR is for). For backfills and other fixes on data already in production, confirm matching rows on the read replica first. Net-new behavior has no production rows yet; reachability alone is enough there.
4. For each settled inline thread, reply with one short sentence that says why, then resolve it. Leave discussion comments alone: no reply and no resolve.
   - Reply with REST, one command per reply, using the thread's first comment `databaseId`:

     ```bash
     gh api -X POST "repos/{owner}/{repo}/pulls/{pr_number}/comments/{root_comment_id}/replies" -f body='...'
     ```

   - Resolve with the GraphQL `resolveReviewThread` mutation and the `PRRT_…` id.
5. Make each **apply** change with the smallest blast radius: change only what the finding requires, and preserve existing style and layout unless the finding asks otherwise. Never **apply** a **scope shift**; those stay **flag** only. When a review suggestion or proposed fix goes beyond that, take the substantive part only and note what you skipped in the report. Update or add the tests the change touches. Leave applied threads open until finish.
6. Stop and report without running formatters, the repo's standard check command, or tests, and without staging, committing, or pushing. The report is the only message the user sees; keep steps 1-5 internal. When triage found nothing to act on, the message is `Nothing to report.` Otherwise the report contains only these sections, in this order; omit an empty one. State each concern without naming the comment or its author.
   - Do not list findings from review threads already **resolved** on GitHub. Do not list findings already addressed on the branch when they appear only inside a discussion comment wrapped in `<details>`. Do not list non-actionable affirmations in any section.
   - `### Fixed`: a numbered list of **apply** findings. Each item states one high-level concern and the fix, in plain, concise terms; describe new runtime behavior in present tense with `we now` and code edits in past tense.
   - `### Flagged`: a numbered list of **flag** findings, in the same format, for concerns you left unchanged. Each item states the concern and the decision it needs.
   - `### Settled`: a numbered list of **settled** findings from still-open inline threads or discussion comments (step 3) that a reader might still expect in **Fixed** or **Flagged**. Each item states the concern and why it was not changed (for example: already on the branch, out of scope for this PR, follow-up ticket, or reviewer marked non-blocking). Include verification you ran under **self-service** in **Fixed** (or omit when it only confirms an **apply** fix). State the reason explicitly; do not use vague deferral such as "left as-is," "per the review," or "ignored."

## Finish

Run this only when the user explicitly says "finish", in a later turn. The steps above stop at the report.

1. Resolve every inline thread still open. Use the reply and resolve commands in step 4.
   - **apply**: reply with one short sentence that says why, then resolve.
   - **flag**: when the user gave a reason, reply with that reason, then resolve. When they gave none, resolve with no reply.
2. Run `cbc` as its own shell command (collapses bot PR issue comments).
3. When this pass changed code, read and follow the doctor skill, then commit and push to the PR.
4. Read `gh pr view --json body,title`. Edit with `gh pr edit` when the title or body is factually wrong or stale after this pass. Patch in place; keep structure and voice. Do not append finish-only work (comment-resolution fixes, thread summaries, test plans, or new sections) unless it changes what the branch actually ships. Skip when accurate.
