#!/bin/bash
# Get list of nodes and test connectivity

cd "$(dirname "$0")"

echo "🖥️  Teleport Nodes in Cluster"
echo "════════════════════════════════════════"
echo ""

if docker-compose exec -T proxy1 tctl nodes list > /dev/null 2>&1; then
    docker-compose exec -T proxy1 tctl nodes list
else
    echo "❌ Unable to list nodes - proxy not ready"
    echo ""
    echo "Try running:"
    echo "  ./init-cluster.sh    # Initialize the lab"
    echo "  ./health-check.sh    # Check service health"
    exit 1
fi

echo ""
echo "════════════════════════════════════════"
echo ""
echo "To connect to a node:"
echo "  tsh ssh root@<node-name>"
echo ""
echo "Example:"
echo "  tsh ssh root@node1"
