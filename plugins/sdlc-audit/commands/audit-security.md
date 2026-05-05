---
description: "Security audit: SAST, secrets in code, OWASP Top 10, dependency CVEs, supply chain risks."
argument-hint: "[--depth=quick|standard|deep] [--scope=path/to/dir]"
---

# /audit:security - Security Audit

Поиск уязвимостей в коде, конфигурации, зависимостях.

## Что проверяется

1. **SAST** - SQL injection, XSS, command injection, path traversal, deserialization
2. **Hardcoded secrets** - токены, пароли, API keys в коде
3. **OWASP Top 10** для применимых categories
4. **Dependency CVEs** - уязвимые версии библиотек
5. **Insecure configurations** - DEBUG=True в prod, weak crypto, ssl_verify=False
6. **Auth/AuthZ flaws** - отсутствующие проверки прав, IDOR, broken access control
7. **Logging of sensitive data** - PII или секреты в logs
8. **Race conditions** в auth flow
9. **CSRF / SSRF** vulnerabilities
10. **Supply chain** - typosquatting, signed packages

## Шаги выполнения

Используй subagent `security-auditor` который применяет skill `security-audit`.

### 1. Tooling по языкам

В `quick` - только Claude чтение конфигов и hot paths.
В `standard`/`deep` - запускать tools:

- **Python**:
  - `bandit -r src/` для SAST
  - `pip-audit` для CVE в dependencies (или `safety check`)
  - `detect-secrets scan` для секретов
- **JS/TS**:
  - `npm audit` или `pnpm audit`
  - `retire.js` для known vulnerable libraries
  - `snyk test` (если есть подписка)
- **Go**:
  - `gosec ./...` для SAST
  - `govulncheck ./...` для CVE
  - `nancy` для supply chain

Универсальные:
- `gitleaks` или `truffleHog` для секретов в git history
- `semgrep --config p/security-audit` если semgrep установлен

Сохрани сырые выходы в `docs/audit/<TS>/security/sast-raw/`.

### 2. Secrets scan

Скан **всей кодбазы** (не только текущего commit) - секреты которые когда-то были закоммичены остаются в git history.

```bash
gitleaks detect --source . --report-format json --report-path docs/audit/<TS>/security/secrets-scan.json
```

Если найдены секреты - **CRITICAL** или **BLOCKER** в зависимости от типа (API key vs test stub).

### 3. Configuration review

Прочитай:
- `settings.py` / `config/*.py` (Django)
- `.env*` files (если есть в репо - это finding)
- `*.config.js`, `vite.config.ts`, `webpack.config.js`
- `Dockerfile`, `docker-compose.yml`
- CI/CD workflows (`.github/workflows/*.yml`)

Ищи:
- `DEBUG = True` в production config
- `ssl_verify = False`
- `ALLOWED_HOSTS = ['*']`
- Захардкоженные URLs/IPs которые должны быть в secret manager (Infisical, Vault, AWS Secrets Manager, Doppler) или env vars
- Weak crypto (MD5, SHA1 для security)

### 4. Dependency review

Парсить:
- `requirements.txt` / `pyproject.toml` / `Pipfile.lock`
- `package.json` / `package-lock.json` / `pnpm-lock.yaml`
- `go.mod` / `go.sum`

Cross-reference с CVE database через tools (см. шаг 1).

### 5. Auth/AuthZ review

Если в проекте есть auth (Django auth, OAuth, SAML):
- Все endpoints проверяют permissions?
- Есть ли rate limiting на login?
- 2FA для админов?
- Session management - secure cookies, proper expiry?

Создай `docs/audit/<TS>/security/auth-review.md`.

### 6. Findings generation

Записать в `docs/audit/<TS>/security/findings.json`.

## Severity rules для security findings

| Severity | Когда применять |
|----------|-----------------|
| BLOCKER | Hardcoded production secret в коде. Active CVE с known exploit на critical dependency. SQL injection в hot path. |
| CRITICAL | DEBUG=True в production. Missing auth checks на data-modifying endpoints. CVE на dependency без public exploit но патч есть. |
| HIGH | Weak crypto for sensitive data. Missing rate limiting на auth. ssl_verify=False для production endpoints. |
| MEDIUM | Outdated dependency без known CVE но old (>2 years). Verbose error messages leaking info. |
| LOW | Test secrets in test files (acceptable но можно почистить). Style-only security recommendations. |

## Output

- Сводка в чат с акцентом на BLOCKER/CRITICAL
- Путь к деталям: `docs/audit/<TS>/security/`
- **Если найдены active production secrets** - явное предупреждение в чат с инструкцией по rotation
