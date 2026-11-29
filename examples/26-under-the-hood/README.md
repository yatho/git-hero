# 26 - Under the Hood

> A commit is a snapshot, a branch is a 41-byte file. Once you see it, reset and reflog become obvious.

**Time:** about 6-10 minutes on stage (estimate: time it in rehearsal) · great for mixed or non-technical audiences

## Quick Start
```bash
./setup.sh && ./demo.sh
```

## Key Commands
```bash
cat .git/HEAD                          # the current branch
cat .git/refs/heads/main               # a branch = a commit hash
git cat-file -p HEAD                   # a commit: tree, parent, author, message
git cat-file -p 'HEAD^{tree}'          # the snapshot
echo 'Hello, Git!' | git hash-object --stdin   # same content, same hash
git log --oneline --graph stash@{0}    # a stash is made of commits
git init --object-format=sha256 --ref-format=reftable preview   # Git 3.0 defaults
```
