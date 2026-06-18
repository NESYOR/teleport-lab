# 🏗️ Teleport POC Lab Architecture

## Complete System Diagram

```
╔════════════════════════════════════════════════════════════════════════════════════╗
║                    TELEPORT PROOF-OF-CONCEPT LAB (9 SERVICES)                     ║
╠════════════════════════════════════════════════════════════════════════════════════╣
║                                                                                    ║
║                         ┌─────────── NETWORK: teleport-net ────────────┐          ║
║                         │                                               │          ║
║    ╔════════════════════════════════════════════════════════════════════════════╗ ║
║    ║                         COMPONENT LAYERS                            ║ ║
║    ╠════════════════════════════════════════════════════════════════════════════╣ ║
║    ║                                                                            ║ ║
║    ║  ┌─────────────────────── PERSISTENCE LAYER ──────────────────────┐      ║ ║
║    ║  │                                                                  │      ║ ║
║    ║  │  ╔════════════════════════════════════════════════════════════╗ │      ║ ║
║    ║  │  ║          PostgreSQL 15 (database:5432)                     ║ │      ║ ║
║    ║  │  ║  ┌──────────────────────────────────────────────────────┐ ║ │      ║ ║
║    ║  │  ║  │ • Teleport state (users, roles, certs)             │ ║ │      ║ ║
║    ║  │  ║  │ • Audit logs (all cluster activity)                │ ║ │      ║ ║
║    ║  │  ║  │ • Session recordings metadata                       │ ║ │      ║ ║
║    ║  │  ║  │ • OAuth tokens & credentials                       │ ║ │      ║ ║
║    ║  │  ║  │ • High Availability state (shared by auth1 & auth2)│ ║ │      ║ ║
║    ║  │  ║  └──────────────────────────────────────────────────────┘ ║ │      ║ ║
║    ║  │  ║  Volume: postgres_data (persistent)                      ║ │      ║ ║
║    ║  │  ║  Health: Monitored (pg_isready checks)                   ║ │      ║ ║
║    ║  │  ╚════════════════════════════════════════════════════════════╝ │      ║ ║
║    ║  └─────────────────────────────────────────────────────────────────┘      ║ ║
║    ║                                  │                                         ║ ║
║    ║  ┌─────────────────────────────────────────────────────────────────────┐  ║ ║
║    ║  │               CERTIFICATE AUTHORITY & BACKEND (HA)                 │  ║ ║
║    ║  │                                                                     │  ║ ║
║    ║  │  ┌──────────────────────┐      ┌──────────────────────┐            │  ║ ║
║    ║  │  │   AUTH SERVER 1      │      │   AUTH SERVER 2      │  (Replica) │  ║ ║
║    ║  │  │                      │      │                      │            │  ║ ║
║    ║  │  │ Listens: 0.0.0.0:3025       Listens: 0.0.0.0:3025 │            │  ║ ║
║    ║  │  │ Exposed: localhost:3025│     Exposed: localhost:302│            │  ║ ║
║    ║  │  │                      │      │                      │            │  ║ ║
║    ║  │  │ Functions:           │      │ Functions:           │            │  ║ ║
║    ║  │  │ • Certificate Auth   │      │ • Certificate Auth   │            │  ║ ║
║    ║  │  │ • User Management    │      │ • User Management    │            │  ║ ║
║    ║  │  │ • RBAC               │      │ • RBAC               │            │  ║ ║
║    ║  │  │ • Token Management   │      │ • Token Management   │            │  ║ ║
║    ║  │  │ • Audit Logger       │      │ • Audit Logger       │            │  ║ ║
║    ║  │  │                      │      │                      │            │  ║ ║
║    ║  │  │ Image: Dockerfile    │      │ Image: Dockerfile    │            │  ║ ║
║    ║  │  │ User: teleport       │      │ User: teleport       │            │  ║ ║
║    ║  │  │ Volume: auth1_data   │      │ Volume: auth2_data   │            │  ║ ║
║    ║  │  │ Health: ✓ Monitored  │      │ Health: ✓ Monitored  │            │  ║ ║
║    ║  │  └──────────────────────┘      └──────────────────────┘            │  ║ ║
║    ║  │           │                               │                        │  ║ ║
║    ║  └───────────────────────────────────────────────────────────────────┘  ║ ║
║    ║                           │                                             ║ ║
║    ║  ┌────────────────────────────────────────────────────────────────────┐ ║ ║
║    ║  │           REVERSE PROXY & ACCESS LAYER (LOAD BALANCED)            │ ║ ║
║    ║  │                                                                    │ ║ ║
║    ║  │  ┌──────────────────────┐     ┌──────────────────────┐           │ ║ ║
║    ║  │  │  PROXY SERVER 1      │     │  PROXY SERVER 2      │  (HA)    │ ║ ║
║    ║  │  │                      │     │                      │           │ ║ ║
║    ║  │  │ SSH Proxy:           │     │ SSH Proxy:           │           │ ║ ║
║    ║  │  │   0.0.0.0:3023       │     │   0.0.0.0:3023       │           │ ║ ║
║    ║  │  │   Exposed: 3023      │     │   Exposed: 3123      │           │ ║ ║
║    ║  │  │                      │     │                      │           │ ║ ║
║    ║  │  │ Web UI:              │     │ Web UI:              │           │ ║ ║
║    ║  │  │   0.0.0.0:3080       │     │   0.0.0.0:3080       │           │ ║ ║
║    ║  │  │   Exposed: 3080      │     │   Exposed: 3180      │           │ ║ ║
║    ║  │  │                      │     │                      │           │ ║ ║
║    ║  │  │ Tunnel (Rev.SSH):    │     │ Tunnel (Rev.SSH):    │           │ ║ ║
║    ║  │  │   0.0.0.0:3024       │     │   0.0.0.0:3024       │           │ ║ ║
║    ║  │  │   Internal only      │     │   Internal only      │           │ ║ ║
║    ║  │  │                      │     │                      │           │ ║ ║
║    ║  │  │ Image: Dockerfile    │     │ Image: Dockerfile    │           │ ║ ║
║    ║  │  │ User: teleport       │     │ User: teleport       │           │ ║ ║
║    ║  │  │ Volume: proxy1_data  │     │ Volume: proxy2_data  │           │ ║ ║
║    ║  │  │ Health: ✓ Monitored  │     │ Health: ✓ Monitored  │           │ ║ ║
║    ║  │  └──────────────────────┘     └──────────────────────┘           │ ║ ║
║    ║  │        │         │                  │         │                   │ ║ ║
║    ║  └────────┼─────────┼──────────────────┼─────────┼───────────────────┘ ║ ║
║    ║           │         │                  │         │                     ║ ║
║    ║  ┌────────────────────────────────────────────────────────────────────┐ ║ ║
║    ║  │              SSH NODES (MANAGED BY CLUSTER)                        │ ║ ║
║    ║  │                                                                    │ ║ ║
║    ║  │ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ │ ║ ║
║    ║  │ │ NODE 1      │ │ NODE 2      │ │ NODE 3      │ │ NODE 4      │ │ ║ ║
║    ║  │ │             │ │             │ │             │ │             │ │ ║ ║
║    ║  │ │ SSH: 3022   │ │ SSH: 3022   │ │ SSH: 3022   │ │ SSH: 3022   │ │ ║ ║
║    ║  │ │ Expo: 3022  │ │ Expo: 3122  │ │ Expo: 3222  │ │ Expo: 3322  │ │ ║ ║
║    ║  │ │             │ │             │ │             │ │             │ │ ║ ║
║    ║  │ │ Reverse     │ │ Reverse     │ │ Reverse     │ │ Reverse     │ │ ║ ║
║    ║  │ │ Tunnel to:  │ │ Tunnel to:  │ │ Tunnel to:  │ │ Tunnel to:  │ │ ║ ║
║    ║  │ │ auth1:3025 auth1:3025│ auth1:3025│ auth1:3025│ │ ║ ║
║    ║  │ │             │ │             │ │             │ │             │ │ ║ ║
║    ║  │ │ Image: Doc  │ │ Image: Doc  │ │ Image: Doc  │ │ Image: Doc  │ │ ║ ║
║    ║  │ │ User: tele  │ │ User: tele  │ │ User: tele  │ │ User: tele  │ │ ║ ║
║    ║  │ │ Vol: node*_ │ │ Vol: node*_ │ │ Vol: node*_ │ │ Vol: node*_ │ │ ║ ║
║    ║  │ │             │ │             │ │             │ │             │ │ ║ ║
║    ║  │ │ Health: ✓   │ │ Health: ✓   │ │ Health: ✓   │ │ Health: ✓   │ │ ║ ║
║    ║  │ └─────────────┘ └─────────────┘ └─────────────┘ └─────────────┘ │ ║ ║
║    ║  │                                                                    │ ║ ║
║    ║  └────────────────────────────────────────────────────────────────────┘ ║ ║
║    ║                                                                          ║ ║
║    ╚══════════════════════════════════════════════════════════════════════════╝ ║
║                         │                                                      ║
║                         └─────────── teleport-net Bridge ────────────────────  ║
║                                                                                ║
╚════════════════════════════════════════════════════════════════════════════════════╝
```

