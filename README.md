# Teleport POC Lab

A complete proof-of-concept lab for Teleport cluster setup with 2 Auth servers, 2 Proxy servers, and 4 Node servers, all running in Docker containers.

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                  Teleport POC Lab                        │
├─────────────────────────────────────────────────────────┤
│                                                           │
│  ┌──────────────┐  ┌──────────────┐                      │
│  │   Auth 1     │  │   Auth 2     │  (HA - Replication) │
│  │  :3025       │  │  :3026       │                      │
│  └──────────────┘  └──────────────┘                      │
│        │                    │                             │
│        └────────┬───────────┘                             │
│                 │                                         │
│        ┌────────▼────────┐                                │
│        │  PostgreSQL DB  │  (Shared State)               │
│        │    (State)      │                                │
│        └────────────────┘                                 │
│                 │                                         │
│        ┌────────┴────────┐                                │
│        │                 │                                │
│  ┌──────────────┐  ┌──────────────┐                      │
│  │   Proxy 1    │  │   Proxy 2    │  (Load Balancing)   │
│  │ Web: 3080    │  │ Web: 3180    │                      │
│  │ SSH: 3023    │  │ SSH: 3123    │                      │
│  └──────────────┘  └──────────────┘                      │
│        │                 │                                │
│        └────────┬────────┘                                │
│                 │                                         │
│    ┌────────────┼────────────┐                            │
│    │            │            │                            │
│  ┌─▼────┐  ┌─▼────┐  ┌─▼────┐  ┌─▼────┐               │
│  │Node 1│  │Node 2│  │Node 3│  │Node 4│               │
│  │:3022 │  │:3122 │  │:3222 │  │:3322 │               │
│  └──────┘  └──────┘  └──────┘  └──────┘               │
│                                                          │
└──────────────────────────────────────────────────────────┘
```

## Components

- **2 Auth Servers**: Certificate Authority, User Management, RBAC
- **2 Proxy Servers**: Connection Entry Points, Web UI
- **4 Node Servers**: SSH Access Points
- **PostgreSQL**: Shared state and audit logs

## Getting Started

### Prerequisites

- Docker
- Docker Compose
- Make (optional, but recommended)

### Quick Start

1. **Build the lab:**
   ```bash
   cd /home/mgr/teleport-poclab
   make build
   ```

2. **Start all services:**
   ```bash
   make up
   ```

3. **Check status:**
   ```bash
   make status
   ```

4. **View logs:**
   ```bash
   make logs
   ```

### Access Points

After starting:

- **Proxy 1 Web UI**: http://localhost:3080
- **Proxy 2 Web UI**: http://localhost:3180
- **Auth 1**: localhost:3025
- **Auth 2**: localhost:3026
- **SSH via Proxy 1**: localhost:3023
- **SSH via Proxy 2**: localhost:3123

## Useful Commands

### Manage Services

```bash
# Start the lab
make up

# Stop the lab
make down

# View status
make status

# Clean up (remove volumes)
make clean

# Restart specific services
make restart-auth
make restart-proxy
make restart-nodes
```

### Access Containers

```bash
# Connect to Auth Server 1
make shell-auth1

# Connect to Proxy Server 1
make shell-proxy1

# Connect to Node 1
make shell-node1

# Connect to any Node
make shell-node2
make shell-node3
make shell-node4
```

### View Logs

```bash
# View all logs
make logs

# View specific service logs
make logs-auth1
make logs-proxy1
make logs-nodes
```

### Administrative Tasks

```bash
# List all nodes in the cluster
make list-nodes

# Test connectivity
make test-connectivity

# Get auth server info
make info
```

## Configuration

### Auth Server Config

Located at: [lab/config/auth.yaml](lab/config/auth.yaml)

- Database: PostgreSQL
- Authentication: Local with OTP
- Audit: Enabled
- Two Auth servers for HA

### Proxy Server Config

Located at: [lab/config/proxy.yaml](lab/config/proxy.yaml)

- Listens on port 3023
- Web UI on port 3080
- Tunnel on port 3024

### Node Server Config

Located at: [lab/config/node.yaml](lab/config/node.yaml)

- SSH on port 3022
- Reverse tunnel to Auth servers
- Enhanced session recording

## Networking

All services are connected via the `teleport-net` bridge network. Services can communicate by their container names.

## Persistence

Data is persisted in Docker volumes:

- `postgres_data`: PostgreSQL database
- `auth1_data`, `auth2_data`: Auth server state
- `proxy1_data`, `proxy2_data`: Proxy server state
- `node1_data` - `node4_data`: Node server state

## Troubleshooting

### Services not starting
```bash
# Check logs for specific service
docker-compose logs <service-name>

# Ensure ports are not in use
netstat -tlnp | grep 3080
```

### Database connection issues
```bash
# Verify PostgreSQL is running
make status | grep postgres

# Check PostgreSQL logs
docker-compose logs postgres
```

### Node not connecting to Auth
```bash
# Verify network connectivity
docker-compose exec node1 ping auth1

# Check node logs
docker-compose logs node1
```

## Clean Up

To remove all containers and volumes:

```bash
make clean
```

Or manually:

```bash
docker-compose down -v
```

## Notes

- This is a POC lab for testing and learning Teleport
- Not recommended for production use
- All services run as the `teleport` user for security
- Default credentials are set in environment variables
- Modify [docker-compose.yml](docker-compose.yml) for customization

## Additional Resources

- [Teleport Documentation](https://goteleport.com/docs/)
- [Teleport GitHub](https://github.com/gravitational/teleport)
- [Teleport Admin Guide](https://goteleport.com/docs/admin-guide/)
