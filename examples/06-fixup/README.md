# 05 - Git Fixup
> Mark commits for automatic squashing
**Time:** about 5-8 minutes on stage (estimate: time it in rehearsal)

## Quick Start
```bash
./setup.sh && ./demo.sh
```

## Key Commands
```bash
git commit --fixup=<hash>     # Create fixup commit
git rebase -i --autosquash HEAD~N  # Auto-reorder
```
