# Docker Setup Guide - Hasura Query Analyzer

Complete guide for setting up and deploying the Hasura Query Analyzer using Docker.

## Prerequisites

1. **Docker**: Install Docker Desktop or Docker Engine
   - macOS: [Docker Desktop for Mac](https://docs.docker.com/desktop/install/mac-install/)
   - Windows: [Docker Desktop for Windows](https://docs.docker.com/desktop/install/windows-install/)
   - Linux: [Docker Engine](https://docs.docker.com/engine/install/)

2. **Docker Compose**: Included with Docker Desktop, or install separately on Linux

3. **Verify Installation**:
   ```bash
   docker --version
   docker-compose --version
   ```

## Quick Start

### Option 1: Using Docker Compose (Recommended)

```bash
# Navigate to the docker-analyzer directory
cd docker-analyzer

# Build and start the container
docker-compose up -d

# Access the application
open http://localhost:3000
```

### Option 2: Using Makefile

```bash
# Navigate to the docker-analyzer directory
cd docker-analyzer

# View available commands
make help

# Build and start
make build
make up
```

### Option 3: Using Docker CLI

```bash
# Build the image
docker build -t hasura-query-analyzer -f docker-analyzer/Dockerfile .

# Run the container
docker run -d -p 3000:80 --name query-analyzer hasura-query-analyzer

# Access the application
open http://localhost:3000
```

## Detailed Setup

### Step 1: Prepare the Environment

```bash
# Clone or navigate to the project
cd /path/to/performance-check

# Navigate to docker directory
cd docker-analyzer

# (Optional) Copy and customize environment variables
cp .env.example .env
```

### Step 2: Build the Docker Image

```bash
# Using docker-compose
docker-compose build

# Or using make
make build

# Or using docker directly
docker build -t hasura-query-analyzer -f Dockerfile ..
```

**Build Process:**
1. Uses Node.js 20 Alpine to build the Vue.js application
2. Installs dependencies with `npm ci`
3. Builds the production bundle with `npm run build`
4. Copies build artifacts to Nginx Alpine image
5. Configures Nginx for SPA routing

### Step 3: Start the Container

```bash
# Using docker-compose (detached mode)
docker-compose up -d

# Or with logs visible
docker-compose up

# Or using make
make up

# Or using docker directly
docker run -d \
  -p 3000:80 \
  --name query-analyzer \
  --restart unless-stopped \
  hasura-query-analyzer
```

### Step 4: Verify Deployment

```bash
# Check container status
docker-compose ps

# Or
docker ps | grep query-analyzer

# Check health
curl http://localhost:3000/health

# View logs
docker-compose logs -f query-analyzer
```

## Configuration Options

### Change Port

Edit `docker-compose.yml`:

```yaml
services:
  query-analyzer:
    ports:
      - "8080:80"  # Change 8080 to desired port
```

Or use environment variable:

```bash
# .env file
ANALYZER_PORT=8080
```

```yaml
# docker-compose.yml
ports:
  - "${ANALYZER_PORT:-3000}:80"
```

### Custom Container Name

Edit `docker-compose.yml`:

```yaml
container_name: my-custom-analyzer
```

### Resource Limits

Add resource constraints:

```yaml
services:
  query-analyzer:
    deploy:
      resources:
        limits:
          cpus: '0.5'
          memory: 512M
        reservations:
          cpus: '0.25'
          memory: 256M
```

## Managing the Container

### View Logs

```bash
# Follow logs
docker-compose logs -f

# Last 100 lines
docker-compose logs --tail=100

# Specific service
docker-compose logs -f query-analyzer
```

### Restart Container

```bash
# Using docker-compose
docker-compose restart

# Using make
make restart

# Using docker
docker restart query-analyzer
```

### Stop Container

```bash
# Using docker-compose
docker-compose down

# Using make
make down

# Using docker
docker stop query-analyzer
```

### Update Application

```bash
# Method 1: Rebuild and restart
docker-compose down
docker-compose build --no-cache
docker-compose up -d

# Method 2: Using make
make rebuild

# Method 3: Manual
docker stop query-analyzer
docker rm query-analyzer
docker build -t hasura-query-analyzer -f Dockerfile .. --no-cache
docker run -d -p 3000:80 --name query-analyzer hasura-query-analyzer
```

## Production Deployment

### AWS ECS

1. **Build and push to ECR**:
   ```bash
   # Login to ECR
   aws ecr get-login-password --region us-east-1 | \
     docker login --username AWS --password-stdin YOUR_ACCOUNT.dkr.ecr.us-east-1.amazonaws.com
   
   # Build
   docker build -t hasura-query-analyzer -f docker-analyzer/Dockerfile .
   
   # Tag
   docker tag hasura-query-analyzer:latest \
     YOUR_ACCOUNT.dkr.ecr.us-east-1.amazonaws.com/hasura-query-analyzer:latest
   
   # Push
   docker push YOUR_ACCOUNT.dkr.ecr.us-east-1.amazonaws.com/hasura-query-analyzer:latest
   ```

2. **Create ECS Task Definition** with the pushed image

3. **Create ECS Service** with the task definition

### Google Cloud Run

```bash
# Build and push to GCR
gcloud builds submit --tag gcr.io/YOUR_PROJECT/hasura-query-analyzer docker-analyzer/

# Deploy to Cloud Run
gcloud run deploy hasura-query-analyzer \
  --image gcr.io/YOUR_PROJECT/hasura-query-analyzer \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated
```

### Docker Swarm

```bash
# Initialize swarm (if not already)
docker swarm init

# Deploy stack
docker stack deploy -c docker-compose.yml analyzer-stack

# Check services
docker service ls

# Scale service
docker service scale analyzer-stack_query-analyzer=3
```

### Kubernetes

Create deployment YAML:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: query-analyzer
spec:
  replicas: 2
  selector:
    matchLabels:
      app: query-analyzer
  template:
    metadata:
      labels:
        app: query-analyzer
    spec:
      containers:
      - name: analyzer
        image: hasura-query-analyzer:latest
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: query-analyzer-service
spec:
  type: LoadBalancer
  ports:
  - port: 80
    targetPort: 80
  selector:
    app: query-analyzer
```

## Troubleshooting

### Container Exits Immediately

```bash
# Check logs
docker-compose logs query-analyzer

# Check if build succeeded
docker images | grep query-analyzer

# Rebuild without cache
docker-compose build --no-cache
```

### Port Already in Use

```bash
# Find what's using port 3000
lsof -i :3000

# Kill the process
kill -9 PID

# Or change port in docker-compose.yml
ports:
  - "3001:80"
```

### Cannot Connect to Docker Daemon

```bash
# macOS/Windows: Start Docker Desktop

# Linux: Start Docker service
sudo systemctl start docker

# Verify
docker ps
```

### Application Not Loading

```bash
# Check container is running
docker-compose ps

# Check health
curl http://localhost:3000/health

# Check Nginx logs inside container
docker-compose exec query-analyzer cat /var/log/nginx/error.log

# Check if files were copied correctly
docker-compose exec query-analyzer ls -la /usr/share/nginx/html
```

### Build Fails

```bash
# Clean Docker cache
docker system prune -a

# Rebuild
docker-compose build --no-cache

# Check disk space
df -h
```

## Performance Optimization

### Image Size

Current setup uses multi-stage builds for optimal size:
- Build stage: ~400MB (temporary)
- Final image: ~40MB (Nginx + static files)

### Caching Strategy

Nginx configured to cache:
- Static assets (JS, CSS, images): 1 year
- HTML files: no-cache
- Gzip compression enabled

### Health Checks

Health check runs every 30s to ensure container is responsive.

## Security Best Practices

1. **Run as non-root**: Nginx in Alpine runs as nginx user
2. **Minimal base image**: Alpine Linux reduces attack surface
3. **Security headers**: Configured in nginx.conf
4. **No sensitive data**: Don't include secrets in the image
5. **Regular updates**: Rebuild with latest base images

```bash
# Update base images
docker-compose pull
docker-compose build --pull
```

## Monitoring

### Container Metrics

```bash
# Resource usage
docker stats query-analyzer

# Container events
docker events --filter container=query-analyzer
```

### Application Logs

```bash
# Real-time logs
docker-compose logs -f --tail=100

# Export logs
docker-compose logs > analyzer-logs.txt
```

## Backup and Restore

Since this is a stateless application, no data backup is needed. Just keep:
1. Source code
2. Docker configuration files
3. Any custom .env files

## Next Steps

1. Access the application at `http://localhost:3000`
2. Configure your Hasura endpoint
3. Start analyzing queries!

For application usage instructions, see the main README in the `query-visualizer` directory.

