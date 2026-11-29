#!/bin/bash
cd "$(dirname "$0")"
rm -rf .git hello.txt src git3-preview
echo "✅ Reset complete! Run ./setup.sh"
