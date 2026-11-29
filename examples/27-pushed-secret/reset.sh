#!/bin/bash
cd "$(dirname "$0")"
rm -rf .git origin.git config app.js
echo "✅ Reset complete! Run ./setup.sh"
