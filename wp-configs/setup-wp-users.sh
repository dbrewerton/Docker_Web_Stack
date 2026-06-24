#!/bin/bash

# Configuration settings
DEV_USER="developer_user"
DEV_EMAIL="developer@yourdomain.com"
DEV_PASS="DevPass2026!!"

echo "🚀 Initiating Multi-Tier WordPress User Provisioning Pipeline..."

# 💻 1. DEVELOPMENT ENVIRONMENT (Full Administrator)
echo "--------------------------------------------------------"
echo "💻 Configuring Development Sandbox (http://dev.localhost)..."
sudo docker exec -it dev-wordpress wp user create "$DEV_USER" "$DEV_EMAIL" \
  --user_pass="$DEV_PASS" \
  --role=administrator \
  --allow-root

# 🧪 2. TESTING ENVIRONMENT (Full Administrator)
echo "--------------------------------------------------------"
echo "🧪 Configuring Testing Stack (http://test.localhost)..."
sudo docker exec -it test-wordpress wp user create "$DEV_USER" "$DEV_EMAIL" \
  --user_pass="$DEV_PASS" \
  --role=administrator \
  --allow-root

# 🚀 3. STAGING ENVIRONMENT (Full Administrator)
echo "--------------------------------------------------------"
echo "🚀 Configuring Staging Mirror (http://staging.localhost)..."
sudo docker exec -it staging-wordpress wp user create "$DEV_USER" "$DEV_EMAIL" \
  --user_pass="$DEV_PASS" \
  --role=administrator \
  --allow-root

# 🌐 4. LIVE PRODUCTION ENVIRONMENT (Restricted Author Role)
echo "--------------------------------------------------------"
echo "🌐 Configuring Live Production Site (http://prod.localhost)..."
sudo docker exec -it production-wordpress wp user create "$DEV_USER" "$DEV_EMAIL" \
  --user_pass="$DEV_PASS" \
  --role=author \
  --allow-root

echo "--------------------------------------------------------"
echo "✅ Security profile deployment complete!"
echo "Summary: '$DEV_USER' is an Admin on sandbox stacks, and a restricted Author on Production."
