---
name: sketch
description: Invoke only when sketch is mentioned by name. Phased implementation-ready sketch with objectives and symbol-level bullets.
metadata:
  author: jasonharmon
---

Do not modify application code, tests, configuration, or project assets while this skill governs the turn. This is strictly an investigatory, introspective, and discussion-oriented workflow.

## Output format

Create a **new** plan file at `~/.cursor/plans/<name>.plan.md`. Choose any descriptive filename; it must end with `.plan.md`.

The file must include todos, using Cursor's plan frontmatter format:

```yaml
---
todos:
  - id: phase-1-<slug>
    content: Phase 1 - <Title>
    status: pending
  - id: phase-2-<slug>
    content: Phase 2 - <Title>
    status: pending
---
```

- Add one todo per sketch phase, in order.
- Each todo's `content` is the full `### Phase N - …` heading for that phase (for example `Phase 1 - Outcome param and list filtering`).
- Each todo's `id` is a stable kebab-case slug derived from the phase title (for example `phase-1-outcome-param-and-list-filtering`).
- Set each todo's `status` to `pending` when the sketch is first written.

Put this skill's phased output in the file body as the `## Sketch` section.

## Sketch content

**Output of this step:** an implementation-ready sketch using **ordered phases** for the chosen approach.

Do not restate or recap the interview step content in this section. No summary of locked assumptions, answered questions, or decision history.

Write only the phased implementation sketch.

Sketch only changes that are required to deliver the chosen approach as settled in the interview step. Do not add phases or bullets for speculative defaults, defensive patterns, or "just in case" hardening unless the partner explicitly locked that work in the interview step.

To reiterate: prefer the simplest code path that matches how the feature is actually used. Do not add extra guards, normalization, retries, fallbacks, or compatibility shims for hypothetical callers or edge cases the product does not care about.

**Phase ordering:** Phases are executed **in order**. Nothing in an earlier phase may depend on work described only in a **later** phase.

- Earlier phases only introduce foundations later phases consume (persistence, data models, services, APIs, background jobs, etc.).
- Later phases must not assume symbols, data, or behavior that earlier phases have not already established.
- Cross-phase references read forward in time only (Phase 2 may build on Phase 1; Phase 1 must not assume Phase 3 exists).
- **No tests:** do not include test files, test cases, test-only work, or test phases anywhere in the sketch.

**Default layering (bottom-up):** unless the chosen approach deliberately does otherwise, stack phases in this order:

1. Infrastructure and persistence (schema changes, API layer, config, job queues, external integrations)
2. Data / domain models
3. Business logic and domain services
4. Presentation and API boundary (routes, handlers, templates)

If the natural breakdown would violate ordering, **reshape phases** so dependencies flow downward—do not leave forward references.

Per phase, include only:

### Phase 1 - <Title>
**Objective:** exactly one sentence.
- [Module.Or.Symbol](relative/path/to/source-file)
  - **existingSymbol** (existing symbol — use its real name)
    - One nested bullet per distinct logical point (ordering, data read, branch, side effect, callee).
    - Another point on its own line; do not chain many clauses in one dash.
  - **SyncBatchJob** (new symbol — use the concrete name you propose)
    - Same pattern: scan-friendly vertical list, not a wall of prose.

Then continue in order as `Phase 2`, `Phase 3`, and so on.

**Bullet hierarchy (step 4):** After the file link, each **symbol or named area** (for example **run**, **sendNotification**, **job queues**) gets its own sub-bullet. Under that, use **one further indentation level** so **each new logical point** is its own line: inputs, related data to load, branch condition, transaction boundary, background-job scheduling, cleanup, retry vs terminal failure, and so on. Avoid semicolon chains and single paragraphs that bundle unrelated beats—if you would separate ideas with "then" or "otherwise" in speech, they belong on separate nested bullets.

Do not write vague bullets like "update logic" or "wire this up". Every bullet must name the exact symbol or code area being changed. For an existing function, method, or module attribute, use its actual name (for example **formatPayload**). For a new symbol, job, schema change, or file, use the concrete name you are proposing (for example **imports.syncBatch** or **signedAssetUrl**) — never generic placeholders like **new_function_name** or **updated_function_name**.

Prefer file-scoped bullets. When one logical change spans multiple files, use one cross-file bullet that names all affected files, and avoid repeating that same change in separate per-file bullets unless a file has a unique nuance.

In phase implementation bullets, avoid optionality phrasing (for example: "or", "either", "if you want", "could", "optionally", "or equivalent", "may", "might"). Pick one path per bullet.

## Example

```markdown
## Sketch

### Phase 1 - Status filter on paginated list
**Objective:** Add URL-backed status-category filtering to the paginated list view.
- [ItemListPage](src/pages/items/list.txt)
  - **useListFilters**
    - Read `statusCategory` from the URL query string.
    - Normalize unknown values to the default category.
    - Keep existing search params unchanged.
  - **fetchPaginatedItems**
    - Map `statusCategory` (`all`, `success`, `failed`) to query filters on `status`.
    - Apply that mapping before the paginated request runs.
- [ItemListFilters](src/pages/items/list-filters.txt)
  - **FilterBar**
    - Add a dropdown for `statusCategory` in the header actions.
    - Update links so pagination and search keep the selected value.
```
