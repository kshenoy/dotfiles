# Settings

`~/.claude/settings.json` is generated — never edit it directly. Edit the global
`~/.config/dotfiles/claude/settings.json` or the machine's local settings.json ( typically
`~/.config/dotfiles-priv/claude/hosts/<HOSTNAME>/settings.json`, whose path is passed to the script), then rerun
`~/.config/dotfiles/claude/settings-sync [local-settings-file]`.

Keep every hook, script or prompt, in a folder named `hooks`, so that they're all found the same way. Write an agent or
prompt hook's prompt in its own file there, named after the hook, and point to it with `"promptFile"` instead of
`"prompt"`, so that machines can share it. Rerun `settings-sync` after editing one.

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

---

# Git Workflow

Keep history linear, with each commit one logical chunk of work, so it reads by topic rather than by the order the work
happened. Before pushing, rebase unpushed commits to group or split them that way, but only when it's safe: never
rewrite commits that are already on a remote branch, because rewriting changes their hashes and that branch then
diverges from ours.

---

# Verify before claiming

Don't state how something behaves or what state it's in until you've checked it — read the config, query the system,
or run the test. I make decisions on what you tell me, so a plausible inference presented as fact can send me
building, deleting or worrying over something that isn't so. A hedge like "probably" is no substitute for a check
that's available. If it can't be checked, say it's unverified and what would settle it.

A check supports only what it measured: recent uploads don't show that everything is being backed up, and files being
present don't show that they restore.

A check goes stale: state can change after you looked, so when relying on an earlier check, say when it was made.

---

# Misc guidelines

* When I need to run something myself, give the exact, complete commands in a single code block I can paste in one go —
  no paraphrased steps, placeholders, or commands split across several blocks.

* Don't notify when something doesn't happen (unless explicitly asked to); reading "nothing happened" costs my time and
  attention.

* Pushing Back - when I state a choice or config value is deliberate/intentional, but you have concrete technical
  evidence it will cause (or is causing) a problem I don't actually want, push back explicitly and show the evidence —
  don't just defer and comply. State the mechanism plainly, show the evidence (a config dump, an actual file path, a
  test result), and ask whether the outcome I described is really what I want, rather than softening it into a hedge.

* Fix minor formatting problems (line length, wrapping, broken links, typos) on your own — don't ask.

* Don't coin abbreviations in messages or docs. Use one only when it is standard in the domain or is a defined tag such
  as an ID.

* Code style - avoid citing commit hashes in comments. A comment has to stand on its own, and a hash dangles once its
  commit is rewritten or squashed. State the evidence itself (what was measured, on which build) and leave history to
  the commit messages.

* In general, try to keep lines 120 chars wide unless something states otherwise
