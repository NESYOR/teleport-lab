#!/bin/bash
# START.sh - Quick reference for starting the Teleport POC Lab

cat << 'EOF'

╔════════════════════════════════════════════════════════════════════╗
║         TELEPORT POC LAB - QUICK START REFERENCE                  ║
╚════════════════════════════════════════════════════════════════════╝

🚀 GET STARTED IN 3 STEPS:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Step 1: Navigate to project
  $ cd /home/mgr/teleport-poclab

Step 2: Initialize the lab (builds images and starts services)
  $ ./init-cluster.sh
  
  This will:
  ✓ Build Docker images
  ✓ Start 9 containers
  ✓ Wait for services to be healthy
  ✓ Display access URLs

Step 3: Open Teleport Web UI
  Open in browser: http://localhost:3080
  
  You're now in the Teleport cluster!

📊 WHAT'S RUNNING:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✓ 2 Auth Servers (HA pair with shared PostgreSQL)
✓ 2 Proxy Servers (Load balanced access points)
✓ 4 Node Servers (Managed SSH endpoints)
✓ 1 PostgreSQL Database (Audit logs & state)

All running in Docker containers on your machine.

🌐 ACCESS POINTS:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Web UIs:
  • http://localhost:3080  ← Proxy 1 (use this)
  • http://localhost:3180  ← Proxy 2 (HA backup)

SSH Access:
  • localhost:3023  ← Proxy 1
  • localhost:3123  ← Proxy 2

🔧 HELPFUL COMMANDS:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

View status:
  $ make status

View logs:
  $ make logs              # All services
  $ make logs-auth1        # Specific service

Check health:
  $ ./health-check.sh

Create test user:
  $ ./setup-user.sh alice admin

List registered nodes:
  $ ./list-nodes.sh

Stop the cluster:
  $ make down

Full cleanup (remove volumes):
  $ make clean

📚 DOCUMENTATION:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Read these files (in order):
  1. INDEX.md          - Navigation guide
  2. QUICKSTART.md     - Extended quick start
  3. README.md         - Full documentation
  4. ARCHITECTURE.md   - Technical details

Or individual command guides:
  $ make help

🎓 WHAT YOU'LL FIND:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Once you open http://localhost:3080, you'll see:

✓ Cluster dashboard
✓ User management interface
✓ List of registered nodes
✓ Session recordings
✓ Audit logs
✓ Access control rules

You can:
  • Create users
  • Create roles & permissions
  • Connect to nodes
  • Monitor sessions
  • View audit logs

💡 TIPS:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

• First startup takes longer (building images)
• Subsequent starts are much faster
• Services should all show "healthy" after ~30 seconds
• Check ./health-check.sh if something seems wrong
• Web UI loads at: http://localhost:3080

🆘 TROUBLESHOOTING:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Something not working?

1. Check health:
   $ ./health-check.sh

2. View logs:
   $ make logs

3. Restart services:
   $ make restart-all

4. Complete reset:
   $ make clean
   $ ./init-cluster.sh

Need help? Read:
  $ cat README.md

📞 QUICK REFERENCE:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Status:      make status
Start:       make up
Stop:        make down
Logs:        make logs
Health:      ./health-check.sh
Users:       ./setup-user.sh
Nodes:       ./list-nodes.sh
Help:        make help

═════════════════════════════════════════════════════════════════════

Ready to start? Run:

  $ cd /home/mgr/teleport-poclab
  $ ./init-cluster.sh

Then open: http://localhost:3080

Happy clustering! 🚀

═════════════════════════════════════════════════════════════════════

EOF
