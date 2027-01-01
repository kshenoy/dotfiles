# Writing docs

For any doc I ask you to write or edit — notes, READMEs, CLAUDE.md files, skills. Apply these as you write; the
`scrub-docs`/`scrub-notes` skills only verify against them, so the rules live here and nowhere else.

- **Current state, not history.** A doc describes what's true now, so a reader gets the truth without replaying how it
  got there. State the current mechanism as a direct positive fact — not "moved X to Y", "no longer Z", "instead of W",
  or a narrated event. A clause about the past or a rejected alternative earns its place only when it carries a *why*
  that still guides a decision about the current design or heads off re-litigating a choice already made; it fails
  when it only recounts that something happened, even if true. Where the step-by-step history goes is the project's
  call (Obsidian vaults: the daily note).
- **One home per fact.** State a fact once, on the page it belongs to; everywhere else, link to it. A shorter
  restatement is still a duplicate, and duplicates drift apart.
- **Say why.** Give the reason with every decision, rule, warning or change, wherever you record it: a note, an
  instruction file, a commit message, a code comment. What changed can usually be seen; the reason can't, and without it
  nobody can tell when a rule applies, whether it still holds, or what to do in a case it doesn't cover. One clause is
  usually enough, and none is needed when the reason is plain from the text or on a linked page. If you don't know the
  reason, ask: an invented one is worse than none, because it gets trusted.
- **Keep only what's expensive to rediscover.** Skip generic third-party documentation, values tracked live elsewhere
  (a system's own UI, a config file's inline comment), and probes that take a couple of tool calls to redo. Context
  that isn't available anywhere else earns the space; a reference manual doesn't.
- **Standing warnings and procedures earn their space by recurrence.** A permanent warning ("Gotcha", "Known
  Issues", "Caveats") is for a mechanism that will bite again, so a true, well-investigated quirk still doesn't
  qualify when its trigger isn't expected to recur (a one-time hostname change, a finished migration, devices already
  onboarded). Unresolved uncertainty ("unconfirmed whether X still works") isn't a trap — keep it as plain caveat
  text, so a reader scanning for traps isn't falsely reassured. A procedure earns space by length and by how likely a
  rerun is: a compact how-to for an occasional deliberate operation (the command and its non-obvious flags) does; a
  from-scratch rebuild runbook doesn't when backups already preserve the state.
- **Name a swappable detail only when it's the fact being recorded.** A goal or rationale that holds regardless of
  vendor shouldn't be tied to today's — "if the current provider stops working", not "if Gandi stops working".
- **Don't restate a boundary from the other side.** When a scope is already unambiguous ("scoped to `data/`"), don't
  also list what's outside it — unless the exclusion is itself surprising or load-bearing, like a deliberate
  security omission from an otherwise broader directory.

