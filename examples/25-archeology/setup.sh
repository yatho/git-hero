#!/bin/bash
set -e
cd "$(dirname "$0")"
rm -rf .git src docs cart.js

git init -b main
# Keep the presenter scripts out of the demo repository
printf '%s\n' /setup.sh /demo.sh /reset.sh /README.md >> .git/info/exclude
git config user.name "Demo User"
git config user.email "yann-thomas@demo.fr"

# Commit as a given team member at a given date
commit_as() {
  GIT_AUTHOR_NAME="$1" GIT_AUTHOR_EMAIL="$2" GIT_AUTHOR_DATE="$3" \
  GIT_COMMITTER_NAME="$1" GIT_COMMITTER_EMAIL="$2" GIT_COMMITTER_DATE="$3" \
  git commit -q -m "$4"
}
ALICE="Alice Martin";  ALICE_MAIL="alice@shop.example"
BOB="Bob Dupont";      BOB_MAIL="bob@shop.example"
CHLOE="Chloé Bernard"; CHLOE_MAIL="chloe@shop.example"

# 1. Alice writes the cart
cat > cart.js << 'EOF'
#!/usr/bin/env node
// Shopping cart

function formatPrice(amount) {
  return amount.toFixed(2) + ' €';
}

function calculateTotal(items) {
  let total = 0;
  for (const item of items) {
    total += item.price * item.qty;
  }
  return total;
}

const cart = [
  { name: 'Keyboard', price: 39.99, qty: 1 },
  { name: 'Mouse', price: 19.98, qty: 1 }
];

console.log('Total: ' + formatPrice(calculateTotal(cart)));
EOF
git add cart.js
commit_as "$ALICE" "$ALICE_MAIL" "2026-01-05 10:00:00" "feat: shopping cart with total"

# 2. Bob adds VAT
cat > cart.js << 'EOF'
#!/usr/bin/env node
// Shopping cart
const VAT_RATE = 0.2;

function formatPrice(amount) {
  return amount.toFixed(2) + ' €';
}

function calculateTotal(items) {
  let total = 0;
  for (const item of items) {
    total += item.price * item.qty;
  }
  return total * (1 + VAT_RATE);
}

const cart = [
  { name: 'Keyboard', price: 39.99, qty: 1 },
  { name: 'Mouse', price: 19.98, qty: 1 }
];

console.log('Total: ' + formatPrice(calculateTotal(cart)));
EOF
git add cart.js
commit_as "$BOB" "$BOB_MAIL" "2026-01-12 14:30:00" "feat: add 20% VAT"

# 3. Chloé moves the sources to src/
mkdir -p src
git mv cart.js src/cart.js
commit_as "$CHLOE" "$CHLOE_MAIL" "2026-01-20 09:15:00" "chore: move sources to src/"

# 4. Bob extracts formatPrice into its own module (code moved between files)
cat > src/format.js << 'EOF'
function formatPrice(amount) {
  return amount.toFixed(2) + ' €';
}

module.exports = { formatPrice };
EOF
cat > src/cart.js << 'EOF'
#!/usr/bin/env node
// Shopping cart
const { formatPrice } = require('./format');
const VAT_RATE = 0.2;

function calculateTotal(items) {
  let total = 0;
  for (const item of items) {
    total += item.price * item.qty;
  }
  return total * (1 + VAT_RATE);
}

const cart = [
  { name: 'Keyboard', price: 39.99, qty: 1 },
  { name: 'Mouse', price: 19.98, qty: 1 }
];

console.log('Total: ' + formatPrice(calculateTotal(cart)));
EOF
git add src
commit_as "$BOB" "$BOB_MAIL" "2026-02-02 11:00:00" "refactor: extract formatPrice to its own module"

# 5. Bob re-indents everything with 4 spaces (whitespace only)
#    Must NOT be the original author (Alice), or blame -w would show the same person
cat > src/cart.js << 'EOF'
#!/usr/bin/env node
// Shopping cart
const { formatPrice } = require('./format');
const VAT_RATE = 0.2;

function calculateTotal(items) {
    let total = 0;
    for (const item of items) {
        total += item.price * item.qty;
    }
    return total * (1 + VAT_RATE);
}

const cart = [
    { name: 'Keyboard', price: 39.99, qty: 1 },
    { name: 'Mouse', price: 19.98, qty: 1 }
];

console.log('Total: ' + formatPrice(calculateTotal(cart)));
EOF
git add src/cart.js
commit_as "$BOB" "$BOB_MAIL" "2026-02-10 16:45:00" "style: reindent with 4 spaces"

# 6. Bob adds discount codes
cat > src/cart.js << 'EOF'
#!/usr/bin/env node
// Shopping cart
const { formatPrice } = require('./format');
const VAT_RATE = 0.2;

function calculateTotal(items, discount = 0) {
    let total = 0;
    for (const item of items) {
        total += item.price * item.qty;
    }
    total -= total * discount;
    return total * (1 + VAT_RATE);
}

const cart = [
    { name: 'Keyboard', price: 39.99, qty: 1 },
    { name: 'Mouse', price: 19.98, qty: 1 }
];

console.log('Total: ' + formatPrice(calculateTotal(cart)));
EOF
git add src/cart.js
commit_as "$BOB" "$BOB_MAIL" "2026-02-18 10:20:00" "feat: support discount codes"

# 7. Chloé "just rounds the totals"... to the euro instead of the cent (THE BUG)
cat > src/cart.js << 'EOF'
#!/usr/bin/env node
// Shopping cart
const { formatPrice } = require('./format');
const VAT_RATE = 0.2;

function calculateTotal(items, discount = 0) {
    let total = 0;
    for (const item of items) {
        total += item.price * item.qty;
    }
    total -= total * discount;
    return Math.round(total * (1 + VAT_RATE));
}

const cart = [
    { name: 'Keyboard', price: 39.99, qty: 1 },
    { name: 'Mouse', price: 19.98, qty: 1 }
];

console.log('Total: ' + formatPrice(calculateTotal(cart)));
EOF
git add src/cart.js
commit_as "$CHLOE" "$CHLOE_MAIL" "2026-03-03 17:05:00" "refactor: round totals"

# 8. Alice documents the cart
mkdir -p docs
cat > docs/cart.md << 'EOF'
# Cart

`calculateTotal(items, discount)` returns the total, VAT included, rounded to the cent.
EOF
git add docs
commit_as "$ALICE" "$ALICE_MAIL" "2026-03-10 09:30:00" "docs: describe the cart"

# 9. Bob adds a shipping fee (another function in the same file)
cat > src/cart.js << 'EOF'
#!/usr/bin/env node
// Shopping cart
const { formatPrice } = require('./format');
const VAT_RATE = 0.2;

function calculateTotal(items, discount = 0) {
    let total = 0;
    for (const item of items) {
        total += item.price * item.qty;
    }
    total -= total * discount;
    return Math.round(total * (1 + VAT_RATE));
}

function shippingFee(total) {
    return total > 50 ? 0 : 4.99;
}

const cart = [
    { name: 'Keyboard', price: 39.99, qty: 1 },
    { name: 'Mouse', price: 19.98, qty: 1 }
];

const total = calculateTotal(cart);
console.log('Total: ' + formatPrice(total));
console.log('Shipping: ' + formatPrice(shippingFee(total)));
EOF
git add src/cart.js
commit_as "$BOB" "$BOB_MAIL" "2026-03-15 15:00:00" "feat: add shipping fee"

echo "✅ Setup complete! 9 commits by 3 people, one hidden bug. Run ./demo.sh"
