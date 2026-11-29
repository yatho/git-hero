#!/bin/bash
set -e
cd "$(dirname "$0")"
rm -rf .git hello.txt src git3-preview

git init -b main
# Keep the presenter scripts (and the Git 3.0 preview repo) out of the demo repository
printf '%s\n' /setup.sh /demo.sh /reset.sh /README.md /git3-preview/ >> .git/info/exclude
git config user.name "Demo User"
git config user.email "yann-thomas@demo.fr"

echo 'Hello, Git!' > hello.txt
git add hello.txt
git commit -q -m "feat: say hello"

mkdir -p src
cat > src/app.js << 'JS'
console.log(require('fs').readFileSync('hello.txt', 'utf8'));
JS
git add src
git commit -q -m "feat: print the greeting"

echo "✅ Setup complete! A tiny repository to open up. Run ./demo.sh"
