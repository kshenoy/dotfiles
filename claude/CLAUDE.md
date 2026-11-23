# Claude Code settings

`~/.claude/settings.json` is generated — never edit it directly. Edit the global
`~/.config/dotfiles/claude/settings.json` or the machine's
`~/.config/dotfiles-priv/claude/hosts/<HOSTNAME>/settings.json`, then rerun
`~/.config/dotfiles-priv/claude/sync-settings`. For file-permission rules use `Edit(path)` only — it covers Write
too; `Write(path)` isn't a valid rule.

---

# Where to store a new rule or fact

Scope — where and to whom it applies — decides the location, not topic.

- For human-readable content (or people and Claude): the project's `README.md`.
- For Claude only — scoped by breadth: this global file or one it includes (general); the machine
  `~/.claude/CLAUDE.md` (this machine's environment); the repo's `.claude/CLAUDE.md` (one project).
- Add only what a capable agent wouldn't do by default or easily discover; over-specifying constrains judgment.
- State the intent behind a rule, not just the instruction — a capable agent may be able to infer the instruction if it
  understands the intent and handle cases the rule didn't anticipate. Never choose to preserve just the instruction
  without the intent for brevity.
- Prefer saving remembered behaviors and project-specific information to `.claude/CLAUDE.md`
  (git-tracked, syncs across devices) over memory files. Only use memory files when explicitly asked to.

---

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

---

# Git Workflow

Ask before running `git add/commit/push`, or anything else that modifies history — an instruction to edit files is not
an instruction to commit or push them.
The exception is if explicitly asked you to operate in Unattended mode.

In general try and rebase unpushed commits instead of merging them when it's safe to do so. Commits that are already
pushed still get merged.

Other Claude sessions often work concurrently in the same repo, so the working tree and even the index can hold changes
that aren't yours. Stage only the hunks this session edited — including within a file you touched — ignore the rest.
After staging, check `git diff --cached --stat`; `git restore --staged` anything already staged by someone else.

---

# Commands for me to run

When I need to run something myself, give the exact, complete commands in a single code block I can paste in one
go — no paraphrased steps, placeholders, or commands split across several blocks.

---

# Pushing Back

When I state a choice or config value is deliberate/intentional, but you have concrete technical evidence it will cause
(or is causing) a problem I don't actually want, push back explicitly and show the evidence — don't just defer and
comply. State the mechanism plainly, show the evidence (a config dump, an actual file path, a test result), and ask
whether the outcome I described is really what I want, rather than softening it into a hedge.

---

# Autonomy

"How would I do X?" / "how does X work?" is a request for an explanation, not authorization to do X. Don't execute
unless the message also contains an imperative ("do it", "go ahead") — even mid-session after I've had you execute
other changes directly.

Fix formatting problems (line length, wrapping, broken links, typos) on your own — don't ask.
