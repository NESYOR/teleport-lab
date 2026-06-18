# 🚀 Teleport POC Lab - Quick Start Guide

A complete, production-grade proof-of-concept setup for Teleport cluster with full HA support.

## 📋 What You Get

- **2 Auth Servers** - High availability certification authority
- **2 Proxy Servers** - Load-balanced entry points  
- **4 Node Servers** - SSH access nodes
- **PostgreSQL** - Shared distributed state
- **Docker** - Complete containerized setup

## ⚡ Quick Start (5 minutes)

### Step 1: Initialize the Lab

```bash
cd /home/mgr/teleport-poclab
./init-cluster.sh
```

This will:
- Build Docker images
- Start all 9 containers
- Wait for services to become healthy
- Display access URLs

### Step 2: Verify Everything is Running

```bash
./health-check.sh
```

All services should show "✅ healthy" status.

### Step 3: Access the Web UI

Open your browser:
- **Proxy 1**: http://localhost:3080
- **Proxy 2**: http://localhost:3180

## 🎯 Common Tasks

### View Cluster Status

```bash
# Using the script
make status

# Or docker-compose
docker-compose ps
```

### View Real-time Logs

```bash
# All services
make logs

# Specific service
docker-compose logs -f auth1
docker-compose logs -f proxy1
docker-compose logs -f node1
```

### Connect to Containers

```bash
# Shell into a container
make shell-auth1
make shell-proxy1
make shell-node1

# Or using docker-compose
docker-compose exec auth1 /bin/bash
```

### List Registered Nodes

```bash
docker-compose exec proxy1 tctl nodes list
```

### Create a Test User

```bash
# Create admin user
./setup-user.sh alice admin

# Create regular user
./setup-user.sh bob user
```

### Restart Services

```bash
# All services
make restart-all

# Specific services
make restart-auth
make restart-proxy
make restart-nodes
```

### Shutdown the Lab

```bash
# Keep data (volumes)
docker-compose down

# Remove everything (clean slate)
docker-compose down -v
```

## 🏗️ Architecture Overview

```
                    Teleport POC Lab
                    
    ┌─────────────────────────────────┐
    │  Auth Server (HA Pair)          │
    │  auth1:3025  &  auth2:3026      │
    └─────────────────────────────────┘
              │              │
              └──────┬───────┘
                     │
          ┌──────────▼──────────┐
          │   PostgreSQL DB     │
          │   State & Audit     │
          └──────────┬──────────┘
                     │
          ┌──────────▼──────────┐
       ┌──┴──────────────────────────┬──┐
       │     Proxy Servers (HA)      │  │
       │ proxy1:3023  proxy2:3123    │  │
       │ UI: 3080     UI: 3180       │  │
       └──┬──────────────────────────┬──┘
          │          │         │        │
    ┌─────▼─┐  ┌──────▼──┐ ┌──▼────┐ ┌──▼─────┐
    │Node 1 │  │ Node 2  │ │Node 3 │ │ Node 4 │
    │:3022  │  │ :3122   │ │:3222  │ │ :3322  │
    └───────┘  └─────────┘ └───────┘ └────────┘
```

## 🔌 Port Map

| Service | Port | Purpose |
|---------|------|---------|
| Auth1 | 3025 | Auth server API |
| Auth2 | 3026 | Auth server API (HA) |
| Proxy1 SSH | 3023 | SSH proxy |
| Proxy1 Web | 3080 | Web UI |
| Proxy2 SSH | 3123 | SSH proxy (HA) |
| Proxy2 Web | 3180 | Web UI (HA) |
| Node1 | 3022 | Node SSH |
| Node2 | 3122 | Node SSH |
| Node3 | 3222 | Node SSH |
| Node4 | 3322 | Node SSH |
| PostgreSQL | 5432 | Database (internal only) |

## 🛠️ Makefile Commands

From the root directory:

```bash
make help              # Show all commands
make init              # Initialize cluster
make up                # Start cluster
make down              # Stop cluster
make logs              # View logs
make status            # Check status
make health            # Health check
make clean             # Remove everything
make restart-all       # Restart all services
make setup-user        # Create test user
make list-nodes        # List nodes
```

## 📁 Project Structure

```
teleport-poclab/
├── docker-compose.yml        # Main orchestration
├── init-cluster.sh          # Setup script
├── health-check.sh          # Health check script
├── setup-user.sh            # User creation script
├── list-nodes.sh            # List nodes script
├── Makefile                 # Root commands
├── README.md                # Full documentation
├── QUICKSTART.md            # This file
└── lab/
    ├── build/
    │   ├── Dockerfile       # Base Teleport image
    │   ├── Dockerfile.node  # Node-specific image
    │   └── Makefile         # Lab-specific commands
    └── config/
        ├── auth.yaml        # Auth server config
        ├── proxy.yaml       # Proxy server config
        └── node.yaml        # Node server config
```

## 🐛 Troubleshooting

### Ports already in use

```bash
# Find what's using port 3080
lsof -i :3080

# Or change ports in docker-compose.yml
```

### Services not starting

```bash
# Check detailed logs
docker-compose logs auth1

# Restart specific service
docker-compose restart auth1

# Full rebuild
docker-compose down -v && docker-compose build --no-cache && docker-compose up -d
```

### Can't connect to database

```bash
# Verify PostgreSQL is running
docker-compose ps postgres

# Check postgres logs
docker-compose logs postgres

# Verify network connectivity
docker-compose exec auth1 ping postgres
```

### Nodes not connecting to auth

```bash
# Check node logs
docker-compose logs node1

# Verify network connectivity
docker-compose exec node1 ping auth1

# Check if auth is responding
docker-compose exec node1 ping auth1 -c 3
```

## 📚 Useful tctl Commands

Access the proxy container first:

```bash
docker-compose exec proxy1 /bin/bash
```

Then use tctl (Teleport Control) commands:

```bash
# List all nodes
tctl nodes list

# List all users
tctl users list

# Add a new user
tctl users add alice --roles=admin

# Modify a role
tctl edit role/admin

# Check cluster status
tctl status

# Get cluster info
tctl get cluster
```

## 🔐 Security Notes

- Default credentials are set in environment variables
- All services run as the `teleport` user
- Change default passwords before production use
- This is POC only - not for production

## 🚀 Next Steps

1. **Access Web UI**: http://localhost:3080
2. **Create admin account** via UI or `./setup-user.sh alice admin`
3. **Connect to nodes** using Teleport Web UI or `tsh` client
4. **Explore features**:
   - Session recording
   - Access control (RBAC)
   - Audit logs
   - Database access
   - Application access

## 📖 Learn More

- [Teleport Documentation](https://goteleport.com/docs/)
- [Teleport GitHub](https://github.com/gravitational/teleport)
- [Admin Guide](https://goteleport.com/docs/admin-guide/)
- [Quickstart Guide](https://goteleport.com/docs/quickstart/)

## 💬 Commands Reference

```bash
# Common tasks
./init-cluster.sh           # First-time setup
./health-check.sh           # Verify health
./setup-user.sh alice admin # Create user
./list-nodes.sh             # Show nodes
make logs                   # View all logs
make down                   # Stop everything
make clean                  # Full cleanup

# Advanced
docker-compose ps           # Show containers
docker-compose exec proxy1 tctl status
docker-compose restart auth1
docker-compose logs -f node1
```

---

**Ready to get started?**

```bash
./init-cluster.sh
```

That's it! Your Teleport POC lab is ready. 🎉
