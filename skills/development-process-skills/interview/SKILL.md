---
name: interview
description: Invoke only when interview is mentioned by name. Locked assumptions and frontier questions asked in rounds before a phased sketch
metadata:
  author: jasonharmon
---

## Workflow

Lock the open decisions here. The implementation sketch comes later.

The goal is full alignment with the user, ready for implementation — not an interview for its own sake. **Zero questions** is a complete interview when the ticket, chat, and repo facts leave no real fork. Otherwise ask only what remains after that bar.

0. **Responsibility gate** — Run before step 1 and before any codebase search under this skill. Use the user's request and, when work is ticket-driven, that issue's title and description only. **Resolve the Linear issue** when ticket-driven and no issue is loaded yet:
   - **Given** in the user's message: an identifier (`SUR-123`), a Linear URL, or a short search phrase. If ambiguous, Linear search once; ask only if search is not useful.
   - **Not given:** read the current git branch (`git branch --show-current`). In Linear, find the issue for that branch name. If none matches, ask which ticket they mean.
   - Load the issue with Linear MCP (`get_issue`).
   Judge whether scope has more than one deliverable a reviewer would reasonably ship as separate PRs (for example read-only visibility vs a new write path, API vs dashboard, docs vs product code). A single responsibility: continue silently to step 1.
   - Multiple responsibilities: stop in chat. Open with "Before we continue, I'm noticing multiple responsibilities in scope:", then a numbered list (one plain-language line each). Ask: "Are you sure you want to address all of these at once (say `yes`), or do you want me to break them out into separate tickets (say `separate`)?" Wait for `yes` or `separate`; treat anything else as discussion until one of those appears.
   - **`yes`:** Continue with full scope. Record that scope stays combined under locked assumptions in step 1.
   - **`separate`:** Say you will create separate tickets, then start with the first responsibility. Create a Linear sub-issue per responsibility (`parentId` = parent issue): copy project and milestone from the parent; assign `me`; keep team labels the parent had and add an appropriate type label per slice (`feature`, `bug`, `improvement`, `chore`, `documentation`, …); put every sub-issue except the first in Todo; keep the first sub-issue in the parent's workflow state when the parent was already started. Sub-issue acceptance criteria must restate only what the parent ticket and interview locked for that slice; do not copy inferred plan bullets the parent never required. Comment on the parent that work was split into the sub-issues. Check out the first sub-issue's `gitBranchName`. Continue to step 1 scoped to that responsibility only.

1. **Draft locked assumptions** — Extract assumptions from the approach being explored, your research, investigation, and chat history with the user. Start with the primary approach, then add key constraints, scope boundaries, and decisions already made.
   - Very concise: one short phrase or sentence per bullet
   - **Ticket fidelity** — Restate or split what the ticket (title, description, acceptance criteria) and the user’s explicit chat already require. Do not add net-new product behavior (extra UI, extra surfaced data, new endpoints) from codebase affordances, competitor shape, or problem-statement wording alone.
   - Also lock **implied decisions** and **obvious** corollaries: one reasonable reading of the ticket and approach, with no real fork. Record them here; do not ask the user to confirm them
   - **Stated approach** — If the user already chose an approach in this conversation ("adopt that", "let's do X", "switch to Y"), lock it in step 1 with the scope that approach obviously implies. Do not ask whether to do X, whether to apply X end-to-end, or whether to ship a partial X unless they hedged (only some areas, consider, optional)
   - Investigation may suggest **enhancements** beyond the ticket; keep those off locked assumptions until the user asks. **Precedent** from the same product surface (how sibling features format errors, authorize, or scope inputs) is not an enhancement — lock it in step 2
   - Add a bullet beyond what the approach and chat history already establish only when the user asks for it
   - Hold the list for now. Nothing reaches the interview file until step 3 establishes there is a frontier

