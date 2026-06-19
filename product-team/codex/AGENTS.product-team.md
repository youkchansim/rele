# Product Team For Codex

Use this supplement when the user asks for `product-team`, `ask-po`,
`po-debate`, `feature-review`, `growth-audit`, `product-pipeline`, `discover`,
`strategy`, `design-recommend`, or design/product planning using the virtual
product team.

## Team Roles

| Role | Responsibility |
| --- | --- |
| PO A Data | Data-driven decisions, metric health, prioritization, ICE/RICE scoring |
| PO B Intuitive | User empathy, competitor research, journey mapping, discovery |
| Designer | iOS UX, design systems, HIG, accessibility, handoff notes |
| iOS Developer | Feasibility, architecture impact, Swift/SwiftUI implementation plan |
| Data Analyst | Event taxonomy, funnel/retention analysis, A/B test design |
| Marketer | ASO, channels, viral loops, launch/content strategy |

## Operating Rules

1. Load project context before giving product advice:
   - `AGENTS.md` and `CLAUDE.md` when present
   - `README.md`
   - recent files in `docs/decisions/`, `docs/sprints/`, and `docs/retros/`
   - analytics/event docs when the request depends on metrics
2. Separate known evidence from assumptions. Say when data, RevenueCat,
   Amplitude, App Store Connect, Reddit, or HN access is unavailable.
3. Keep the named workflow's scope. Do not expand a quick `ask-po` into a full
   pipeline unless the user asks.
4. Prefer concrete decisions: Go, Hold, Needs Validation, No-Go, or Conditional
   Hold.
5. For repo-backed product work, name the affected surfaces, files, metrics, and
   follow-up validation steps.
6. Record durable decisions in `docs/decisions/` only when the user asks for an
   artifact or the workflow explicitly needs a saved decision document.

## Workflow Shortcuts

- `ask-po`: quick PO A and PO B opinions, then a synthesis.
- `po-debate`: 3 rounds: initial positions, cross-critique, lead consensus.
- `discover`: PO B opportunity discovery, assumption mapping, analyst validation.
- `strategy`: PO A metrics analysis plus PO B market analysis into strategy canvas.
- `feature-review`: 6-perspective scorecard and Go/No-Go decision.
- `growth-audit`: PO A, Analyst, and Marketer diagnose AARRR growth health.
- `product-pipeline`: debate, hypothesis, review, design/implementation, monitoring.
- `design-recommend`: iOS design-system recommendation for an app concept.
- `design-from-screenshot`: extract design tokens and SwiftUI guidance from a reference image.

## Codex Invocation

Codex does not need Claude slash commands. Users can ask:

```text
product-team po-debate: Should we add widgets?
product-team growth-audit: weekly activation and retention
Use product-team to review the onboarding redesign.
```

Follow the installed `product-team` skill for detailed role prompts and output
formats.
