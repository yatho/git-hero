#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../../shared/demo-utils.sh"

start_demo "Git Worktree" "Work on multiple branches simultaneously"

announce "📝 1. The Problem"
run "git branch --show-current"
run "git status --short"
echo "You're in the middle of feature/openapi (uncommitted work)"
echo "A PR needs urgent review on the pr-review branch"
echo ""
warning "Traditional solution: stash, switch, review, switch back, unstash"
error "Too much overhead!"
pause

announce "✨ 2. Worktree Solution"
info "Create a separate working directory for the PR review"
info "Same repository, same history, a second checkout"
pause

announce "🌲 3. List Current Worktrees"
run "git worktree list"
pause

announce "➕ 4. Add New Worktree for PR Review"
run "git worktree add ../12-worktree-pr pr-review"
success "New worktree created!"
pause

announce "📂 5. Explore the New Worktree"
run "ls ../12-worktree-pr"
run "git -C ../12-worktree-pr log --oneline -2"
info "Complete working directory with pr-review branch checked out"
pause

announce "✅ 6. Nothing Was Disturbed"
run "git status --short"
success "Our work in progress is still here, untouched"
run "git worktree list"
pause

announce "🤖 7. One Worktree per Agent"
info "Running several AI coding agents? Give each one its own worktree"
run "git worktree add -b fix/typo ../12-worktree-agent main"
run "git worktree list"
echo
echo "  Each agent edits files in its own folder: no collisions"
echo "  Commits land in the same repository, ready to review and merge"
echo "  Claude Code automates it with: claude --worktree <name>"
pause

announce "🧹 8. Cleanup"
run "git worktree remove ../12-worktree-pr"
run "git worktree remove ../12-worktree-agent"
run "git worktree list"
success "Worktrees removed! (the branches are still there)"
pause

end_demo \
  "Worktrees allow multiple branches checked out simultaneously" \
  "Each worktree is a complete working directory" \
  "Eliminates stash/switch overhead" \
  "One worktree per AI agent = parallel work without collisions"
