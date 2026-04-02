# Docker Architecture - Hasura Query Analyzer

## Overview

The Hasura Query Analyzer is containerized using a multi-stage Docker build and served via Nginx.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                        Docker Host                          │
│                                                             │
│  ┌───────────────────────────────────────────────────────┐ │
│  │         Container: hasura-query-analyzer              │ │
│  │                                                       │ │
│  │  ┌─────────────────────────────────────────────────┐ │ │
│  │  │              Nginx (Alpine)                     │ │ │
│  │  │                                                 │ │ │
│  │  │  Port: 80                                       │ │ │
│  │  │  Root: /usr/share/nginx/html                    │ │ │
│  │  │                                                 │ │ │
│  │  │  ┌─────────────────────────────────────┐       │ │ │
│  │  │  │    Static Files (Vue.js Build)      │       │ │ │
│  │  │  │                                     │       │ │ │
│  │  │  │  - index.html                       │       │ │ │
│  │  │  │  - assets/                          │       │ │ │
│  │  │  │    ├── app.js                       │       │ │ │
│  │  │  │    ├── app.css                      │       │ │ │
│  │  │  │    └── ...                          │       │ │ │
│  │  │  │  - dalibo.html                      │       │ │ │
│  │  │  │  - dalibo-wrapper.html              │       │ │ │
│  │  │  └─────────────────────────────────────┘       │ │ │
│  │  │                                                 │ │ │
│  │  └─────────────────────────────────────────────────┘ │ │
│  │                                                       │ │
│  │  Health Check: /health (every 30s)                   │ │
│  │  Network: analyzer-network (bridge)                  │ │
│  │                                                       │ │
│  └───────────────────────────────────────────────────────┘ │
│                            │                                │
│                            │ Port Mapping                   │
│                            │ 3000:80                        │
└────────────────────────────┼───────────────────────────────┘
                             │
                             ▼
                    http://localhost:3000
                             │
                             ▼
                    ┌─────────────────┐
                    │  Web Browser    │
                    │                 │
                    │  Vue.js SPA     │
                    │  ↓              │
                    │  Hasura API     │
                    └─────────────────┘
```

## Build Process

### Stage 1: Build (Node.js 20 Alpine)

```
┌─────────────────────────────────────────────┐
│      Build Stage (node:20-alpine)          │
│                                             │
│  1. Copy package.json & package-lock.json  │
│  2. Run npm ci (clean install)             │
│  3. Copy source files                      │
│     - src/                                 │
│     - public/                              │
│     - index.html                           │
│     - vite.config.js                       │
│  4. Run npm run build                      │
│  5. Output to dist/                        │
│                                             │
│  Size: ~400MB (discarded)                  │
└─────────────────────────────────────────────┘
                    │
                    │ Copy dist/ only
                    ▼
┌─────────────────────────────────────────────┐
│    Production Stage (nginx:alpine)         │
│                                             │
│  1. Copy dist/ → /usr/share/nginx/html     │
│  2. Copy nginx.conf                        │
│  3. Configure health check                 │
│  4. Expose port 80                         │
│                                             │
│  Final Size: ~40MB                         │
└─────────────────────────────────────────────┘
```

## File Structure

### Docker Files

```
docker-analyzer/
├── Dockerfile              # Multi-stage build definition
├── docker-compose.yml      # Orchestration configuration
├── nginx.conf             # Nginx server configuration
├── .dockerignore          # Build exclusions
├── .env.example           # Environment template
├── Makefile              # Convenience commands
├── start.sh              # Quick start script
├── stop.sh               # Stop script
├── README.md             # Quick reference
├── SETUP.md              # Detailed setup guide
└── ARCHITECTURE.md       # This file
```

### Container File System

```
/usr/share/nginx/html/      # Document root
├── index.html              # Vue app entry point
├── assets/
│   ├── index-[hash].js    # Application bundle
│   ├── index-[hash].css   # Styles
│   └── ...
├── dalibo.html            # PostgreSQL visualizer
└── dalibo-wrapper.html    # Wrapper for Dalibo

/etc/nginx/
└── conf.d/
    └── default.conf       # Custom nginx config

/var/log/nginx/            # Log files
├── access.log
└── error.log
```

## Network Flow

### User Request Flow

```
User Browser
    │
    │ HTTP GET http://localhost:3000
    │
    ▼
Docker Host (Port 3000)
    │
    │ Port mapping 3000:80
    │
    ▼
