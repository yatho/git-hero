#!/bin/bash
cd "$(dirname "$0")"
if [ -d .git ]; then
  # Remove the extra worktrees created by the demo
  git worktree remove --force ../12-worktree-pr 2>/dev/null || true
  git worktree remove --force ../12-worktree-agent 2>/dev/null || true
  # Restore api-docs.js to its original content (main), discarding the demo's WIP
  git checkout -q -f main 2>/dev/null || true
fi
rm -rf .git
PARENT_DIR="$(dirname "$(pwd)")"
rm -rf "${PARENT_DIR}/12-worktree-pr" "${PARENT_DIR}/12-worktree-agent" 2>/dev/null || true
echo "✅ Reset complete!"
