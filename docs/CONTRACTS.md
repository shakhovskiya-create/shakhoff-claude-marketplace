# Marketplace Contracts

Канонические JSON-schemas для inter-plugin обмена. Любой плагин маркетплейса
должен emit/consume artefacts через эти schemas, либо явно declined.

Все schemas — `schemas/*.json`. Validate через `scripts/validate-marketplace.sh`.

## Artifacts overview

| Artifact | Schema | Producer | Consumer | Disk path convention |
|----------|--------|----------|----------|----------------------|
| Marketplace manifest | `marketplace.schema.json` | repo root | Claude Code harness | `.claude-plugin/marketplace.json` |
| Plugin manifest      | `plugin.schema.json`      | each plugin | Claude Code harness | `plugins/<name>/.claude-plugin/plugin.json` |
| Plugin hooks         | `plugin-hooks.schema.json`| each plugin | Claude Code harness | `plugins/<name>/hooks/hooks.json` |
| PRD                  | `prd.schema.json`         | solo-sdlc:prd-writer | system-architect, ai-scrum:plan-importer | `docs/specs/<feature>/prd.json` (`.md` mirror with frontmatter) |
| Plan                 | `plan.schema.json`        | solo-sdlc:sprint-planning, superpowers:writing-plans | ai-scrum:plan-importer | `docs/sprints/<feature>/plan.json` |
| Sprint task          | `sprint-task.schema.json` | ai-scrum:task-decomposer | sprint-executor, dor-validator, dod-validator, tracker MCP | `.sprints/active/tasks/<id>.json` |
| Verification report  | `verification-report.schema.json` | solo-sdlc:verify | ai-scrum:dod-validator, code-reviewer, CI | `docs/verification/<task>/<ts>.json` |
| Audit finding        | `audit-finding.schema.json` | sdlc-audit:* | audit-fix, audit-trends, audit-prioritize, ai-scrum:plan-importer | `docs/audit/<ts>/findings/<phase>/<id>.json` |

## Identity / referencing rules

- `task_ref` строки совпадают с `sprint-task.id` (формат `T-\d+`).
- `prd_ref` — относительный путь к PRD (json или md) или `prd://<feature>` для convention lookup.
- `evidence_ref` — относительный путь, начиная с repo root, либо absolute URL.
- `tracker_ref` — `<provider>:<id>` (e.g. `jira:PROJ-123`, `linear:ENG-42`, `gh:owner/repo#42`).

## Versioning

Schemas — semver. Breaking change (required field added/removed, enum reduced) = major.

Текущие версии: все 1.0.0 (drop-in pre-release).

## Validate

```bash
./scripts/validate-marketplace.sh
```
Проверяет:
- `marketplace.json` ↔ schema
- каждый `plugin.json` ↔ schema
- каждый `hooks/hooks.json` ↔ schema
- frontmatter `commands/*.md` (`description` обязательно)
- frontmatter `skills/*/SKILL.md` (`name`, `description`)
- frontmatter `agents/*.md` (`name`, `description`, `tools`)
- version sync: `marketplace.json::plugins[].version` == `plugins/*/.claude-plugin/plugin.json::version`

CI: `.github/workflows/validate.yml` — runs on every PR.

## Producing artifacts

Producer plugin SHOULD:
1. Validate output against own schema before write.
2. Use canonical disk path convention.
3. Emit both `.json` (machine) и `.md` (human) when applicable; `.md` may have YAML frontmatter referencing `$schema`.
4. Update `produced_by` field.

## Consuming artifacts

Consumer plugin SHOULD:
1. Locate via convention path OR explicit `--plan=<path>` / `--prd=<path>` arg.
2. Validate before parse; if invalid — fail with actionable message.
3. NOT mutate the producer's artifact; if transformation needed — write to own namespace.

## Backward compat

- New optional fields = minor.
- Schemas committed to repo; consumers pin via `$id`.
- `additionalProperties` left open on top-level objects to allow producer extensions.
