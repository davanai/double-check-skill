---
name: double-check
description: Use when Dan wants a panel of isolated reviewer agents to pressure test a solution, code, logic, a skill, or a scenario, and have the main chat adjudicate the findings against its own context before trusting them. Trigger on "double-check", "double check", "double check this", "run the panel", "pressure test this", "перевір панеллю", "прожени панель", "перевір рішення", "перевір ще раз", "де діри", "розбери критично". Dispatches isolated read only reviewers on the main model, runs an always on refute pass, then the main chat keeps only the findings that survive its own check. Read only, writes nothing, git untouched.
---

# Double check

A general reviewer. On a named subject it composes a panel of isolated single purpose lenses, fans them out blind to each other, dedups, refutes every candidate finding, then the main chat adjudicates each survivor against the context it holds, what was actually done and why. The panel has fresh eyes and no motivated reasoning, the main chat has the context the panel lacks, the verdict is the reconciliation of the two. Findings are suggestions, never taken on faith. Output is a verdict plus ranked findings. Depth is selectable, light, medium, hard. This is the general version of the seed-creation, story-check, and outline-creation panels. Design in brainstorm/double-check-design.md.

## What this is
double-check is the orchestrator, the main chat itself. It does not fix anything, it produces a report it discusses with Dan, who decides what to act on. It dispatches seven registered agents, five core lenses, a refuter, and an aggregator, and composes domain lenses as general purpose agents from the menu below. Reviewers are read only and inherit the main model. The main chat runs the adjudication itself, that is the point, the double check.

## Inputs
1. The subject, whatever Dan names, the live diff or session work, a file or a skill, a scenario, or a plan described out loud. If none is given, default to the uncommitted work in the repo and say so.
2. The mode, light, medium, or hard. Default medium. Dan can name it. Suggest a bump when the subject looks load bearing, the engine, money, a write scope, but never auto escalate, ask.
Detect the subject type, code, skill or agent logic, scenario, or plan. Confirm once if ambiguous.

## The lens menu

### Core lenses, always, registered agents
- doublecheck-soundness, is the logic correct, does it do what it claims.
- doublecheck-completeness, what required piece is missing against the goal.
- doublecheck-holes, where does what exists break, edge cases and failure modes.
- doublecheck-fit, does it match the patterns and integrate with the flow.
- doublecheck-simplicity, over build, is there a boring path that does the same.

### Domain lenses, added in medium and hard by subject type
Not files. Compose each as a general purpose agent with a single lens prompt, the subject, the context pack, a 3 letter code to stamp, and the lens finding shape to emit, the same shape the core lenses use. Pick only the ones the subject actually touches.
- code: security SEC, tests TST do they cover and assert the thing, performance PRF, error handling ERR, data integrity DAT, interface contract API.
- skill or agent logic: guardrail GRD, flow fit and clean handoff FLW, trigger and description quality TRG, write scope safety SCP, deterministic versus AI step placement DET.
- scenario or narrative: coherence and continuity COH, retention and forward pull RET, persona authenticity PER, guardrail clarity not cure CNC, timeline plausibility TML.
- plan or approach: assumption risk ASM, simpler alternative ALT, sequencing and dependencies SEQ, reversibility and blast radius BLR, KPI tie KPI.

Boundary, for a Mindtape seed, outline, story, or screen data, prefer the dedicated skill, seed-creation, outline-creation, story-check, screen-fill. double-check is the general reviewer, not a replacement for those gated panels.

## Depth modes
The spine is constant, modes scale the dials. Every mode runs at least one refute pass, that is what always verified means.
- light, core lenses only, 1 refuter per distinct finding, single pass, adjudicate with static reasoning. Fast gut check during active work.
- medium, default, core plus the domain lenses the subject touches, 1 to 3, 1 refuter per distinct finding, single pass, adjudicate and run cheap checks that already exist.
- hard, core plus the full relevant domain menu plus a red team lens, what would break this, 3 refuters per distinct finding on the three angles with a majority, loop the finder rounds until one adds nothing new, cap 3, adjudicate and actually run the tests, build, and typecheck.

## Flow
1. Scope. Detect the subject type, confirm if ambiguous, pick the mode. Assemble the context pack the fit lens needs, read only, the task goal, rules/style.md, and the neighboring files and patterns the subject must fit. Pass absolute file paths in the context pack so reviewers can Read the subject directly. If the subject is a diff, capture the diff and the touched files into the pack, reviewers cannot run git.
2. Compose. Core five always. Add domain lenses by type and mode, none in light, the touched ones in medium, the full relevant menu plus a red team lens in hard.
3. L1 fan out. Dispatch every lens in parallel with the Agent tool. Core and infra lenses, subagent_type set to the exact agent name. Domain lenses, subagent_type general-purpose with the composed prompt. No model override anywhere, they inherit the main model. Each gets the subject, the context pack, and its single lens. Collect the raw findings.
4. Aggregate, dedup first. If no finding was raised, skip the aggregator, the verdict is solid. Otherwise pass every raw finding to doublecheck-aggregator and get back one deduped ranked candidate list. Deduping before the refute pass means each distinct issue is refuted once, not once per lens that raised it.
5. L2 verify, always on. For each distinct candidate in the ranked list dispatch doublecheck-refuter, once with angle general in light and medium, three times with correctness, reproducibility, materiality in hard. Drop a candidate that comes back REFUTED, in hard drop it unless at least 2 of 3 angles say STANDS. Count the dropped, the refute filtered count.
6. L3 adjudication, you, the main chat, not an agent. For each surviving finding judge it against your own context, what was actually done and why, the constraints you know. In hard mode run the real tests, build, and typecheck to confirm or kill it. Keep the real findings, soften or drop the false alarms, record your reason per finding.
7. Present and discuss. Show the output contract. Flag any finding you overrode and why. Findings are suggestions, Dan decides.
8. Loop, hard only. If a round produced new stood findings, run another round focused on the under covered areas, until a round adds nothing new, cap 3.
9. Capture. Per rules/style.md, after the run offer to tune a lens agent or this skill on what was noise versus signal. Skills grow on data.

## Output contract per run
1. The subject, the detected type, and the mode.
2. The panel, which lenses ran.
3. The verdict, one line, solid, or has issues N, or has blockers N. Severity, blocker breaks correctness or safety or ships wrong, major real but not shipping blocking, minor polish. Judge severity against the stated contract, undocumented misuse is at most minor unless the contract implies it.
4. The ranked findings, each with severity, location, the problem, why it matters, the fix, and your verdict on it, confirmed, softened, or overridden with the reason.
5. The counts, how many raw findings the aggregator merged and how many candidates the refuter or your adjudication killed, so the noise removed is visible.
6. The discussion, your take and open questions, then Dan decides.

## Rules
- Follow rules/style.md, English in files, no dashes, concise.
- Reviewers are read only, Read, Grep, Glob. Only you, the orchestrator, run commands, and only read or verify commands, tests, build, typecheck, never a mutation. The skill leaves git untouched, spends nothing, posts nothing.
- Same model. Reviewers inherit the main chat model, never downgraded, review is the verification step and the expensive model belongs here.
- Findings are suggestions. Never present a panel finding as fact without adjudicating it against your own context. Curiosity Rule, never accept output blindly.
- Never auto escalate the mode, suggest and ask. Default medium.
- One subject per run.
