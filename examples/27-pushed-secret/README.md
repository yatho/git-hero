# 27 - I Pushed a Secret

> Revoke, rewrite, and make sure it never happens again.

**Time:** about 7-11 minutes on stage (estimate: time it in rehearsal)

## Quick Start
```bash
./setup.sh && ./demo.sh
```

Optional but recommended: `brew install git-filter-repo` (the demo falls back to
`git filter-branch` when it is missing).

## Scenario
A `.env` file with an API key (a fake one) was committed, then deleted in a later commit,
and everything was pushed to a shared server (`origin.git`, a local bare repository).

## Key Commands
```bash
git log --all --oneline -- config/.env                     # the file is still in history
git filter-repo --invert-paths --path config/.env --force  # remove it from every commit
git push --force origin main                               # publish the new history
git config hook.secrets.event pre-commit                   # Git 2.54+: hook declared in config
git config hook.secrets.command ./check-secrets.sh
git hook list pre-commit
```

## The Order Matters
1. Revoke the key at the provider (a pushed secret is compromised).
2. Rewrite the history.
3. Force push, and ask everyone to re-clone.
