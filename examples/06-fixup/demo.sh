#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../../shared/demo-utils.sh"

start_demo "Git Fixup" "Mark commits for automatic squashing"

announce "📋 1. Discover Bug in Multiplication"
run "node calc.js"
error "5 * 3 should be 15, not 8!"
pause

announce "🔍 2. Find Which Commit Introduced It"
run "git log --oneline"
info "Commit 3 added multiplication"
pause

announce "🔧 3. Fix the Bug"
sed -i.bak 's/\(function multiply.*return a \)+ \(b;\)/\1* \2/' calc.js
rm -f calc.js.bak
run "git diff"
pause

announce "🏷️  4. Create Fixup Commit"
HASH=$(git log --oneline | grep "add multiplication" | awk '{print $1}')
run "git add calc.js"
run "git commit --fixup=$HASH"
info "Created fixup commit targeting the bug's commit"
pause

announce "📜 5. View History with Fixup"
run "git log --oneline"
warning "Notice the 'fixup!' prefix"
pause

announce "🔀 6. Auto-squash with Rebase"
info "Your editor opens with the todo list already reordered: just save and quit"
info "Editor: $(git config sequence.editor || git var GIT_EDITOR)"
run "git rebase -i --autosquash HEAD~4"
success "Fixup automatically moved next to target commit!"
pause

announce "✅ 7. Clean History"
run "git log --oneline"
success "Bug fix integrated into original commit!"
pause

announce "⚡ 8. Even Shorter"
echo "  git config --global rebase.autoSquash true   # no need to type --autosquash"
echo "  git commit --fixup=amend:<sha>               # fix the code AND the message"
echo "  git commit --fixup=reword:<sha>              # fix only the message"
echo
echo "  git add calc.js && git history fixup <sha>   # Git 2.55+: one step, no editor"
if git_at_least 2.55; then
  success "Your Git ($(git --version | awk '{print $3}')) has git history: try it live!"
else
  info "git history is experimental and needs Git 2.55+ (you have $(git --version | awk '{print $3}'))"
fi
pause

end_demo \
  "git commit --fixup marks commits for squashing" \
  "git rebase -i --autosquash automatically reorders" \
  "Cleaner than manual interactive rebase"
