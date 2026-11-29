#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../../shared/demo-utils.sh"

# filter-branch sleeps 10 seconds to display its deprecation warning: skip the wait on stage
export FILTER_BRANCH_SQUELCH_WARNING=1

start_demo "Git Filter-Branch" "Slim down a repository that grew too big"

announce "😱 1. The Problem"
echo "Someone committed logs/debug.log: 2 MB of debug output"
echo "Every clone downloads it, forever, even after a 'git rm'"
pause

announce "📊 2. How Big, and Because of What?"
run "git count-objects -vH"
info "Which objects weigh the most in the whole history?"
run "git rev-list --objects --all | git cat-file --batch-check='%(objecttype) %(objectsize:disk) %(rest)' | grep '^blob' | sort -k2 -nr | head -3"
run "git log --oneline --stat"
pause

announce "⚠️  3. WARNING: History Rewriting"
warning "filter-branch rewrites history!"
warning "Only do this on unshared branches or coordinate with team"
info "Git itself now recommends git filter-repo instead (see step 7)"
pause

announce "🧹 4. Remove the Large File From Every Commit"
run "git filter-branch --force --index-filter 'git rm --cached --ignore-unmatch logs/debug.log' HEAD"
success "Large file removed from all commits!"
pause

announce "🤔 5. Why Is the Repository Still Big?"
run "git count-objects -vH"
warning "Same size! The old commits are still referenced:"
run "git for-each-ref refs/original"
info "filter-branch keeps a backup in refs/original, and the reflog still points to the old commits"
pause

announce "📉 6. Really Clean Up"
run "git update-ref -d refs/original/refs/heads/main"
run "git reflog expire --expire=now --all"
run "git gc --prune=now -q"
run "git count-objects -vH"
success "Now the 2 MB are gone"
pause

announce "🚀 7. The Modern Way"
echo "  git filter-repo --analyze                     # report of the biggest files and folders"
echo "  git filter-repo --strip-blobs-bigger-than 1M  # drop every big file in one pass"
echo "  git filter-repo --invert-paths --path logs/debug.log"
echo
info "Faster, safer, cleans up after itself (install: brew install git-filter-repo)"
info "Next time: .gitignore for generated files, Git LFS for big assets you need"
info "A secret rather than a big file? Different emergency: see demo 27"
pause

end_demo \
  "A file deleted in a new commit still weighs in every clone" \
  "rev-list --objects | cat-file --batch-check finds the heaviest objects" \
  "Old objects stay until refs/original and the reflog are cleaned" \
  "Prefer git filter-repo today, and coordinate with your team"
