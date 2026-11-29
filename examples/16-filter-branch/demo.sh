#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../../shared/demo-utils.sh"

# filter-branch sleeps 10 seconds to display its deprecation warning: skip the wait on stage
export FILTER_BRANCH_SQUELCH_WARNING=1

start_demo "Git Filter-Branch" "Rewrite history to remove files"

announce "😱 1. The Problem"
echo "Accidentally committed:"
echo "  • config.json with FAKE_API_KEY"
echo "  • logs/debug.log (2 MB file)"
pause

announce "📊 2. Check Repository Size"
run "git count-objects -vH"
run "git log --oneline --stat"
pause

announce "⚠️  3. WARNING: History Rewriting"
warning "filter-branch rewrites history!"
warning "Only do this on unshared branches or coordinate with team"
info "Git itself now recommends git filter-repo instead (see demo 27)"
pause

announce "🧹 4. Remove Large Log File"
run "git filter-branch --force --index-filter 'git rm --cached --ignore-unmatch logs/debug.log' HEAD"
success "Large file removed from all commits!"
pause

announce "🔐 5. Remove Config with Secrets"
run "git filter-branch --force --index-filter 'git rm --cached --ignore-unmatch config.json' HEAD"
success "Config file removed from history!"
pause

announce "🤔 6. Why Is the Repository Still Big?"
run "git count-objects -vH"
warning "Same size! The old commits are still referenced:"
run "git for-each-ref refs/original"
info "filter-branch keeps a backup in refs/original, and the reflog still points to the old commits"
pause

announce "📉 7. Really Clean Up"
run "git update-ref -d refs/original/refs/heads/main"
run "git reflog expire --expire=now --all"
run "git gc --prune=now -q"
run "git count-objects -vH"
success "Now the 2 MB are gone"
pause

announce "🚀 8. The Modern Way"
echo "  git filter-repo --invert-paths --path logs/debug.log"
echo "  git filter-repo --replace-text expressions.txt"
echo
info "Faster, safer, cleans up after itself (install: brew install git-filter-repo)"
warning "A pushed secret is compromised: revoke it FIRST, rewrite history second"
pause

end_demo \
  "filter-branch rewrites history" \
  "Old objects stay until refs/original and the reflog are cleaned" \
  "Prefer git filter-repo today" \
  "Coordinate with team - dangerous for shared repos"
