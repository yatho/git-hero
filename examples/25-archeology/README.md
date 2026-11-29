# 25 - Code Archaeology

> Who broke `calculateTotal`, and when? Find it without reading the whole history.

**Time:** about 6-9 minutes on stage (estimate: time it in rehearsal)

## Quick Start
```bash
./setup.sh && ./demo.sh
```

## Scenario
A shopping cart written by three people over three months: a VAT change, a move to `src/`,
a function extracted to another file, a re-indentation commit, and a "refactor" that rounds
totals to the euro instead of the cent.

## Key Commands
```bash
git log -L :calculateTotal:src/cart.js --oneline -s   # history of one function
git log -S 'Math.round' --oneline                     # when a string appeared
git blame -w -L :calculateTotal src/cart.js           # ignore whitespace-only commits
git blame -C -C src/format.js                         # follow code moved between files
git log --oneline --follow -- src/cart.js             # follow renames
git last-modified                                     # Git 2.52+: last commit per file
```
