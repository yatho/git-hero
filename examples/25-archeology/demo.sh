#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../../shared/demo-utils.sh"

start_demo "Code Archaeology" "Who broke calculateTotal, and when?"

announce "🐛 1. The Bug"
run "node src/cart.js"
error "39.99 + 19.98 = 59.97, +20% VAT = 71.96 €... not 72.00 €!"
pause

announce "📜 2. A History Too Long to Read"
run "git log --oneline"
info "9 commits, 3 people, 2 files, one rename. Where do we start?"
pause

announce "🔬 3. The History of ONE Function"
info "git log -L follows a function through its whole life, even across renames"
run "git log -L :calculateTotal:src/cart.js --oneline -s"
success "Only 5 commits ever touched calculateTotal"
pause
run "git log -L :calculateTotal:src/cart.js -n 1"
pause

announce "⛏️  4. The Pickaxe: When Did This Appear?"
info "git log -S finds the commits that added or removed a string"
run "git log -S 'Math.round' --oneline"
CULPRIT=$(git log -S 'Math.round' --format=%h)
run "git show --stat $CULPRIT"
warning "A 'refactor' that changed the result: Math.round rounds to the euro, not the cent"
pause

announce "🙋 5. Blame... the Right Person"
run "git blame -L :calculateTotal src/cart.js"
warning "Bob did not write the loop: his commit only re-indented it!"
pause
info "-w ignores whitespace changes"
run "git blame -w -L :calculateTotal src/cart.js"
success "Alice wrote the loop, Bob the discount, Chloé the Math.round"
pause

announce "🚚 6. Code That Moved Between Files"
run "git blame src/format.js"
info "Bob only moved formatPrice out of cart.js. -C -C looks for code copied from other files"
run "git blame -C -C src/format.js"
success "The original author and file are back"
pause

announce "🏷️  7. Files That Were Renamed"
run "git log --oneline -- src/cart.js"
info "History stops at the move to src/. --follow goes through renames:"
run "git log --oneline --follow -- src/cart.js"
pause

if git_at_least 2.52; then
  announce "🆕 8. Last Commit per File (Git 2.52+)"
  info "Like the file list on GitHub, but local and fast"
  run "git last-modified"
  pause
fi

end_demo \
  "git log -L :function:file = the history of one function" \
  "git log -S 'text' = when a string appeared or disappeared" \
  "git blame -w ignores reformatting, -C -C follows moved code" \
  "git log --follow goes through renames"