## Data Flow

```
                              CLIENT
                                │
                    ┌───────────┴───────────┐
                    │                       │
              SSH Connection          Web Browser
                    │                       │
         ┌──────────▼────────────┐  ┌──────▼──────────┐
         │ SSH Proxy (3023|3123) │  │ Web UI (3080|3180)
         └──────────┬────────────┘  └──────┬──────────┘
                    │                       │
                    └───────────┬───────────┘
                                │
                    ┌───────────▼────────────┐
                    │ Proxy (Authentication │
                    │ & Routing Logic)      │
                    └───────────┬────────────┘
                                │
                    ┌───────────▼─────────────┐
                    │ Auth Server            │
                    │ (Validation & Authn)   │
                    └───────────┬─────────────┘
                                │
                    ┌───────────▼─────────────┐
                    │ PostgreSQL             │
                    │ (State & Audit Logs)   │
                    └────────────────────────┘
```

## Service Communication Matrix

```
                 Auth1    Auth2    Proxy1   Proxy2   Node1    Node2    Node3    Node4
Auth1            -        3025     3025     3025     Tunnel   Tunnel   Tunnel   Tunnel
Auth2            3025     -        3025     3025     Tunnel   Tunnel   Tunnel   Tunnel
Proxy1           3025     3025     -        -        -        -        -        -
Proxy2           3025     3025     -        -        -        -        -        -
Node1            Tunnel   Tunnel   3024     3024     -        -        -        -
Node2            Tunnel   Tunnel   3024     3024     -        -        -        -
Node3            Tunnel   Tunnel   3024     3024     -        -        -        -
Node4            Tunnel   Tunnel   3024     3024     -        -        -        -
```

