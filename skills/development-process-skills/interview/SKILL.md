---
name: interview
description: Invoke only when interview is mentioned by name. Locks assumptions and asks frontier questions in rounds until all open decisions are settled.
metadata:
  author: jasonharmon
---

1. **Responsibility gate** - Run before any codebase search under this skill. Use the user's request and, when work is ticket-driven, that issue's title and description only.
   - **Resolve the Linear issue** when ticket-driven and no issue is loaded yet:
     - Given in the user's message (identifier like `SUR-123`, Linear URL, or short search phrase): load via Linear MCP (`get_issue`); if ambiguous, search Linear once and ask only if search is not useful.
     - Not given: read the current git branch (`git branch --show-current`), find the matching Linear issue, and load it; if none matches, ask which ticket they mean.
   - Judge whether scope has more than one deliverable a reviewer would reasonably ship as separate PRs (for example read-only visibility vs a new write path, API vs dashboard, docs vs product code). For a single responsibility, continue silently to step 2.
   - For multiple responsibilities, stop in chat. Open with "Before we continue, I'm noticing multiple responsibilities in scope:", list them as numbered one-line plain-language items, and ask: "Are you sure you want to address all of these at once (say `yes`), or do you want me to break them out into separate tickets (say `separate`)?" Wait for `yes` or `separate`; treat anything else as discussion.
   - **`yes`:** Continue with full scope and record that scope stays combined under locked assumptions in step 2.
   - **`separate`:** State that you will create separate tickets and start with the first responsibility. Create a Linear sub-issue per responsibility (`parentId` = parent issue): copy project and milestone from the parent; assign `me`; keep parent team labels and add an appropriate type label per slice (`feature`, `bug`, `improvement`, `chore`, `documentation`, ...); put every sub-issue except the first in Todo; keep the first sub-issue in the parent's workflow state when the parent was already started. Restate only what the parent ticket and interview locked for each slice in its acceptance criteria - do not copy inferred plan bullets. Comment on the parent that work was split into the sub-issues, check out the first sub-issue's `gitBranchName`, and continue to step 2 scoped to that responsibility only.

2. **Draft locked assumptions** - Extract assumptions from the approach, research, investigation, and chat history. Start with the primary approach, then add key constraints, scope boundaries, and decisions already made.
   - Write one short phrase or sentence per bullet.
   - **Ticket fidelity:** Restate or split only what the ticket and the user's explicit chat require. Do not add net-new product behavior (extra UI, extra surfaced data, new endpoints) from codebase affordances, competitor shape, or problem-statement wording alone.
   - Lock **implied decisions** and obvious corollaries (one reasonable reading with no real fork) without asking the user to confirm them.
   - **Stated approach:** When the user already chose an approach in this conversation ("adopt that", "let's do X", "switch to Y"), lock it with its obvious scope unless they hedged ("only some areas", "consider", "optional").
   - Keep speculative **enhancements** off locked assumptions until the user asks. Same-surface **precedent** (how sibling features format errors, authorize, or scope inputs) is not an enhancement - lock it in step 3.
   - Hold the list in memory; write nothing to disk until step 4 establishes a frontier.

3. **Gather facts** - Facts are your job, never the user's. Settle every part of the open decisions that the environment can answer within the **fact boundary**:
   - User-provided context: the current message, attachments, URLs the user sent, and chat history in this conversation.
   - The immediate repo: source, tests, docs, and plan files the user attached or named in this conversation.
   - External sources and tools: web search, public docs, and read-only checks you can run yourself.
   - Do not read local paths outside the immediate repo (other plan files, other repos, `~/plans`) unless the user explicitly points you there. Subagents and codebase search stay inside this boundary.
   - Put only decisions to the user. Identify gaps that change what the ticket delivers or what the user sees; follow prevailing repo pattern and lock placement-only choices (which module owns a check, thin wrapper vs fat controller).

4. **Compute the first frontier and write the interview file** - Open decisions form a tree. The **frontier** is every open decision whose prerequisites are already settled.
   - **Postpone dependents:** Exclude any question whose meaning, options, or usefulness depend on another open question in the same round (conditional wording like "if..." / "when..." or scope-dependent branches). Queue it for a later round.
   - **Frontier bar:** Ask only when two or more reasonable choices remain after locked assumptions and facts - genuine tradeoffs, not confirmation of what already follows. Lock behaviors named by the ticket, answered by same-surface repo precedent, or with one clearly best reading. Hedged ticket wording ("one or two", "consider", optional paths) is not a fork when facts and approach point to one answer. Keep net-new user-visible deliverables not spelled out in the ticket on the frontier. Assume sensible defaults for low-stakes details.
   - **Preflight:** Drop any draft question that restates the task or stated approach, whose recommendation is already implied, or that you would settle the same way without user input.
   - Write questions and recommendations in plain language framed around behavior and tradeoffs, not code symbols or implementation jargon. Hold edge cases that can wait.
   - **Independence gate:** Audit every question against every sibling in the draft round. Remove any question whose applicability, meaning, or options could change based on a sibling's answer, and queue it for a later round. Repeat until the round is independent.
   - **Empty frontier:** Zero questions is a complete interview when locked assumptions and facts leave no real fork. Skip creating an interview file and go straight to step 7.
   - Otherwise create `~/plans/<descriptive-name>.md` (`mkdir -p ~/plans` if needed, standard markdown with no YAML frontmatter) matching the Example below: `## Interview`, `### Locked assumptions` from step 2, and `### Round 1` with numbered questions (`1.`, `2.`, ...) and one indented `- Recommendation:` sub-bullet under each question (one sentence stating what you would choose and why).