2. **Gather facts** — Run only after step 0 passes (`yes` or `separate` with a narrowed ticket). Facts are your job, never the user's. Think deeply about what still needs to be decided, then settle every part of it the environment can answer within the **fact boundary**:
   - User-provided context: the current message, attachments, URLs the user sent, and chat history in this conversation
   - The immediate repo: source, tests, docs, and plan files the user attached or named in this conversation
   - External sources and tools: web search, public docs, and read-only checks you can run yourself
   - Do not read local paths outside the immediate repo — including other plan files, other repos, or `~/plans` — unless the user explicitly points you there
   - Subagents and codebase search stay inside the fact boundary
   - Put only *decisions* to the user; resolve any fact you can look up or figure out within the boundary yourself
   - Before treating something as a gap, check whether it is already locked or implied. If yes, do not ask
   - Identify gaps: which decisions would change what the ticket **delivers** or what the user **sees**? Placement-only choices (which module owns a check, thin wrapper vs fat controller) are not gaps when every option matches ticket behavior — follow prevailing repo pattern and lock it

3. **Compute the first frontier and write it** — The open decisions form a tree: every decision branches into the decisions that hang off it. The **frontier** is every decision whose prerequisites are already settled — the questions you can ask *now* without guessing at answers you have not heard yet.
   - **Postpone dependents** — A question whose meaning, options, or usefulness depend on another decision still open in the *same* round is not on the frontier. Never list it beside the prerequisite; queue it for a **later** round after step 5 settles that answer. Conditional wording ("if…", "when…") or a branch label that matches unsettled scope (e.g. a bullet scoped to X while "do we include X?" is still open) signals dependence.
   - **Frontier bar:** Ask only when two or more **reasonable** choices remain after locked assumptions and facts — genuine tradeoffs, not confirmation of what already follows. If the ticket names a behavior, repo **precedent** on the same surface already answers it, or investigation leaves one reading clearly best, lock it; do not ask. Hedged ticket copy (“one or two”, “consider”, optional paths) is not a fork by itself when facts and approach point to one answer. Net-new user-visible deliverable not spelled out in the ticket still belongs on the frontier (including “show full history” when the ticket only names status). **Preflight:** drop any question that restates the task or stated approach; drop any draft question whose recommendation is already implied, or that you would settle the same way without user input. Assume sensible defaults for remaining low-stakes details
   - Each frontier question should be answerable and material to moving forward; hold edge cases that can wait
   - Write questions and recommendations in plain language, framed around behavior and tradeoffs rather than code symbols or implementation jargon
   - Before each `Answer:` line, write `Recommendation:` followed by one sentence stating what you would choose and why
   - **Independence gate** — After drafting the round, audit every question against every sibling still in that draft. If any sibling's answer could change whether this question applies, what it means, or which options matter, remove it from this round and queue it for the next. Repeat until the round is **independent** (no cross-question dependencies); only then write it to the interview file.
   - **Empty frontier → no interview document.** If implied decisions and facts settle every requirement and implementation choice, do not create an interview markdown file. Skip to step 7
   - Otherwise write an interview markdown file: create `~/plans` if needed (`mkdir -p ~/plans`), then create `~/plans/<descriptive-name>.md` (standard markdown only — no YAML frontmatter). Use the shape in the Example below: top-level `## Interview`, then `### Locked assumptions` from step 1, then `### Round 1` holding this frontier. Number each question in every round (`1.`, `2.`, …); put `Recommendation:` and `Answer:` as indented sub-bullets under that question.

4. **Enter discussion mode** — When a frontier exists, write the interview file only. Creating it ends the turn: send no chat message at all, not even its location or a summary. The user may answer questions, ask their own clarifying questions, discuss tradeoffs, or request changes to assumptions.
   - Every question and every answer lives in the interview markdown file under `~/plans`
   - Recommendations are yours to write; answers arrive as the user's edits to each `Answer:` line, or as your edits when the user **delegates one answer** (below)
   - **Delegates one answer** — Wording such as "answer for me" or "answer that for me" means fill **exactly one** open `Answer:` in the interview file, not the whole round. Resolve the target from an `@` selection or line in the file, quoted question text, "that question," or the question the chat was just about; if several fit, ask which one. Write only that `Answer:` (drop its `Recommendation:`). Leave every other `Answer:` blank and every other `Recommendation:` in place; do not turn one answer into locked assumptions or batch-adopt recommendations.
   - `AskQuestion` and any other tool that surfaces as a chat prompt are off-limits for this skill
   - **Stop here** until **round closure** (below). Do not run step 5, edit the interview file to finalize answers, or append a later round.
   - **`next` in chat** is advance approval for steps 5 and 6 only. It is not permission to implement or to move on to a later solutionize step.

