---
description: "Interactive wizard to customize project DoD. Adds custom criteria to default DoD. Cannot remove mandatory baked-in criteria. Saves to .sprints/config.yaml."
argument-hint: ""
---

# /sprint:dod-customize - DoD customization wizard

Interactive wizard для добавления custom DoD criteria.

## Что НЕ позволяет

- Removing mandatory baked-in criteria (test-first compliance, HANDOFF update, etc.)
- Disabling reviews

## Что позволяет

- Adding project-specific criteria
- Setting custom thresholds (e.g., coverage minimum)
- Defining additional gates

## Workflow

Interactive Q&A через ask_user_input_v0:

### Question 1: Project type

```
What type of project is this?
  (a) Web application с user-facing UI
  (b) Backend service / API
  (c) Library / package
  (d) CLI tool
  (e) Mixed / other
```

### Question 2: Compliance requirements

```
Any compliance requirements?
  (a) None
  (b) GDPR / privacy regulations
  (c) HIPAA / healthcare
  (d) SOC 2 / SOX
  (e) PCI DSS / financial
  (f) Custom internal compliance
```

Based на answer - suggest additional criteria:
- GDPR: "Data deletion paths verified"
- HIPAA: "PHI handling explicit в code review"
- SOC 2: "Audit log entries for sensitive operations"

### Question 3: Test coverage threshold

```
Set code coverage minimum?
  (a) None - rely on test-first only
  (b) 60% (typical baseline)
  (c) 80% (high standard)
  (d) Custom value
```

If selected - adds DoD criterion:
```yaml
- id: "coverage_threshold"
  description: "Code coverage in changed files >= {threshold}%"
```

### Question 4: Mutation testing

```
Enable mutation testing для critical paths?
  (a) No (default - too slow для regular use)
  (b) Yes - in deep mode only
  (c) Yes - в all sprint cycles
```

If yes - enables `mutation_testing.enabled = true` and DoD criterion 13 активен.

### Question 5: Additional security requirements

```
Additional security requirements в DoD?
  (a) None beyond defaults
  (b) Run dependency CVE check before close
  (c) Run secrets scan before close
  (d) Both b and c
```

If selected - adds:
```yaml
- id: "dependency_cve_clean"
  description: "No new high CVE dependencies introduced"
- id: "no_new_secrets"
  description: "Secrets scan shows no new findings"
```

### Question 6: Documentation requirements

```
Documentation requirements?
  (a) Standard (HANDOFF only - default)
  (b) + Update CHANGELOG.md за each sprint
  (c) + Update API docs for API changes
  (d) Multiple of above
```

### Question 7: Code style enforcement

```
Code style enforcement в DoD?
  (a) Not enforced (default)
  (b) Linter (ruff/eslint/golangci-lint) clean
  (c) Formatter (black/prettier/gofmt) applied
  (d) Both
```

## Save configuration

After all questions - generate `.sprints/config.yaml` overlay:

```yaml
# Custom DoD additions (saved by /sprint:dod-customize on 2026-04-30)
dod:
  custom:
    - id: "coverage_threshold"
      description: "Code coverage in changed files >= 80%"
      threshold: 80
    
    - id: "no_new_secrets"
      description: "Secrets scan shows no new findings"
    
    - id: "linter_clean"
      description: "Linter (project's choice) shows no errors"

mutation_testing:
  enabled: true  # only in deep mode по previous answer
  scope: "deep_only"
```

Display saved config к user, ask for confirmation.

## Validation

Before save:
- Custom criteria don't conflict с defaults
- Custom criteria measurable (have verification approach)
- Thresholds reasonable

## Output

Updated `.sprints/config.yaml` с custom additions.
Default mandatory criteria preserved untouched.

```
✓ DoD customization saved.

Custom criteria added (3):
  - Code coverage threshold (80%)
  - No new secrets in code
  - Linter clean

These будут enforced в addition to baked-in mandatory criteria.

To re-customize: run /sprint:dod-customize again.
To reset to defaults: delete .sprints/config.yaml#dod.custom section.
```

## Re-running

Each /sprint:dod-customize **replaces** previous custom additions (не stacks).
First step asks confirmation если existing custom config detected.
