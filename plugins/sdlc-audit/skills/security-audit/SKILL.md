---
name: security-audit
description: "Security audit: SAST scanning, secrets detection, OWASP Top 10, dependency CVEs, configuration review, auth/authz analysis. Multi-language."
---

# Security Audit

Поиск уязвимостей в коде, конфигурации, зависимостях.

## Принципы

1. **Defense in depth** - смотрим на multiple layers (code, config, dependencies, deploy)
2. **Active threat modeling** - не "это может быть проблемой" а "вот как этот код будет атакован"
3. **Active vs theoretical** - finding CVE с known exploit > finding CVE без exploit > theoretical concern

## Workflow

### S1. Tool execution

Через skill `tooling-<lang>`:

**Python**:
- `bandit -r src/ -f json` - SAST
- `pip-audit` или `safety check` - dependency CVEs
- `detect-secrets scan` - secrets

**JS/TS**:
- `npm audit` или `pnpm audit --json` - dependency CVEs
- `retire.js` - known vulnerable JS libraries
- `eslint-plugin-security` rules - SAST

**Go**:
- `gosec ./...` - SAST
- `govulncheck ./...` - CVE check (official Go vuln DB)
- `nancy sleuth` - supply chain

**Universal**:
- `gitleaks detect --source . --report-format json` - secrets in git history
- `semgrep --config p/security-audit` (если установлен)

В quick mode - skip external tools, только Claude reading.

Сохрани все outputs в `docs/audit/<TS>/security/sast-raw/`.

### S2. Secrets Scan (Critical Always)

**Even в quick mode** - всегда scan секреты:

```bash
# Текущее состояние
gitleaks detect --source . --no-git --report-path /tmp/secrets-current.json

# В git history (если git repo)
gitleaks detect --source . --report-path /tmp/secrets-history.json
```

Если найдены секреты - **CRITICAL** или **BLOCKER** в зависимости от типа:
- Production API key, DB password → **BLOCKER**
- Test/example token → **HIGH** (всё равно нужно убрать)
- False positive (тестовый stub в test файле) → не finding

**Если найден production секрет** - в чат явное предупреждение:
```
⚠️ КРИТИЧЕСКИ ВАЖНО

Найден возможный production секрет:
- Тип: AWS Access Key
- Файл: settings/prod.py:23
- В git history: YES (коммит abc123 от 2 месяца назад)

Действия:
1. Немедленно ротировать ключ в AWS console
2. Удалить из git history через git-filter-repo (НЕ только последний коммит)
3. После ротации - добавить в secret manager (Infisical, Vault, AWS Secrets Manager, Doppler, или эквивалент проекта)
4. Проверить что нет несанкционированного использования
```

### S3. Configuration Review

Manually прочитать:

**Python/Django**:
- `settings.py` / `config/*.py`
- Искать: `DEBUG = True`, `ALLOWED_HOSTS = ['*']`, `SECRET_KEY = "hardcoded"`, `ssl_verify = False`
- `CSRF_COOKIE_SECURE`, `SESSION_COOKIE_SECURE` для production

**JS/TS**:
- `next.config.js`, `vite.config.ts`
- `.env*` files (если есть в репо - finding)
- CORS settings (`Access-Control-Allow-Origin: *` - bad for sensitive APIs)

**Go**:
- Configuration файлы
- TLS configurations (`tls.Config{InsecureSkipVerify: true}` - bad)

**Containers**:
- `Dockerfile`: ROOT user, hardcoded secrets in ENV, vulnerable base images
- `docker-compose.yml`: secrets in environment, exposed ports without need

**CI/CD**:
- `.github/workflows/*.yml`: hardcoded secrets, overly permissive permissions, third-party actions без pinned SHA

### S4. OWASP Top 10 (current applicable)

Проверять что применимо:

1. **Broken Access Control** - missing permission checks на endpoints
2. **Cryptographic Failures** - weak crypto, MD5/SHA1 для passwords, hardcoded keys
3. **Injection** - SQL injection (через Django ORM это редко, через raw SQL - часто)
4. **Insecure Design** - flaws на уровне design (не technical bugs)
5. **Security Misconfiguration** - см. S3
6. **Vulnerable Components** - см. S5
7. **Identification/Auth Failures** - см. S6
8. **Software and Data Integrity** - supply chain
9. **Logging Failures** - не logging security events, или logging PII/secrets
10. **SSRF** - server-side requests без allowlist

### S5. Dependency CVE Review

Tool output (см. S1) парсить и:

- Severity по CVSS score
- Critical/High CVEs - immediate findings
- Patch availability - есть фикс?
- Active exploitation - listed in CISA KEV?

Создай `docs/audit/<TS>/security/dependencies-cve.md`:

```
## Critical CVEs (CVSS >= 9.0)

CVE-2025-XXXXX in django==4.2.5
  CVSS: 9.8 (Critical)
  Type: SQL Injection in admin
  Fix: upgrade to django>=4.2.7
  KEV: Yes (active exploitation)
  Effort: trivial (version bump + test)

## High CVEs (CVSS 7.0-8.9)
...
```

### S6. Auth/AuthZ Review

Если в проекте есть auth:

**Authentication**:
- Password hashing (bcrypt/argon2 - good, MD5/SHA-2 - bad)
- Session management (secure cookies, proper expiry, regeneration on login)
- Brute force protection (rate limiting на login)
- 2FA для admin accounts
- OAuth/SAML implementation (correct flows)

**Authorization**:
- Каждый endpoint проверяет permissions?
- Role-based access control правильно реализован?
- Object-level permissions (IDOR) - может ли user X читать объекты user Y?
- Admin endpoints separated from user endpoints?

Создай `docs/audit/<TS>/security/auth-review.md`.

### S7. Logging of Sensitive Data

Grep кодбазы на logging statements которые могут leak'ать:
- Passwords, tokens
- Credit card numbers
- PII (emails, phones, SSNs)
- Internal IPs/URLs production систем

Common bad pattern:
```python
logger.info(f"User authenticated: {user_data}")  # user_data might contain password hash, email, ...
```

### S8. Race Conditions in Critical Paths

Manual review:
- Auth: token verification race conditions
- Money: simultaneous transactions on same account
- Resources: simultaneous reservation of same resource

Find через keywords: `lock`, `mutex`, `transaction`, `atomic` - проверить что используется правильно.

## Severity Application

См. severity rules в `audit-security.md` команды.

## Output

Findings в `docs/audit/<TS>/security/findings.json`.

Supporting артефакты:
- `sast-report.md`
- `secrets-scan.md` (с redacted значениями секретов!)
- `dependencies-cve.md`
- `auth-review.md`

## Critical alerts

Если найдены **production secrets** - всегда дополнительный alert в чат с инструкциями.
Если найдены **active CVEs in CISA KEV** - всегда дополнительный alert с приоритетом.

## Manual review checklist

- [ ] Все endpoints проверяют auth (не только UI routes но API endpoints)
- [ ] Permissions checked at object level, не только at route level
- [ ] Passwords hashed with modern algorithms (bcrypt, argon2)
- [ ] Secrets через environment vars из secret manager (Infisical, Vault, AWS Secrets Manager, Doppler, или эквивалент), не hardcoded
- [ ] Dependencies updated (no >2 years old без reason)
- [ ] HTTPS enforced (HSTS headers, secure cookies)
- [ ] CSP headers configured где applicable
- [ ] Input validation на всех user-supplied data
