#!/bin/bash
# Rehearsal helper: set up every example, then play every demo in order
cd "$(dirname "$0")/examples" || exit 1

# Setup all examples
for dir in */; do
  (cd "$dir" || exit 1; ./reset.sh > /dev/null 2>&1; ./setup.sh)
done

# Run demos in sequence
for dir in */; do
  (cd "$dir" && ./demo.sh)
done
