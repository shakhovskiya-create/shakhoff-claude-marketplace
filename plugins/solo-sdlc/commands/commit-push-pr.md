---
description: Commit current changes, push to a feature branch, open a PR with auto-generated description.
argument-hint: [optional commit subject or PR title]
---

# /commit-push-pr command

Title hint: **$ARGUMENTS**

Steps:

1. Run `git status` and review what's changed
2. Run `git diff --stat` for an overview
3. Run final lint and tests:
   - `make lint` (or stack equivalent)
   - `make test` (or stack equivalent)
   - If anything fails: STOP, do not commit
4. Construct conventional commit message:
   - Type: `feat` / `fix` / `refactor` / `docs` / `test` / `chore`
   - Scope: based on directory of biggest change
   - Subject: imperative mood, < 72 chars
   - Body: WHY (not what - the diff shows what)
5. Commit:
   ```
   git add -A
   git commit -m "<subject>" -m "<body>"
   ```
6. Push to feature branch:
   - If on main: `git checkout -b feat/<slug>`
   - Else: push current branch
   ```
   git push -u origin <branch>
   ```
7. Open PR via `gh pr create`:
   - Title: same as commit subject
   - Body template:
     ```
     ## What
     <one-paragraph summary>
     
     ## Why
     <link to brief / PRD / issue, plus rationale>
     
     ## Verification
     - Tests: <X passed, coverage Y%>
     - Manual: <what was checked>
     - Screenshots: <if UI>
     
     ## Reviewer notes
     - <anything reviewer should pay attention to>
     - <known followups>
     
     ## ADRs created
     - <list>
     ```
8. Output PR URL to user

If verification was not run recently: invoke `verifier` first and STOP if failures.
