#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../../shared/demo-utils.sh"
cd "$SCRIPT_DIR"

# The plugins live in local folders: allow the file:// transport for this demo only
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=protocol.file.allow GIT_CONFIG_VALUE_0=always

start_demo "Git Submodules" "Version-pin external dependencies"

announce "📋 1. What Are Submodules?"
info "Submodules let you include other git repositories at specific commits"
pause

announce "🔍 2. View Submodules"
run "git submodule status"
run "cat .gitmodules"
pause

announce "📂 3. Submodule Structure"
run "ls -la plugins/"
info "Each submodule is a separate git repository"
pause

announce "🔄 4. Update a Submodule"
info "Meanwhile, the math plugin team releases v1.1 (adds divide)..."
(
  cd external-repos/plugin-math
  cat > index.js << 'EOF2'
module.exports = {
  name: 'Math Plugin',
  add: (a, b) => a + b,
  subtract: (a, b) => a - b,
  multiply: (a, b) => a * b,
  divide: (a, b) => a / b
};
EOF2
  git add index.js && git commit -q -m "feat: add divide (v1.1)" && git tag v1.1
)
run "git submodule update --remote plugins/math"
run "git status"
info "Main repo sees the submodule pointing to a new commit"
run "git diff --submodule=log"
run "git commit -am 'chore: bump math plugin to v1.1'"
success "The new plugin version is pinned in our history"
pause

announce "📦 5. Clone Workflow"
echo "When cloning a repo with submodules:"
echo "  git clone --recursive <url>"
echo "Or after cloning:"
echo "  git submodule update --init --recursive"
pause

announce "⚠️  6. Common Pitfalls"
warning "Submodules are in detached HEAD state"
warning "Must cd into submodule to commit changes"
info "Requires extra steps compared to normal files"
pause

end_demo \
  "Submodules pin external repos to specific commits" \
  "Use --recursive when cloning" \
  "More complex than regular files but powerful"
