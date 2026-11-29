#!/bin/bash
cd "$(dirname "$0")"
rm -rf .git src docs cart.js
echo "✅ Reset complete! Run ./setup.sh"
