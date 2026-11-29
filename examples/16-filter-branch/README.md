# 16 - Git Filter-Branch
> Slim down a repository that grew too big
**Time:** about 5-8 minutes on stage (estimate: time it in rehearsal)

## Quick Start
```bash
./setup.sh && ./demo.sh
```

## Scenario
A 2 MB debug log was committed by mistake. Deleting it in a new commit does not help:
every clone still downloads it. The demo finds the heaviest objects, removes the file
from every commit, and shows why the repository only shrinks once `refs/original` and
the reflog are cleaned.

## Key Commands
```bash
git count-objects -vH                                    # repository size
git rev-list --objects --all \
  | git cat-file --batch-check='%(objecttype) %(objectsize:disk) %(rest)' \
  | grep '^blob' | sort -k2 -nr | head                   # heaviest files in history
git filter-branch --index-filter 'git rm --cached --ignore-unmatch <file>' HEAD
git update-ref -d refs/original/refs/heads/main          # drop filter-branch's backup
git reflog expire --expire=now --all && git gc --prune=now

# Modern alternative (brew install git-filter-repo)
git filter-repo --analyze
git filter-repo --strip-blobs-bigger-than 1M
```

## ⚠️ Warning
This rewrites history! Only use on unshared branches or coordinate with team.

A committed secret is a different problem (revoke it first): see
[27-pushed-secret](../27-pushed-secret/).
