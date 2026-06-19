# Codex Adapter for product-team

This folder lets Codex use the same product-team concepts that the Claude Code
plugin exposes through slash commands.

The Claude plugin still remains the source product package. This adapter adds a
Codex skill and a small installation script so Codex can run the same workflows
from natural-language requests such as:

```text
Use product-team to run ask-po on "improve onboarding".
Use product-team to run a po-debate on "should we add widgets?"
Use product-team to run a growth-audit for the last 7 days.
```

## What Gets Installed

Project install:

```text
<target-project>/.agents/skills/product-team/SKILL.md
<target-project>/.agents/skills/product-team/references/claude-plugin/
<target-project>/.codex/AGENTS.product-team.md
```

Global install:

```text
~/.codex/skills/product-team/SKILL.md
~/.codex/skills/product-team/references/claude-plugin/
~/.codex/AGENTS.product-team.md
```

The skill is the active Codex entry point. The AGENTS supplement is a reusable
project instruction file that teams may paste into their main `AGENTS.md` or
reference from their own project conventions. The `references/claude-plugin/`
folder copies the original Claude plugin agents, commands, rules, and skills so
Codex can consult the source workflow when exact parity matters.

## Install

From the root of this repository:

```bash
# Install into the current project
./product-team/codex/install.sh /path/to/your/project

# Or install globally for future Codex sessions
./product-team/codex/install.sh --global
```

After installing, restart the Codex session so the skill list is refreshed.
If your Codex setup does not load project-local `.agents/skills`, install with
`--global` instead.

## Usage In Codex

Codex does not execute Claude Code slash commands directly. Use natural language
that names the workflow:

```text
product-team ask-po: Should we add a first-run checklist?
product-team po-debate: Should we move the paywall earlier?
product-team discover: Why do users fail to reach the first aha moment?
product-team feature-review: Lock screen memo templates
product-team growth-audit: weekly activation and retention
product-team product-pipeline: AI schedule suggestions
```

## Workflow Mapping

| Claude command | Codex request |
| --- | --- |
| `/ask-po` | `product-team ask-po: <topic>` |
| `/po-debate` | `product-team po-debate: <topic>` |
| `/feature-review` | `product-team feature-review: <feature>` |
| `/growth-audit` | `product-team growth-audit: <focus>` |
| `/product-pipeline` | `product-team product-pipeline: <feature>` |
| `/discover` | `product-team discover: <topic>` |
| `/strategy` | `product-team strategy: <topic>` |
| `/design-recommend` | `product-team design-recommend: <concept>` |
| `/design-from-screenshot` | `product-team design-from-screenshot: <image/context>` |

## Differences From Claude Code

- Claude Code can install this as a plugin and expose slash commands.
- Codex uses a skill-driven workflow. The same roles and outputs are preserved,
  but commands are invoked through natural language.
- Claude-specific primitives such as `TeamCreate`, `SendMessage`, and
  `TaskCreate` are not required. If Codex multi-agent tools are available, the
  skill may delegate independent role work; otherwise the lead agent facilitates
  the roles in one session.

See [PARITY.md](./PARITY.md) for the exact parity contract and intentional
runtime differences.
