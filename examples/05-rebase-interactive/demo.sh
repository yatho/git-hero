#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../../shared/demo-utils.sh"

# REBASE_LIVE=1 ./demo.sh  -> opens your real editor so you can edit the todo list on stage
# default                  -> the todo list and the reworded message are applied automatically

start_demo "Interactive Rebase" "Clean up commit history"

announce "📋 1. Messy Commit History"
run "git log --oneline"
error "WIP commits, typo fixes, unclear messages!"
pause

announce "🧹 2. The Actions"
echo "git rebase -i opens an editor with one line per commit:"
echo "  pick      = keep commit"
echo "  reword    = keep commit, change its message"
echo "  squash    = merge into previous, combine both messages"
echo "  fixup     = merge into previous, discard this message"
echo "  fixup -C  = merge into previous, keep THIS message"
echo "  drop      = remove commit"
pause

announce "✏️  3. Our Cleanup Plan (real hashes)"
plan_action() {
  case "$1" in
    "WIP: still working"|"typo fix"|"fix typo"|"fixup for filtering") echo "fixup   " ;;
    "feat: add complete functionality") echo "fixup -C" ;;
    "add filtering") echo "reword  " ;;
    *) echo "pick    " ;;
  esac
}
while IFS= read -r line; do
  sha="${line%% *}"; subject="${line#* }"
  echo "$(plan_action "$subject") $sha $subject"
done < <(git log --reverse --format='%h %s')
echo
info "Result: 3 commits - basic structure, complete functionality, filtering"
pause

announce "🔀 4. Execute the Rebase"
if [[ "${REBASE_LIVE:-0}" == "1" ]]; then
  warning "Edit the todo list exactly as shown above, then save and quit"
  run "git rebase -i --root"
else
  # Scripted editors: one rewrites the todo list, the other rewords 'add filtering'
  PLAN_EDITOR="$(git rev-parse --absolute-git-dir)/demo-plan-editor.sh"
  MSG_EDITOR="$(git rev-parse --absolute-git-dir)/demo-msg-editor.sh"
  cat > "$PLAN_EDITOR" << 'EOF'
#!/bin/bash
awk '
  /^pick .* (# )?WIP: still working$/              { sub(/^pick/, "fixup") }
  /^pick .* (# )?feat: add complete functionality$/ { sub(/^pick/, "fixup -C") }
  /^pick .* (# )?typo fix$/                        { sub(/^pick/, "fixup") }
  /^pick .* (# )?fix typo$/                        { sub(/^pick/, "fixup") }
  /^pick .* (# )?add filtering$/                   { sub(/^pick/, "reword") }
  /^pick .* (# )?fixup for filtering$/             { sub(/^pick/, "fixup") }
  { print }
' "$1" > "$1.tmp" && mv "$1.tmp" "$1"
EOF
  cat > "$MSG_EDITOR" << 'EOF'
#!/bin/bash
awk 'NR == 1 && $0 == "add filtering" { $0 = "feat: add filtering" } { print }' "$1" > "$1.tmp" && mv "$1.tmp" "$1"
EOF
  chmod +x "$PLAN_EDITOR" "$MSG_EDITOR"
  typewriter "git rebase -i --root"
  pause
  GIT_SEQUENCE_EDITOR="$PLAN_EDITOR" GIT_EDITOR="$MSG_EDITOR" git rebase -i --root
  rm -f "$PLAN_EDITOR" "$MSG_EDITOR"
  pause
fi
success "Rebase completed!"
pause

announce "✅ 5. Clean History"
run "git log --oneline --graph --all"
success "Now, you have readable commit history!"
pause

# announce "🧪 6. Bonus: Test Every Commit"
# info "--exec runs a command after each commit (tests, build...); the rebase stops on the first failure"
# run "git rebase --exec 'node todo.js' --root"
# pause

end_demo \
  "Interactive rebase cleans commit history" \
  "Use before merging to main/master" \
  "squash, fixup, fixup -C, reword, drop are key actions" \
  "--exec checks that every commit still works"
