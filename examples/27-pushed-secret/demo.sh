#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../../shared/demo-utils.sh"
cd "$SCRIPT_DIR"

start_demo "I Pushed a Secret" "Revoke, rewrite, and never again"

announce "😌 1. 'We Deleted It, We're Safe'"
run "ls config"
run "git log --oneline"
info "config/.env was deleted and is now in .gitignore"
pause

announce "😱 2. History Remembers"
run "git log --all --oneline -- config/.env"
LEAK_SHA=$(git log --all --format=%h --diff-filter=A -- config/.env)
run "git show $LEAK_SHA:config/.env"
error "The key is in the history... and it was pushed:"
run "git ls-remote origin"
warning "Everyone who cloned or fetched has a copy"
pause

announce "🔑 3. Step Zero: Revoke the Key"
echo "  1. Revoke / rotate the key at the provider     <- FIRST, right now"
echo "  2. Rewrite the history                         <- then"
echo "  3. Force push and ask everyone to re-clone     <- and coordinate"
warning "A pushed secret is a compromised secret. Rewriting history does not undo a leak."
pause

announce "✂️  4. Rewrite the History"
if git filter-repo --version > /dev/null 2>&1; then
  info "git filter-repo: the tool recommended by the Git project"
  run "git filter-repo --invert-paths --path config/.env --force"
  info "filter-repo removes the 'origin' remote on purpose, to avoid pushing by accident"
  run "git remote add origin ./origin.git"
else
  warning "git filter-repo is not installed (brew install git-filter-repo): falling back to filter-branch"
  export FILTER_BRANCH_SQUELCH_WARNING=1
  run "git filter-branch --index-filter 'git rm --cached --ignore-unmatch config/.env' --prune-empty -- main"
  # Drop the backup refs and the reflog so the old commits really disappear locally
  git update-ref -d refs/original/refs/heads/main
  git reflog expire --expire=now --all
  git gc --prune=now -q
fi
run "git log --oneline"
success "Every commit since the leak has a new hash, and 'chore: local config' is gone"
pause

announce "🚀 5. Force Push"
run "git push --force origin main"
run "git log --all --oneline -- config/.env"
success "Nothing left in our refs"
pause

announce "🕳️  6. But the Server Still Has It"
run "git --git-dir=origin.git cat-file -p $LEAK_SHA:config/.env"
warning "The old commit is unreferenced, not deleted. On a forge it can stay reachable by its hash"
warning "(forks, pull requests, caches): that's why step zero is revoking the key"
pause

announce "🛡️  7. Never Again: a pre-commit Hook"
if git_at_least 2.54; then
  info "Git 2.54+: hooks can be declared in the config"
  run "git config hook.secrets.event pre-commit"
  run "git config hook.secrets.command ./check-secrets.sh"
  run "git hook list pre-commit"
else
  info "Classic hook: a script in .git/hooks"
  run "cp check-secrets.sh .git/hooks/pre-commit"
fi
pause
echo 'WEATHER_API_KEY=DEMO-NOT-A-REAL-KEY-new' > config/.env
run "git add -f config/.env"
run "git commit -m 'chore: update local config'"
success "Commit refused: the secret never enters the history"
git restore --staged config/.env
rm -f config/.env
echo
info "In real projects: gitleaks or trufflehog in the hook, plus secret scanning on the forge"
pause

end_demo \
  "Deleting a file does not remove it from history" \
  "A pushed secret is compromised: revoke it first" \
  "git filter-repo rewrites history, then force push and re-clone" \
  "A pre-commit hook stops the next leak before it happens"
