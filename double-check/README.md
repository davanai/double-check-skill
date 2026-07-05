# double-check

A Claude Code skill: a panel of isolated read only reviewer agents that pressure test a
solution, code, logic, a skill, or a scenario. It fans out single purpose lenses blind to each
other, dedups, refutes every candidate finding, then the main chat adjudicates each survivor
against the context it holds before you trust it. Findings are suggestions, never taken on faith.
Read only, writes nothing, leaves git untouched.

## What is inside

- `SKILL.md` — the skill, the orchestrator run by the main chat.
- `agents/doublecheck-*.md` — seven registered reviewer agents: five core lenses (soundness,
  completeness, holes, fit, simplicity), a refuter, and an aggregator.

## Install (the easy way)

1. Unzip this folder anywhere.
2. Run the installer:
   ```bash
   bash double-check/install.sh
   ```
3. Restart Claude Code.

## Install (manual)

Copy the skill and the agents into place:
```
~/.claude/skills/double-check/SKILL.md
~/.claude/agents/doublecheck-*.md
```
The skill folder must be named `double-check` and the file must be `SKILL.md`. The seven agent
files must sit directly in `~/.claude/agents/`, the skill dispatches them by name.

## Use

```
/double-check <subject>
```
or say "double check this", "run the panel", "pressure test this", "перевір панеллю".

Depth is selectable: light (fast gut check), medium (default), hard (full menu, red team lens,
3 refuters per finding, runs the real tests and build). The skill defaults the subject to the
uncommitted work in the repo if you name none.
