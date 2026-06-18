#!/bin/bash
# setup-user.sh - Create a test user in the Teleport cluster

if [ -z "$1" ]; then
    echo "Usage: ./setup-user.sh <username> [role]"
    echo ""
    echo "Example:"
    echo "  ./setup-user.sh alice admin"
    echo "  ./setup-user.sh bob user"
    echo ""
    echo "Available roles: admin, viewer, editor, auditor"
    exit 1
fi

USERNAME=$1
ROLE=${2:-user}

cd "$(dirname "$0")"

echo "👤 Creating user '$USERNAME' with role '$ROLE'..."

# Check if user already exists
if docker-compose exec -T auth1 tctl users list | grep -q "^$USERNAME"; then
    echo "❌ User '$USERNAME' already exists"
    exit 1
fi

# Create the user
docker-compose exec -T auth1 tctl users add "$USERNAME" --roles="$ROLE"

echo ""
echo "✅ User '$USERNAME' created successfully!"
echo ""
echo "📋 User Details:"
docker-compose exec -T auth1 tctl users list | grep "^$USERNAME"
echo ""
echo "Next steps:"
echo "  1. Reset the user's password: tctl users reset $USERNAME"
echo "  2. Or use interactive password prompt when user logs in"