## Volume Persistence

```
HOST FILESYSTEM                    DOCKER VOLUMES                  CONTAINER PATHS
                                   
                          ┌─────────────────────────┐
                          │   postgres_data         │ ←────────→ /var/lib/postgresql/data
                          └─────────────────────────┘
                          
                          ┌─────────────────────────┐
                          │   auth1_data            │ ←────────→ /var/lib/teleport
                          └─────────────────────────┘
                          
                          ┌─────────────────────────┐
                          │   auth2_data            │ ←────────→ /var/lib/teleport
                          └─────────────────────────┘
                          
                          ┌─────────────────────────┐
                          │   proxy1_data           │ ←────────→ /var/lib/teleport
                          └─────────────────────────┘
                          
                          ┌─────────────────────────┐
                          │   proxy2_data           │ ←────────→ /var/lib/teleport
                          └─────────────────────────┘
                          
                          ┌─────────────────────────┐
                          │   node1_data ... node4_ │ ←────────→ /var/lib/teleport
                          │   data                  │
                          └─────────────────────────┘
```

## High Availability Flow

```
                    ┌─────────────────┐
                    │   Client SSH    │
                    └────────┬────────┘
                             │
              ┌──────────────┴──────────────┐
              │                             │
         ┌────▼────┐                  ┌────▼────┐
         │ Proxy 1 │                  │ Proxy 2 │ (Auto-failover)
         └────┬────┘                  └────┬────┘
              │                             │
              │        ┌──────────┬─────────┘
              │        │          │
              │ ┌──────▼──────────▼───┐
              │ │  Auth Server (HA)   │
              │ │  ┌─────┐  ┌─────┐  │
              │ │  │ A1  │  │ A2  │  │ (Both active, share state)
              │ │  └────┬┘  └┬────┘  │
              │ │       │    │       │
              │ │    ┌──┴────┴──┐    │
              │ │    │PostgreSQL│    │
              │ │    │  (Shared)│    │
              │ │    └──────────┘    │
              │ └────────────────────┘
              │
         ┌────▼─────┬─────────┬────────┐
         │           │         │        │
      ┌──▼──┐   ┌───▼──┐ ┌───▼──┐ ┌──▼──┐
      │Node1│   │Node2 │ │Node3 │ │Node4│
      └─────┘   └──────┘ └──────┘ └─────┘
```

## Startup Sequence

```
1. PostgreSQL starts
   - Initializes database
   - Waits for connections
   
2. Auth Servers (auth1, auth2) start
   - Connect to PostgreSQL
   - Initialize CA certificates
   - Load user & role data
   - Start API listeners
   
3. Proxy Servers start
   - Connect to Auth servers
   - Initialize reverse proxy
   - Start SSH listener
   - Start Web UI
   
4. Node Servers start
   - Establish reverse tunnels to Auth
   - Register with cluster
   - Wait for connections
   
5. Health checks pass
   - All services report "healthy"
   - Ready for client connections
```

---

This architecture provides:
- ✅ **High Availability**: Multi-auth, multi-proxy with automatic failover
- ✅ **Scalability**: Easy to add more nodes, proxies, or auth servers
- ✅ **Isolation**: Each component in separate container with clear responsibilities
- ✅ **Persistence**: All data persisted in volumes, survives container restarts
- ✅ **Monitoring**: Health checks on all services with automatic recovery
