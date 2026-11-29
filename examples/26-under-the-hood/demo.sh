#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../../shared/demo-utils.sh"

start_demo "Under the Hood" "A commit is a snapshot, a branch is a 41-byte file"

announce "📍 1. Where Am I? HEAD"
run "cat .git/HEAD"
info "HEAD is a pointer to the current branch"
pause

announce "🏷️  2. A Branch Is Just a File"
if [[ -f .git/refs/heads/main ]]; then
  run "cat .git/refs/heads/main"
  run "wc -c < .git/refs/heads/main"
  info "40 hexadecimal characters + a newline: that's all a branch is"
else
  info "This repository stores its refs in a packed or reftable format:"
  run "git rev-parse main"
fi
pause

announce "📸 3. A Commit Is a Snapshot"
run "git cat-file -t HEAD"
run "git cat-file -p HEAD"
info "A tree (the snapshot), a parent (the previous commit), an author, a message"
pause

announce "🌳 4. The Snapshot: a Tree"
run "git cat-file -p 'HEAD^{tree}'"
info "Folders are trees, files are blobs"
pause

announce "📄 5. The Content: a Blob"
run "git cat-file -p HEAD:hello.txt"
run "git rev-parse HEAD:hello.txt"
run "echo 'Hello, Git!' | git hash-object --stdin"
success "Same content = same hash: Git stores it only once, whatever the file name"
pause

announce "📦 6. A Stash Is Made of Commits"
echo "work in progress" >> hello.txt
run "git stash"
run "git log --oneline --graph stash@{0} -3"
info "One commit for the index, one for the working directory, stored in refs/stash"
run "git stash pop"
run "git restore hello.txt"
pause

announce "🔮 7. Preview of Git 3.0 (Spring 2027)"
info "New repositories will use SHA-256 instead of SHA-1, and reftable for refs"
PREVIEW_OPTS="--object-format=sha256"
git_at_least 2.45 && PREVIEW_OPTS="$PREVIEW_OPTS --ref-format=reftable"
run "git init -q $PREVIEW_OPTS git3-preview"
git -C git3-preview config user.name "Demo User"
git -C git3-preview config user.email "yann-thomas@demo.fr"
run "git -C git3-preview commit -q --allow-empty -m 'Hello SHA-256'"
run "git -C git3-preview rev-parse HEAD"
info "64 characters instead of 40"
run "ls git3-preview/.git"
pause

end_demo \
  "A commit = a snapshot (tree) + parent + author + message" \
  "A branch = a file holding a commit hash; HEAD = the current branch" \
  "Same content = same hash: nothing is stored twice" \
  "Git 3.0 switches new repositories to SHA-256 and reftable"
