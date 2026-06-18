#!/bin/bash
# health-check.sh - Check health of Teleport POC Lab services

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

cd "$(dirname "$0")"

echo "🏥 Teleport POC Lab Health Check"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check Docker
if ! docker ps > /dev/null 2>&1; then
    echo -e "${RED}❌ Docker is not running${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Docker is running${NC}"

# Check containers
echo ""
echo "📦 Container Status:"
docker-compose ps --services | while read service; do
    status=$(docker-compose ps | grep $service | awk '{print $(NF)}')
    if [ -z "$status" ]; then
        echo -e "  ${RED}❌ $service: NOT RUNNING${NC}"
    elif echo "$status" | grep -q "Up"; then
        health=$(docker-compose ps | grep $service | awk '{print $(NF-1)}')
        if [ "$health" = "healthy" ] || [ "$(echo "$health" | grep -c unhealthy)" -eq 0 ]; then
            echo -e "  ${GREEN}✅ $service: $status${NC}"
        else
            echo -e "  ${YELLOW}⚠️  $service: $status (health: $health)${NC}"
        fi
    else
        echo -e "  ${YELLOW}⚠️  $service: $status${NC}"
    fi
done

# Check PostgreSQL
echo ""
echo "🗄️  Database Check:"
if docker-compose exec -T postgres pg_isready -U teleport > /dev/null 2>&1; then
    echo -e "  ${GREEN}✅ PostgreSQL is accepting connections${NC}"
    # Get DB size
    size=$(docker-compose exec -T postgres psql -U teleport -d teleport -t -c "SELECT pg_size_pretty(pg_database_size('teleport'));" 2>/dev/null)
    echo "  Database size: $size"
else
    echo -e "  ${RED}❌ PostgreSQL is not responding${NC}"
fi

# Check Auth servers
echo ""
echo "🔐 Auth Servers:"
for auth in auth1 auth2; do
    if docker-compose exec -T $auth teleport status > /dev/null 2>&1; then
        echo -e "  ${GREEN}✅ $auth is running${NC}"
    else
        echo -e "  ${RED}❌ $auth is not responding${NC}"
    fi
done

# Check Proxy servers
echo ""
echo "🌐 Proxy Servers:"
for proxy in proxy1 proxy2; do
    if docker-compose exec -T $proxy teleport status > /dev/null 2>&1; then
        echo -e "  ${GREEN}✅ $proxy is running${NC}"
    else
        echo -e "  ${RED}❌ $proxy is not responding${NC}"
    fi
done

# Check Node servers
echo ""
echo "🖥️  Node Servers:"
for node in node1 node2 node3 node4; do
    if docker-compose exec -T $node teleport status > /dev/null 2>&1; then
        echo -e "  ${GREEN}✅ $node is running${NC}"
    else
        echo -e "  ${RED}❌ $node is not responding${NC}"
    fi
done

# Try to list nodes if proxy is available
echo ""
echo "📋 Registered Nodes:"
if docker-compose exec -T proxy1 tctl nodes list > /dev/null 2>&1; then
    docker-compose exec -T proxy1 tctl nodes list 2>/dev/null || echo "  Unable to list nodes"
else
    echo "  Proxy server not ready for tctl commands"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Health check complete"
