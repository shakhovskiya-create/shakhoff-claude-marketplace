---
description: Watch open PRs, automatically respond to code review comments, keep branches rebased. Use with /loop for continuous PR maintenance.
argument-hint: "[--repo=<owner/repo>] [--limit=<n>]"
---

# /babysit command

Run as a loop: `/loop 5m /babysit`

Steps each invocation:

1. List open PRs created by current user:
   ```
   gh pr list --author @me --state open --json number,title,headRefName,reviewDecision
   ```

2. For each PR:
   a. Check for new review comments since last babysit:
      ```
      gh pr view <number> --json reviews,comments
      ```
   b. For each new comment that requests a change:
      - Read the comment
      - Check the file/line it refers to
      - If the change is reasonable: apply it
      - Run lint + tests on changed file
      - Reply to the comment explaining what was done
      - Push the fix
   c. If branch is behind base:
      ```
      git fetch origin
      git rebase origin/main
      git push --force-with-lease
      ```
   d. If CI is red after our changes: invoke `debugger` sub-agent
   
3. For PRs older than 7 days with no activity: tag the user with a status check

4. Log activity to `.claude/babysit/log.md`:
   ```
   YYYY-MM-DD HH:MM PR#<n> - <action taken>
   ```

## Rules

- NEVER respond to comments that ask philosophical questions ("is this the right approach?") - flag them for the user
- NEVER force-push without `--force-with-lease`
- NEVER apply a change that breaks tests - revert and ask
- NEVER merge a PR yourself - wait for human approval
- ALWAYS reply to a comment when you act on it
- If comment is unclear: ask for clarification rather than guess