5. **Discussion mode** - Writing a new round to the interview file ends the turn: send no chat message at all, not even the file path or a summary. `AskQuestion` and other chat-prompt tools are off-limits.
   - **Clarifying questions and discussion:** Answer the user's questions about the round, recommendations, or tradeoffs in chat. Update `### Locked assumptions` if they request changes to existing assumptions.
   - **User answers:** When the user answers one or more questions (different from or matching the recommendation, or delegating one question with wording like "answer that for me"), remove each answered question and its `Recommendation:` sub-bullet from the current round in the interview file and record the settled answer as a concise bullet under `### Locked assumptions`. Leave all other open questions in the round untouched. If no questions remain in the round, remove the empty round heading too.
   - **Delegated single answer:** Resolve the target from an `@` selection, line reference, quoted text, or the question just discussed; if several fit, ask which one. Lock only that question.
   - **Round closure:** Only the explicit user message **`next`** closes the current round and triggers step 6. Other wording (`continue`, `go ahead`, `please continue`, system reminders, or a new task) is not advance approval. Until **`next`**, unanswered questions remain open - do not adopt their recommendations, describe them as settled, or generate the next round.

6. **Close the round and recompute the frontier** - Run only after the user sends **`next`**.
   - Remove the current `### Round N` section (every remaining question and its `Recommendation:` sub-bullet) from the interview file.
   - Record each remaining question's `Recommendation:` as its settled answer under `### Locked assumptions` (one concise bullet per answer).
   - Review all answers locked from this round (both individual answers recorded during step 5 and recommendations adopted on **`next`**). Gather any new facts they point to within the step 3 fact boundary and identify newly unblocked questions, exposed gaps, or changed assumptions.
   - Turn any ambiguous, contradictory, or incomplete answer into a question for the next round instead of locking it on your own reading.
   - If a frontier remains: run the **Frontier bar**, **Preflight**, and **Independence gate** from step 4, write `### Round N+1` below `### Locked assumptions`, and return to step 5.
   - If the frontier is empty: do not add a round section. Only `## Interview` and `### Locked assumptions` remain in the file, holding all original assumptions plus all settled answers from every round. Proceed to step 7.

7. **Interview over - ask before implementing** - Stop interview work and make no further edits to the interview file. Ask in chat whether the user would like you to implement. Wait for explicit approval before editing application code, tests, config, or assets (`next` is not implementation approval).

---

## Example

Initial file (after step 4 writes Round 1):

```markdown
## Interview

### Locked assumptions

- Approach focuses on pagination optimization
- Changes apply only to the list view (drill-in view unchanged)
- Uses the existing `status` field for filtering

### Round 1

1. Should filtering state persist when navigating between list and drill-in?
   - Recommendation: Persist filter state in the URL query string so back navigation restores the list view the user left.

2. Should filtering be available for export if added later?
   - Recommendation: Design the filter API so export can reuse the same query parameters without duplicating logic.
```

After the user answers question 1 differently during step 5 ("Store filter state in session storage instead of the URL"):

```markdown
## Interview

### Locked assumptions

- Approach focuses on pagination optimization
- Changes apply only to the list view (drill-in view unchanged)
- Uses the existing `status` field for filtering
- Persist filter state in session storage rather than the URL query string

### Round 1

1. Should filtering be available for export if added later?
   - Recommendation: Design the filter API so export can reuse the same query parameters without duplicating logic.
```

After the user sends `next` (step 6 removes Round 1, locks remaining recommendations, and writes Round 2):

```markdown
## Interview

### Locked assumptions

- Approach focuses on pagination optimization
- Changes apply only to the list view (drill-in view unchanged)
- Uses the existing `status` field for filtering
- Persist filter state in session storage rather than the URL query string
- Design the filter API so export can reuse the same query parameters

### Round 2

1. Should session-stored filters reset when the user switches accounts?
   - Recommendation: Clear stored filters on account switch so a filter value from one account never hides rows in another.
```

At the end of the interview (after `next` with no frontier remaining):

```markdown
## Interview

### Locked assumptions

- Approach focuses on pagination optimization
- Changes apply only to the list view (drill-in view unchanged)
- Uses the existing `status` field for filtering
- Persist filter state in session storage rather than the URL query string
- Design the filter API so export can reuse the same query parameters
- Clear stored filters on account switch
```
