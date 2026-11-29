#!/bin/bash
set -e
cd "$(dirname "$0")"
rm -rf .git
git init -b main
# Keep the presenter scripts out of the demo repository
printf '%s\n' /setup.sh /demo.sh /reset.sh /README.md >> .git/info/exclude
git config user.name "Demo User"
git config user.email "yann-thomas@demo.fr"

git add . && git commit -m "feat: initial API docs generator"

# Create feature branch
git checkout -b feature/openapi
echo "// OpenAPI support" >> api-docs.js
git add api-docs.js && git commit -m "wip: OpenAPI format"

# Create PR review branch
git checkout main
git checkout -b pr-review
echo "// PR to review" >> api-docs.js
git add api-docs.js && git commit -m "feat: add examples"

# Back to the feature branch, with work in progress (not committed)
git checkout feature/openapi
cat >> api-docs.js << 'EOF2'
// TODO: export the docs as openapi.yaml (work in progress)
EOF2
echo "✅ Setup complete! You are on feature/openapi with uncommitted work. Run ./demo.sh"
