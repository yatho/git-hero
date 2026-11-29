#!/bin/bash
set -e
cd "$(dirname "$0")"
rm -rf .git origin.git config app.js

git init -b main
# Keep the presenter scripts and the fake server out of the demo repository
printf '%s\n' /setup.sh /demo.sh /reset.sh /README.md /check-secrets.sh /origin.git/ >> .git/info/exclude
git config user.name "Demo User"
git config user.email "yann-thomas@demo.fr"

# 1. The app reads its API key from config/.env
mkdir -p config
cat > app.js << 'JS'
const fs = require('fs');
const env = fs.existsSync('config/.env') ? fs.readFileSync('config/.env', 'utf8') : '';
const key = (env.match(/WEATHER_API_KEY=(.*)/) || [])[1] || process.env.WEATHER_API_KEY;
console.log(key ? 'Weather API ready' : 'Missing WEATHER_API_KEY');
JS
echo '{ "city": "Paris" }' > config/app.json
git add app.js config/app.json
git commit -q -m "feat: weather app"

# 2. Oops: the local .env is committed (fake key, safe to show)
echo 'WEATHER_API_KEY=DEMO-NOT-A-REAL-KEY-7f3a9c' > config/.env
git add config/.env
git commit -q -m "chore: local config"

# 3. Life goes on
echo '{ "city": "Paris", "unit": "celsius" }' > config/app.json
git add config/app.json
git commit -q -m "feat: show temperatures in Celsius"

# 4. "Let's just delete it" (it stays in history!)
git rm -q config/.env
echo '.env' > config/.gitignore
git add config/.gitignore
git commit -q -m "chore: remove .env and ignore it"

# 5. More work
echo '{ "city": "Paris", "unit": "celsius", "days": 5 }' > config/app.json
git add config/app.json
git commit -q -m "feat: 5-day forecast"

# The shared server everybody pushes to
git init -q --bare -b main origin.git
git remote add origin ./origin.git
git push -q -u origin main

echo "✅ Setup complete! A secret was committed, deleted... and pushed. Run ./demo.sh"
