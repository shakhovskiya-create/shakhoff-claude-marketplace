# Changelog

All notable changes to this marketplace are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/);
versioning is per-plugin (see plugin.json).

## [Unreleased]

### review-panel 0.1.4 — fix intermittent HTTP 400 (provider routing)

Root cause of the flaky `400` (previously misattributed to the Qwen `json`
requirement): models on OpenRouter are served by many providers, and a subset
of `glm-5.1` / `qwen3.7-max` providers do **not** support `structured_outputs`
(`response_format` json_schema strict). OpenRouter's load balancer sometimes
routed a panel request to such a provider, returning `400 InvalidParameter` -
an intermittent failure unrelated to the prompt or the AGENTS.md spec.

- **Fix**: added `"provider": {"require_parameters": true}` to every request
  body. OpenRouter then routes only to providers that support all requested
  parameters (incl. `response_format`), while still load-balancing across all
  *capable* providers - no single-provider pin, so failover is preserved.
  Verified live: 5/5 HTTP 200 at `max_tokens=32000` (vs intermittent 400
  without the flag).
- The literal `json` token in the system prompt is retained: it satisfies
  Alibaba/Qwen's separate requirement (a message must contain `json` when
  `response_format` is set). The two fixes are independent and complementary.

### review-panel 0.1.3 — second-round bot findings (.env hardening)

The 0.1.2 `.env` change drew a second review pass; all addressed:
- **`.env` override now actually works through MCP.** Removed the `env`
  block from `.mcp.json` (it injected `REVIEW_POLICY=unanimous` and an
  often-empty `OPENROUTER_API_KEY`, which shadowed the repo `.env`). The MCP
  server inherits Claude Code's environment, so a shell-exported key still
  works; the documented `.env` override is no longer silently ignored.
- **`.env` whitelist (security).** Only `OPENROUTER_API_KEY`,
  `REVIEW_POLICY`, `REVIEW_MAX_TOKENS` are read from `.env`; a repo-controlled
  `.env` can no longer inject `HTTPS_PROXY`/`SSL_CERT_FILE`/etc. into the
  OpenRouter request. Empty existing env values are treated as unset (so the
  override applies); non-empty shell env still wins.
- **`.env` decode crash.** Non-UTF8/binary `.env` is ignored instead of
  raising `UnicodeDecodeError` at import.
- **Absolute paths inside PROJECT_ROOT** are no longer wrongly blocked by
  `read_files` (context tools may pass them); only paths escaping the root
  are blocked.
- **pre-push gate**: zero-OID detection is length-independent (works on
  SHA-256 repos, not just 40-char SHA-1); `--name-only` parsed with
  `splitlines()` so filenames with spaces survive.
- **`REVIEW_POLICY` / `REVIEW_MAX_TOKENS` resolved at call time** (not frozen
  at import), so a repo `.env` applies even when the MCP server was started
  outside the target repo. Invalid `REVIEW_MAX_TOKENS` falls back to 32000.

### Marketplace 0.5.1 — CI green + review-panel hardening

#### CI
- Fix red `validate` workflow: `shellcheck` flagged SC2254 in
  `ai-scrum/hooks/pre-tool-use-test-first.sh` (intentional unquoted glob in a
  `case`). Added a scoped `# shellcheck disable=SC2254` directive above the
  `case`. ai-scrum 0.2.0 -> 0.2.1.

#### review-panel 0.1.2 — bot-review findings + .env support
- **`.env` support**: the plugin now reads `OPENROUTER_API_KEY` (and optional
  `REVIEW_POLICY` / `REVIEW_MAX_TOKENS`) from a `.env` in the reviewed repo
  root, so the key need not live in `~/.zshrc` even when the plugin is
  installed globally. Real environment takes precedence; values are never
  logged. (`.env` must be gitignored.)
- **Security (path traversal)**: `read_files` now rejects absolute paths and
  any path escaping `PROJECT_ROOT` (resolved, so symlink escapes too),
  returning a `BLOCKED:` placeholder. File contents are sent to OpenRouter, so
  this prevents host-file exfiltration via a crafted `code_paths`.
- **Robustness (binary files)**: non-UTF8/binary paths no longer crash the
  run (`UnicodeDecodeError`); they are marked `BINARY/NON-UTF8 (skipped)`.
