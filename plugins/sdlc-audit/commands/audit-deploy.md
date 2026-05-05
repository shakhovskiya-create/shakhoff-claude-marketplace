---
description: "Audit deployment: CI/CD pipelines, IaC, secrets management, container security, supply chain."
argument-hint: "[--depth=quick|standard|deep] [--scope=path/to/dir]"
---

# /audit:deploy - Deployment Audit

Аудит как проект собирается, тестируется и деплоится.

## Что проверяется

1. **CI/CD pipelines** - quality gates, безопасность, эффективность
2. **IaC** - Terraform/Pulumi/CloudFormation/Helm
3. **Container security** - Dockerfile best practices, base images, layers
4. **Secrets in CI** - используется ли secret manager (Infisical, HashiCorp Vault, AWS Secrets Manager, Doppler) или захардкожено
5. **Build reproducibility** - можно ли воспроизвести build с тем же результатом
6. **Deployment strategy** - rolling, blue-green, canary
7. **Rollback capability** - есть ли механизм отката
8. **Monitoring/alerting setup** - есть ли health checks, metrics
9. **Supply chain** - SBOM, signed artifacts
10. **Environment parity** - dev/staging/prod максимально похожи?

## Шаги выполнения

Используй subagent `deploy-auditor` который применяет skill `deploy-audit`.

### 1. Discovery

Найти:
- `.github/workflows/*.yml` (GitHub Actions)
- `.gitlab-ci.yml` (GitLab CI)
- `Jenkinsfile`
- `Dockerfile`, `docker-compose.yml`
- `infra/`, `terraform/`, `helm/`, `k8s/` папки
- Deploy scripts в `scripts/`, `bin/`

### 2. CI/CD review

Для каждого pipeline:

- Запускаются ли тесты перед деплоем?
- Есть ли security scan (SAST/SCA)?
- Используется ли secrets manager или secrets в plaintext?
- Длительность - есть ли opportunity для caching?
- Permissions - использует ли наименьшие нужные права?
- Branch protection rules - не позволяет ли делать force-push на main?

### 3. IaC review

Если есть Terraform/Helm/etc:

- State management - где хранится state?
- Drift detection - есть ли plan checks в CI?
- Modules - переиспользуются или копипаста?
- Hardcoded values vs variables
- Permissions - наименьшие нужные?

### 4. Container review

Для Dockerfile:
- Multi-stage build?
- Pinned base image versions?
- Non-root user?
- Минимальное количество layers?
- `.dockerignore` корректный?
- Secrets не идут в image (через `--build-arg` это leak)?

### 5. Secrets scan in CI

**Критическая проверка**:
- Хардкоженные tokens в CI workflows
- Использование `${{ secrets.X }}` (правильно) vs захардкоженных значений
- Если используется secret manager (Infisical, Vault, AWS Secrets Manager, Doppler) - проверь правильное использование:
  - CLI runner pattern (предпочтительно): `vault run`, `infisical run`, или эквивалент
  - SDK с проверкой инициализации в startup, не lazy при первом запросе
  - Не прямые HTTP-вызовы из приложения с захардкоженными tokens

### 6. Deployment strategy

Проверить:
- Есть ли blue-green / canary / rolling?
- Есть ли health checks?
- Есть ли graceful shutdown?
- Есть ли ability to rollback (хотя бы git revert + redeploy)?

### 7. Findings generation

Записать в `docs/audit/<TS>/deploy/findings.json`.

## Severity rules для deploy findings

| Severity | Когда применять |
|----------|-----------------|
| BLOCKER | Hardcoded production secret в CI workflow. Production deploy без any tests running. |
| CRITICAL | Container running as root в production. No rollback capability. Secrets через `--build-arg`. |
| HIGH | No SAST в pipeline. Significant CI/CD permissions overflow. Missing health checks. |
| MEDIUM | Slow CI без caching. No multi-stage Dockerfile. Pinned major versions vs latest. |
| LOW | Style issues в CI workflows. Missing comments в Terraform. |

## Output

- Сводка в чат с акцентом на security findings
- Путь к деталям: `docs/audit/<TS>/deploy/`
