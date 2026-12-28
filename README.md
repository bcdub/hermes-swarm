# Hermes researcher swarm

A Hermes port of [joshp123's `deepseek-swarm`](https://github.com/joshp123/jjpstack/tree/main/skills/deepseek-swarm) skill, with the six sibling skills it links to so the relative links resolve. The pattern: when knowing how others have solved a problem could change the approach, run many read-only researchers in parallel, synthesise what they found against the original sources, and only then try the smallest experiment.

In Hermes the T3 Code delegate calls are replaced by `delegate_task` batches and its `list` / `steer` / `continue` / `stop` actions. Researchers write their full reports to scratch files and return a short summary, because the parent context is usually much smaller than the sum of the reports.

## Install

```sh
git clone https://github.com/bcdub/hermes-swarm.git
cd hermes-swarm
./install.sh            # default profile: ~/.hermes/skills/swarm/
./install.sh worker     # another profile: ~/.hermes/profiles/worker/skills/swarm/
```

Or copy by hand:

```sh
cp -R skills/swarm ~/.hermes/skills/
```

Keep the seven skills together in one `swarm/` category; `deepseek-swarm` refers to its siblings as `../<name>/SKILL.md`. New skills are visible from the next session (`hermes skills list | grep -i swarm`, or open `deepseek-swarm`).

## Settings

Raise the delegation limits in `~/.hermes/config.yaml` (or per profile):

```sh
hermes config set delegation.max_concurrent_children 20
hermes config set delegation.child_timeout_seconds 600
hermes config set delegation.oneshot_max_children 20
```

- `max_concurrent_children` caps one `delegate_task` batch. With a single local model endpoint, start with 6–8 concurrent children and raise it once the server keeps up.
- `child_timeout_seconds` allows a researcher to finish a long report.
- `oneshot_max_children` applies to non-interactive runs such as cron jobs.

By default every child runs `delegation.model`; nothing here requires a DeepSeek key. If you switch the delegation backend to `model_map`, the `fast` / `standard` / `deep` routes and the per-task `option` field are described in `picking-models`.

## Use

1. Read `deepseek-swarm/SKILL.md` and `deepseek-swarm/running-the-swarm.md` before launching.
2. Call `delegate_task(tasks=[{goal, context, group}, ...])` with the user's words verbatim, file paths and session IDs in each `context` — children do not see the caller's conversation.
3. Control with `delegate_task(action="list" | "steer" | "continue" | "stop", subagent_id=..., message=...)`.
4. Synthesise from the researchers' report files against the original sources, preserve dissent, then run the smallest experiment that separates the strongest approaches.

## What is here

| Skill | Role |
| --- | --- |
| `deepseek-swarm` | The pattern: launch, raw pointers, synthesis first, then the smallest experiment |
| `better` | Make work deeper rather than bigger |
| `search-smuggling` | Research from primary sources before delegating |
| `picking-models` | Choose model and effort for delegates |
| `prompting-models` | Instructions current models follow well |
| `raw-steering` | Recover the user's own words from session transcripts |
| `working-with-other-agents` | Keep intent intact across handoffs |

Each skill also carries its upstream `SOURCES.md` and `agents/openai.yaml`; `raw-steering` includes its `references/` and `scripts/`.

## Changes from upstream

The upstream text is written for T3 Code, DeepSeek models and Pi. The port keeps the structure and wording and edits only the harness-specific parts:

- `deepseek-swarm/SKILL.md`: Hermes description; Pi's 50 KB return limit replaced with the scratch-report guidance; a **Running it in Hermes** section added (`delegate_task` batch, steer and continue, config knobs, local-model concurrency advice).
- `deepseek-swarm/running-the-swarm.md`: `delegate_task` replaces `orchestrator_capabilities` and T3 delegate calls; children are described as seeing only their `context`; `t3_thread_send` becomes `delegate_task(action="steer")` or `action="continue"`; synthesis reads report files.
- `working-with-other-agents/SKILL.md`: intent is traced with `session_search`; `delegate_task(action="continue")` replaces `t3_thread_send`.
- `picking-models/SKILL.md`: Hermes delegation routes (`model_map` backend, `option` field) replace T3 target options.
- `raw-steering/SKILL.md`: Hermes sessions are searched with `session_search`; the upstream scripts still read Claude, Codex, T3 and Grok stores.

The rest of the text, sources and scripts are upstream. To compare or re-apply the edits, diff `skills/swarm` against `joshp123/jjpstack`'s `skills/` tree.

## Attribution and licence

Upstream: [joshp123/jjpstack](https://github.com/joshp123/jjpstack), MIT licence, Copyright (c) 2026 joshp123. The pattern comes from Dax ([original post](https://x.com/thdxr/status/2133102107255242938)) and Rhys Sullivan, with Kit Langton's synthesis-and-experiment variation; `SOURCES.md` in each skill links the posts. This port keeps the same MIT licence (see `LICENSE`).