- **pre-push gate**: now reads *all* ref-update lines from stdin and reviews
  the union of every pushed ref (previously only the first line, so multi-ref
  pushes could bypass the gate).
- **Qwen prompt**: BRIDGE now contains the literal lowercase token `json` and
  lists the required keys instead of set-like `{...}` notation.

### review-panel 0.1.1 — Qwen live-API fix

- Fix: `qwen/qwen3.7-max` returned HTTP 400
  (`'messages' must contain the word 'json' ... to use 'response_format'`)
  on every real review, which failed the whole panel under the unanimous
  policy. The system prompt (BRIDGE) now carries an explicit JSON-only
  instruction, satisfying Alibaba's requirement and acting as a clear
  format directive for all four models. Verified live: all 4 models
  respond with 0 transport errors; the gate discriminates correctly
  (untested buggy diff -> FAIL, tested diff with green evidence -> PASS).

### Marketplace 0.5.0 — New plugin: review-panel

#### Added
- New plugin `review-panel` (0.1.0): cross-model code-review gate. Four
  OpenRouter models (gemini-3.5-flash, gpt-5.5, glm-5.1, qwen3.7-max)
  independently judge a diff against the repo's `AGENTS.md` contract in one
  call, aggregated to a single PASS/FAIL. Models never read files or run
  tests; the agent injects code path + test evidence + commit SHA. Emits a
  `verification-report` (marketplace schema) consumable by `ai-scrum` DoD.
  Ships an MCP server (`review_panel` tool), a `/review-panel:review`
  command, and an optional git pre-push gate (`scripts/review_gate.py`).
- First MCP-bearing plugin in the marketplace (`.mcp.json` with
  `${CLAUDE_PLUGIN_ROOT}`).

#### Review fixes applied before merge (Claude audit + Codex)
- Preflight: missing `OPENROUTER_API_KEY` or `AGENTS.md` now returns a clean
  FAIL with a schema-valid report and zero API spend, instead of a raw
  stack trace / 4 paid calls.
- `effort` set to `high` for all models and `MAX_TOKENS` raised to 32000
  (env `REVIEW_MAX_TOKENS`): at `xhigh` the reasoning budget (95% of
  max_tokens) starved the JSON answer, truncating `review_md` into invalid
  JSON and making gpt-5.5 fail every run under the unanimous policy.
- `WAIVE` verdict is now neutral in aggregation (a waived blocker no longer
  fails the panel); maps to `not_applicable` in the report.
- Atomic report write (temp file + rename); HTTP 429/402 surfaced as
  RATE_LIMITED / INSUFFICIENT_CREDITS; `HTTP-Referer` header added; git
  pre-push gate now reviews the full pushed range (reads hook stdin), not
  just the last commit; misc robustness (mutable default, path guard,
  truncation marker, corrected seed/determinism note).

### Marketplace 0.4.0 — Functional expansion (round 2)

#### Foundation
- New `schemas/` directory with JSON Schemas for: marketplace manifest,
  plugin manifest, plugin hooks, sprint task, plan, PRD, audit finding,
  verification report.
- New `docs/CONTRACTS.md` documenting cross-plugin artefact contracts.
- New `scripts/validate-marketplace.sh` (self-audit: manifest schemas,
  version sync, hooks shape, frontmatter completeness, hook bash syntax).
- New `scripts/health.sh` (JSON health snapshot per plugin).
- New `scripts/new-plugin.sh` (scaffolds new plugin directory + registers
  in marketplace.json).
- New `.github/workflows/validate.yml` (runs validator + shellcheck on PR/push).
- New `.github/workflows/health.yml` (weekly cron snapshot).
- New `plugins/_shared/` with canonical rubrics (TDD discipline,
  code-review rubric, verification rubric).

#### ai-scrum 0.1.2 → 0.2.0
- New command `/sprint:doctor` + skill `sprint-doctor` — preflight diagnostic
  (hooks, strictness, LSP, Codex/DeepSeek, tracker, test runner, sprint dirs).
- New command `/sprint:edit-plan` + skill `sprint-edit-plan` — interactive
  plan review (tighten AC, split oversized tasks, ensure DoR fields).
- New command `/sprint:metrics` + skill `sprint-metrics` — cross-cycle
  metrics from `.sprints/archive` (throughput, cycle time, gate friction,
  estimate accuracy, plan stability) with provenance trace.
