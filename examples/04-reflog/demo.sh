#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../../shared/demo-utils.sh"

start_demo "Git Reflog" "Recover 'lost' commits with Git's safety net"

announce "📋 1. Our Branches"
run "git log --oneline --all --graph"
pause

# Remember the tip of the branch we are about to lose (used as a fallback only)
LOST_SHA=$(git rev-parse --short experimental)

announce "😱 2. OOPS - Accidentally Delete experimental Branch!"
run "git branch -D experimental"
error "Branch deleted! Commits seem lost..."
info "Look closely: Git printed the hash in the '(was ...)' part. Note it!"
pause

announce "🔍 3. Check git log - Commits Are Gone"
run "git log --oneline --all"
warning "The experimental commits don't appear in git log!"
pause

announce "🦸 4. Reflog to the Rescue!"
run "git reflog"
info "Reflog records every move of HEAD, even onto branches deleted since"
info "Find 'checkout: moving from experimental to main': the line just below it is the last commit made on experimental"
pause

announce "✅ 5. Recover the Branch"
run "git switch -c experimental-recovered $LOST_SHA"
run "git log --oneline --all --graph"
success "All commits recovered!"
pause

announce "🕰️  6. Time Travel Syntax"
info "Reflog entries can also be addressed by time:"
run "git reflog --date=relative -5"
echo
echo "  main@{2.hours.ago}   where main was two hours ago"
echo "  HEAD@{yesterday}     where HEAD was yesterday"
echo "  git log -g --oneline the same history, in git log format"
pause

end_demo \
  "Deleted branches can be recovered" \
  "git branch -D prints the hash of what it deletes: keep it" \
  "git reflog remembers every move of HEAD (90 days by default)" \
  "Git rarely loses data permanently"
