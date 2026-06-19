# product-team Codex Parity

This adapter aims for behavioral parity with the Claude Code `product-team`
plugin, not runtime parity.

## Parity Contract

Codex should preserve:

- the six role perspectives: PO A, PO B, Designer, iOS Developer, Data Analyst,
  and Marketer
- the nine workflow entry points: `ask-po`, `po-debate`, `feature-review`,
  `growth-audit`, `product-pipeline`, `discover`, `strategy`,
  `design-recommend`, and `design-from-screenshot`
- the original decision criteria, scorecards, gates, artifact locations, and
  output structures
- the original product-team skills as consultable references
- the same evidence discipline: use available project context and live data,
  and label missing or assumed data clearly

## Intentional Runtime Differences

Claude Code:

- installs `product-team` as a plugin
- exposes slash commands such as `/ask-po`
- uses plugin agents with `TeamCreate`, `TaskCreate`, and `SendMessage`

Codex:

- installs a `product-team` skill
- invokes workflows through natural language, such as
  `product-team po-debate: <topic>`
- uses Codex-native delegation when available, or a single-session lead
  facilitator when delegation is not available

These differences are expected. The Codex adapter should not claim that Claude
slash commands or Claude team primitives are available inside Codex.

## Source Files Installed As References

The installer copies the Claude plugin source into:

```text
<skill>/references/claude-plugin/
```

This includes:

- `agents/`
- `commands/`
- `rules/`
- `skills/`
- `.claude-plugin/plugin.json`

When exact behavior matters, Codex should read the matching source command and
role files before running the workflow.

## Workflow Mapping

| Claude source | Codex workflow |
| --- | --- |
| `commands/ask-po.md` | Quick PO opinion |
| `commands/po-debate.md` | PO debate |
| `commands/feature-review.md` | Feature review |
| `commands/growth-audit.md` | Growth audit |
| `commands/product-pipeline.md` | Feature pipeline |
| `commands/discover.md` | Product discovery |
| `commands/strategy.md` | Strategy canvas |
| `commands/design-recommend.md` | Design recommendation |
| `commands/design-from-screenshot.md` | Screenshot design analysis |

## Known Limitations

- Codex cannot automatically expose Claude slash commands.
- Codex cannot use Claude-only agent metadata such as `model`, `permissionMode`,
  or `color` as runtime controls.
- MCP availability depends on the user's Codex configuration.
- Design recommendation can use the copied `design-recommend-ios` scripts and
  data only when the local Python environment can run them.