- New commands `/sprint:from-ticket` and `/sprint:from-query` — bootstrap
  sprint from tracker MCP (Jira/Linear/GitHub Issues).
- New command `/sprint:loop` + skill `sprint-loop-controller` — sprint-aware
  autonomous loop with safety knobs (max-tasks, max-duration).
- New commands `/sprint:replay`, `/sprint:fork` + skill `sprint-replayer` —
  walk archived cycles, what-if reruns.
- New command `/sprint:codex-status` — diagnostic for external review pipeline.
- `dod-validator` now consumes `verification-report.schema.json` artefacts
  produced by solo-sdlc:verify (no duplicate test runs).
- `codex-external-reviewer` emits frontmatter `produced_by` /
  `fallback_reason` so metrics can surface primary vs. fallback usage.

#### sdlc-audit 0.2.0 → 0.3.0
- New command `/audit:sprint` — exports findings (by id, severity, or 'next')
  as ai-scrum-ready plan; verification_checklist → AC, effort → size.
- New command `/audit:trends` + skill `audit-trends` — aggregates snapshots
  in `docs/audit/*` (health score, MTTR, lingering findings, phase
  regressions, recurring rules).
- New command `/audit:prioritize` — re-orders BACKLOG by business-weighted
  impact (severity × file-criticality × delta × constraint).
- New command `/audit:performance` + skill `performance-audit` + agent
  `performance-auditor` — n+1 patterns, sync IO in async, allocation
  hotspots, bundle bloat, latency budget breaches.
- New command `/audit:ux-a11y` + skill `ux-a11y-audit` + agent
  `ux-a11y-auditor` — WCAG 2.2 AA static + axe-core dynamic.

#### solo-sdlc 1.0.0 → 1.1.0
- New skill `cache-investigation` — persist one-shot investigations to
  `docs/cache/<topic>/` with TTL + invalidation triggers; agents reuse
  instead of re-investigating each session.
- New skill `verification-contract` — emit machine-readable verification
  reports (schema-validated) consumed by ai-scrum DoD.
- `verify` skill updated to emit verification reports per the contract.

#### Compat
- All schemas at v1.0.0 (drop-in pre-release).
- New optional fields are non-breaking. No producer changes required for
  existing on-disk artefacts; consumers tolerate absence of new fields.


### Fixed
- `plugins/ai-scrum/hooks/hooks.json` and `plugins/solo-sdlc/hooks/hooks.json` rewritten to canonical Claude Code schema (`hooks.PreToolUse[].matcher`, `hooks.PreToolUse[].hooks[].type=command`). Previously dead — no hook fired.
- `plugins/ai-scrum/hooks/*.sh` rewritten to read JSON via stdin (Claude Code hook contract); previously read positional args.
- `plugins/ai-scrum/hooks/pre-tool-use-checkin.sh` portable timestamp parsing (GNU `date -d`, BSD `date -jf`, `python3` fallback).
- `plugins/solo-sdlc/hooks/pre-tool-use.sh` switched to `grep -F` for fixed-string dangerous-pattern matching, separated regex patterns into a dedicated list, added more terminal/script patterns.
- `plugins/solo-sdlc/hooks/post-tool-use.sh` is now opt-in (env `SOLO_SDLC_AUTOFORMAT=1` or `.solo-sdlc-autoformat` marker file); markdown excluded by default; formatter calls now use `--` separator.
- `plugins/solo-sdlc/hooks/session-start.sh` JSON output now built via `jq -n --arg` (safe escaping of paths with quotes/backslashes).
- Root `README.md` rewritten to list all three plugins with current versions.
- `plugins/sdlc-audit/README.md` version bumped 0.1.0 → 0.2.0 (matches `plugin.json`).
- `plugins/sdlc-audit/INSTALL.md` removed broken `../../docs/codex-rf-setup.md` link.
- Marketplace plugin entries get `homepage`/`repository` URLs; version-strings stripped from `description` (rotted between releases).
- Frontmatter: `argument-hint` added to `solo-sdlc/commands/{babysit,audit-config,verify-app}.md`.

### Added
- `.gitignore` at repo root (macOS, IDE, sprint runtime artifacts, audit output, secrets).
- `plugins/ai-scrum/hooks/_lib.sh` — shared helpers (stdin reader, portable epoch, strictness reader).
- `CHANGELOG.md` (this file).

### Removed
- Stale duplicate header lines in `README.md`.
