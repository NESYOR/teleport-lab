#!/bin/bash
# init-cluster.sh - Initialize Teleport POC Lab

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

echo "🚀 Initializing Teleport POC Lab..."
echo ""

# Check if Docker is running
if ! docker ps > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker and try again."
    exit 1
fi

# Check if docker-compose is available
if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed."
    exit 1
fi

echo "✅ Docker is running"
echo ""

# Build images
echo "📦 Building Docker images..."
docker-compose build --no-cache
echo "✅ Images built successfully"
echo ""

# Remove old containers if they exist
echo "🧹 Cleaning up old containers..."
docker-compose down -v 2>/dev/null || true
echo "✅ Old containers removed"
echo ""

# Start services
echo "▶️  Starting Teleport cluster..."
docker-compose up -d
echo "✅ Services started"
echo ""

# Wait for services to be healthy
echo "⏳ Waiting for services to be healthy (30s)..."
sleep 5

RETRY=0
while [ $RETRY -lt 6 ]; do
    if docker-compose exec -T postgres pg_isready -U teleport > /dev/null 2>&1; then
        echo "✅ PostgreSQL is ready"
        break
    fi
    echo "  Waiting for PostgreSQL... ($((RETRY+1)}/6)"
    sleep 5
    RETRY=$((RETRY+1))
done

RETRY=0
while [ $RETRY -lt 6 ]; do
    if docker-compose exec -T auth1 teleport status > /dev/null 2>&1; then
        echo "✅ Auth servers are ready"
        break
    fi
    echo "  Waiting for Auth servers... ($((RETRY+1)}/6)"
    sleep 5
    RETRY=$((RETRY+1))
done

echo "⏳ Waiting for nodes to connect (20s)..."
sleep 20

echo ""
echo "════════════════════════════════════════════════════════"
echo "        ✨ Teleport POC Lab Started Successfully ✨"
echo "════════════════════════════════════════════════════════"
echo ""
echo "📊 Cluster Status:"
docker-compose ps
echo ""
echo "🌐 Web Access:"
echo "  • Proxy 1: http://localhost:3080"
echo "  • Proxy 2: http://localhost:3180"
echo ""
echo "🔗 SSH Access:"
echo "  • Proxy 1: localhost:3023"
echo "  • Proxy 2: localhost:3123"
echo ""
echo "🔐 Auth Servers:"
echo "  • Auth 1: localhost:3025"
echo "  • Auth 2: localhost:3026"
echo ""
echo "📝 Useful commands:"
echo "  • View logs:       docker-compose logs -f"
echo "  • List nodes:      docker-compose exec proxy1 tctl nodes list"
echo "  • Shell access:    docker-compose exec auth1 /bin/bash"
echo "  • Stop cluster:    docker-compose down"
echo "  • Clean up:        docker-compose down -v"
echo ""
echo "📚 Next steps:"
echo "  1. Wait for all services to show 'healthy' status"
echo "  2. Open http://localhost:3080 in your browser"
echo "  3. Create a user account or use tctl commands"
echo "  4. Connect to nodes using tsh or Teleport UI"
echo ""
echo "✅ Setup complete!"
