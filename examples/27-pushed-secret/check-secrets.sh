#!/bin/bash
# Minimal pre-commit check used by the demo. In real projects, use a dedicated
# scanner such as gitleaks or trufflehog, plus your forge's secret scanning.
if git diff --cached --name-only | grep -qE '(^|/)\.env$'; then
  echo "❌ pre-commit: refusing to commit a .env file" >&2
  exit 1
fi
if git diff --cached -U0 | grep -qE '^\+.*(API_KEY|SECRET|TOKEN)[A-Z_]*='; then
  echo "❌ pre-commit: this commit seems to contain a secret" >&2
  exit 1
fi
exit 0