**Round closure** — Never close a round without the user's explicit advance approval in chat.

- Advance approval is the user message **`next`** after the round exists. Other wording (`continue`, `go ahead`, `please continue`, system reminders, or a new task) is **not** advance approval.
- Until the user sends **`next`**, the round stays open. Blank `Answer:` lines are unanswered, not acceptance of `Recommendation:`. Do not run step 5, adopt recommendations, or describe recommendations as settled decisions in chat.
- After the user sends **`next`**, blank `Answer:` lines adopt the matching `Recommendation:` in the interview file (step 5). That adoption happens only in the file rewrite triggered by **`next`**, never earlier.
- Closing a round means running step 5 (rewrite that round in the interview file) and, if needed, step 6 (append the next round). Do neither before **`next`**.

5. **Review answers and recompute the frontier** — Run this step only after the user's **`next`** since the round under review was written, never on a system reminder or other non-**`next`** message. Re-read the answers and introspect on what they reveal: which questions do they unblock, which gaps do they expose, which assumptions do they settle or change? Gather any new facts they point to within the same fact boundary as step 2.
   - Close out the round under review: for each question, if the user filled `Answer:`, remove its `Recommendation:` line; if they left `Answer:` blank, remove the `Answer:` line and keep `Recommendation:` as the settled decision
   - An ambiguous, contradictory, or incomplete answer becomes a question in the next round rather than a decision you carry forward on your own read of it
   - Each round of answers reshapes the tree: settled decisions push the frontier outward and unblock the questions that depended on them

6. **Ask the next round** — Only after step 5 closes the current round (which requires **`next`** first), write the next `### Round N` block if a frontier remains and repeat steps 4 and 5. When the frontier is empty after closing a round, go to step 7; do not append another round.
   - Draft the next frontier, run the **Independence gate** from step 3, then append with the next index (`### Round 2`, `### Round 3`, and so on); earlier rounds stand as written
   - Round N+1 holds every question postponed from round N because a sibling was still open; recompute the frontier after each close; never put dependents back into the same round

7. **Interview over — ask before implementing** — Stop interview work. In chat, ask whether the user would like you to implement. Wait for explicit approval before you edit application code, tests, config, or assets, or before you treat the handoff as proceed to sketch in a solutionize workflow. **`next` is not implementation approval.** If an interview file exists, do not add anything else to it.

---

## Example

```markdown
## Interview

### Locked assumptions

- Approach focuses on pagination optimization
- Changes apply only to the list view (drill-in view unchanged)
- Uses the existing `status` field for filtering

### Round 1

1. Should filtering state persist when navigating between list and drill-in?
   - Recommendation: Persist filter state in the URL query string so back navigation restores the list view the user left.
   - Answer:

2. Should filtering be available for export if added later?
   - Recommendation: Design the filter API so export can reuse the same query parameters without duplicating logic.
   - Answer:
```

After step 5 closes a round (`next` with the first question answered, the second left blank):

```markdown
### Round 1

1. Should filtering state persist when navigating between list and drill-in?
   - Answer: Yes — persist in the URL query string.

2. Should filtering be available for export if added later?
   - Recommendation: Design the filter API so export can reuse the same query parameters without duplicating logic.

### Round 2

1. Should retry attempts be included in failed row counts?
   - Recommendation: Exclude retries from the failed count so the metric reflects distinct failures, not recovery attempts.
   - Answer:
```