Nginx Container (Port 80)
    │
    │ Check route
    │
    ├─ / → index.html
    ├─ /dalibo.html → dalibo.html
    ├─ /health → health check response
    └─ /assets/* → static files (cached)
    │
    ▼
Response to Browser
```

### API Request Flow (from Browser)

```
Vue.js App (in Browser)
    │
    │ GraphQL Query
    │
    ▼
User's Hasura Instance
    │
    │ /v1/graphql/explain (SQL)
    │ /v2/query (Execution Plan)
    │
    ▼
Hasura Response
    │
    │ JSON Data
    │
    ▼
Vue.js App
    │
    │ Render Visualization
    │
    ▼
Display to User
```

## Components

### 1. Docker Container

- **Base Image**: `nginx:alpine`
- **Size**: ~40MB
- **Runtime**: Nginx web server
- **User**: nginx (non-root)
- **Restart Policy**: unless-stopped

### 2. Nginx Server

- **Port**: 80 (internal)
- **Configuration**: Custom SPA routing
- **Features**:
  - Gzip compression
  - Static file caching
  - Security headers
  - Health check endpoint
  - SPA fallback routing

### 3. Vue.js Application

- **Framework**: Vue 3 with Composition API
- **Bundler**: Vite
- **Components**:
  - App.vue (main)
  - PlanVisualizer.vue
  - PlanNode.vue
  - PerformanceAnalysis.vue
- **Build Output**: ES modules + CSS

### 4. Dalibo Visualizer

- **Type**: Static HTML
- **Purpose**: Advanced PostgreSQL plan visualization
- **Integration**: Via wrapper HTML and localStorage

## Resource Requirements

### Minimum

- **CPU**: 0.25 cores
- **Memory**: 128MB
- **Disk**: 100MB

### Recommended

- **CPU**: 0.5 cores
- **Memory**: 256MB
- **Disk**: 500MB (including logs)

### Build Requirements

- **CPU**: 1 core
- **Memory**: 1GB
- **Disk**: 2GB (temporary)

## Deployment Patterns

### Single Container (Development)

```
docker run -d -p 3000:80 hasura-query-analyzer
```

### Docker Compose (Standard)

```
docker-compose up -d
```

### Docker Swarm (Scaled)

```
docker service create \
  --name query-analyzer \
  --replicas 3 \
  --publish 3000:80 \
  hasura-query-analyzer
```

### Kubernetes (Production)

```yaml
apiVersion: apps/v1
kind: Deployment
spec:
  replicas: 2
  template:
    spec:
      containers:
      - name: analyzer
        image: hasura-query-analyzer
        resources:
          limits:
            memory: "256Mi"
            cpu: "500m"
```

## Security

### Image Security

- ✓ Minimal base image (Alpine)
- ✓ Multi-stage build (no build tools in final image)
- ✓ Non-root user
- ✓ No secrets in image
- ✓ Regular base image updates

### Nginx Security

- ✓ Security headers configured
- ✓ No directory listing
- ✓ MIME type sniffing disabled
- ✓ XSS protection enabled
- ✓ Frame options set

### Network Security

- ✓ Bridge network isolation
- ✓ No privileged ports required
- ✓ Health check monitoring
- ✓ Configurable port mapping

## Monitoring

### Health Checks

```bash
# Container health
docker inspect hasura-query-analyzer --format='{{.State.Health.Status}}'

# Endpoint health
curl http://localhost:3000/health
```

### Logs

```bash
# Application logs
docker-compose logs -f

# Nginx access logs
docker exec hasura-query-analyzer cat /var/log/nginx/access.log

# Nginx error logs
docker exec hasura-query-analyzer cat /var/log/nginx/error.log
```

### Metrics

```bash
# Resource usage
docker stats hasura-query-analyzer

# Container events
docker events --filter container=hasura-query-analyzer
```

## Scaling

### Horizontal Scaling

Multiple instances behind a load balancer:

```
Load Balancer (Port 80)
    │
    ├─ Instance 1 (Port 3001)
    ├─ Instance 2 (Port 3002)
    └─ Instance 3 (Port 3003)
```

### Vertical Scaling

Adjust resource limits:

```yaml
deploy:
  resources:
    limits:
      cpus: '1.0'
      memory: 512M
```

## Backup & Recovery

### What to Backup

- Source code (Git repository)
- Docker configuration files
- Custom .env files

### Recovery

```bash
# Pull latest code
git pull

# Rebuild
docker-compose build --no-cache

# Deploy
docker-compose up -d
```

## Performance Optimization

### Build Cache

- Layer caching for faster rebuilds
- Separate dependency installation from source copy
- Multi-stage build discards unused artifacts

### Runtime Performance

- Nginx static file serving
- Gzip compression (3-5x reduction)
- Long-term caching for assets
- Minimal image size (faster downloads)

### Network Optimization

- Keep-alive connections
- Gzip compression
- HTTP/2 support (if using HTTPS)
- CDN integration possible

## Troubleshooting Guide

### Build Issues

1. Check Docker daemon: `docker info`
2. Clear cache: `docker system prune -a`
3. Rebuild: `docker-compose build --no-cache`

### Runtime Issues

1. Check logs: `docker-compose logs -f`
2. Verify health: `curl http://localhost:3000/health`
3. Check resources: `docker stats`

### Network Issues

1. Verify port: `lsof -i :3000`
2. Check network: `docker network ls`
3. Inspect container: `docker inspect hasura-query-analyzer`

## Future Enhancements

- SSL/TLS support
- Custom domain configuration
- Rate limiting
- Request logging to external service
- Metrics export (Prometheus)
- Multiple replica support
- Auto-scaling configuration

