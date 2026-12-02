#!/bin/bash

# Load shared utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../../shared/demo-utils.sh"

# ===============================
# Git Restore Demo
# ===============================

start_demo "Git Restore" "Modern way to restore files and working tree"

# -------------------------
announce "📋 1. Current State"

info "Git restore is the modern replacement for git checkout for file operations"
echo "Introduced in Git 2.23 (2019), no longer experimental since Git 2.51 (2025)"
pause

run "git log --oneline"
pause

run "ls -1"
pause

run "cat config.json"
pause

# -------------------------
announce "✏️ 2. Making Changes"

info "Let's modify some files..."

cat > config.json << 'EOF'
{
  "name": "my-app",
  "version": "2.0.0",
  "port": 9000,
  "database": {
    "host": "production-db.example.com",
    "port": 5432,
    "name": "prod_db"
  },
  "features": {
    "auth": true,
    "logging": true,
    "analytics": true
  }
}
EOF

cat > utils.js << 'EOF'
function formatDate(date) {
  return date.toLocaleDateString();
}

function capitalize(str) {
  return str.charAt(0).toUpperCase() + str.slice(1);
}

function reverse(str) {
  return str.split('').reverse().join('');
}

module.exports = { formatDate, capitalize, reverse };
EOF

run "git status"
pause

# -------------------------
announce "🔄 3. Restore Working Directory"

info "Discard changes in working directory (unstaged changes)"
echo "Let's restore config.json to last committed state:"
pause

run "git restore config.json"
pause

run "git status"
pause

run "cat config.json"
echo
success "config.json restored to last commit!"
pause

# -------------------------
announce "📦 4. Staging and Restoring"

info "Let's stage the utils.js changes:"
run "git add utils.js"
pause

run "git status"
pause

info "Now modify utils.js again:"
cat > utils.js << 'EOF'
function formatDate(date) {
  return date.toLocaleDateString();
}

function capitalize(str) {
  return str.charAt(0).toUpperCase() + str.slice(1);
}

function reverse(str) {
  return str.split('').reverse().join('');
}

// New function
function truncate(str, length) {
  return str.length > length ? str.slice(0, length) + '...' : str;
}

module.exports = { formatDate, capitalize, reverse, truncate };
EOF

run "git status"
echo
info "We have BOTH staged and unstaged changes!"
pause

# -------------------------
announce "🎯 5. Restore from Staging Area"

info "Restore working directory from staging area (not HEAD):"
run "git restore utils.js"
pause

run "git status"
run "git diff --staged"
echo
success "Working directory matches staging area!"
pause

# -------------------------
announce "♻️ 6. Unstage Files"

info "Use --staged to unstage files:"
run "git restore --staged utils.js"
pause

run "git status"
echo
success "File unstaged but changes still in working directory!"
pause

# -------------------------
announce "🗑️ 7. Discard Everything"

info "Restore from HEAD (discard all changes, staged and unstaged):"
run "git restore --source=HEAD --staged --worktree utils.js"
pause

run "git status"
pause

run "cat utils.js"
echo
success "All changes discarded!"
pause

# -------------------------
announce "⏮️ 8. Restore from Specific Commit"

info "You can restore files from any commit:"
run "git log --oneline"
pause

info "Restore config.json from first commit:"
FIRST_COMMIT=$(git log --oneline | tail -1 | awk '{print $1}')
run "git restore --source=$FIRST_COMMIT config.json"
pause

run "git status"
pause

run "cat config.json"
echo
success "Restored to version from first commit!"
pause

info "Let's discard this change:"
run "git restore config.json"
pause

# -------------------------
announce "📂 9. Restore Multiple Files"

info "Modify multiple files:"
cat > app.js << 'EOF'
const config = require('./config.json');
const utils = require('./utils');

console.log(`Starting ${config.name} v${config.version}`);
console.log(`Port: ${config.port}`);
console.log(`Time: ${utils.formatDate(new Date())}`);
EOF

cat > utils.js << 'EOF'
function formatDate(date) {
  return 'MODIFIED';
}

module.exports = { formatDate };
EOF

run "git status"
pause

info "Restore all modified files:"
run "git restore ."
pause

run "git status"
echo
success "All files restored!"
pause

# -------------------------
announce "🎨 10. Restore Patterns"

info "Modify two JavaScript files and the JSON config:"
echo "// temporary debug" >> utils.js
echo "// temporary debug" >> app.js
echo " " >> config.json
run "git status --short"
pause

info "Restore only the .js files (quote the pattern so Git expands it, not the shell):"
run "git restore '*.js'"
run "git status --short"
success "Only config.json is still modified"
run "git restore ."
pause

# -------------------------
announce "🆚 11. Restore vs Checkout vs Reset"

echo "┌───────────────────┬────────────────────┬───────────────────┬────────────────────┐"
echo "│ Task              │ restore            │ checkout          │ reset              │"
echo "├───────────────────┼────────────────────┼───────────────────┼────────────────────┤"
echo "│ Discard changes   │ restore <file>     │ checkout -- <f>   │ reset --hard (*)   │"
echo "│ Unstage a file    │ restore --staged   │ -                 │ reset HEAD <f>     │"
echo "│ Switch branch     │ no: git switch     │ yes               │ no                 │"
echo "│ Clear intent      │ yes                │ overloaded        │ powerful, risky    │"
echo "└───────────────────┴────────────────────┴───────────────────┴────────────────────┘"
echo
echo "(*) reset --hard discards ALL files, not just one"
echo
info "More patterns, options and scenarios: see README.md"
pause

end_demo \
  "git restore is the modern way to restore files" \
  "git restore <file> discards working directory changes" \
  "git restore --staged <file> unstages files" \
  "Use --source to restore from specific commits/branches" \
  "Clearer and safer than old git checkout for files" \
  "Use git switch for branches, git restore for files"
