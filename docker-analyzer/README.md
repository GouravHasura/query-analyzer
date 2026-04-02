# Hasura Query Analyzer - Docker Setup

This directory contains the Docker setup for the Hasura GraphQL Query Performance Analyzer.

## Quick Start

### 1. Build and Run

From this directory (`docker-analyzer`), run:

```bash
docker-compose up -d
```

### 2. Access the Application

Open your browser and navigate to:
```
http://localhost:3000
```

## Docker Commands

### Build the image
```bash
docker-compose build
```

### Start the container
```bash
docker-compose up -d
```

### Stop the container
```bash
docker-compose down
```

### View logs
```bash
docker-compose logs -f
```

### Restart the container
```bash
docker-compose restart
```

### Rebuild and restart
```bash
docker-compose up -d --build
```

## Configuration

### Change Port

To use a different port, edit `docker-compose.yml` and change the port mapping:

```yaml
ports:
  - "8080:80"  # Change 8080 to your desired port
```

### Environment Variables

You can add environment variables in the `docker-compose.yml` file:

```yaml
environment:
  - NODE_ENV=production
  - CUSTOM_VAR=value
```

## Production Deployment

### Using Docker

1. Build the image:
   ```bash
   docker-compose build
   ```

2. Push to a registry (optional):
   ```bash
   docker tag hasura-query-analyzer:latest your-registry/hasura-query-analyzer:latest
   docker push your-registry/hasura-query-analyzer:latest
   ```

3. Deploy to your server and run:
   ```bash
   docker-compose up -d
   ```

### Using Docker Standalone

If you prefer to use Docker without docker-compose:

```bash
# Build
docker build -t hasura-query-analyzer -f Dockerfile ..

# Run
docker run -d -p 3000:80 --name query-analyzer hasura-query-analyzer
```

## Architecture

- **Base Image**: `node:20-alpine` (build stage), `nginx:alpine` (production)
- **Build Process**: Multi-stage Docker build
  1. Stage 1: Install dependencies and build Vue.js app
  2. Stage 2: Serve static files with Nginx
- **Web Server**: Nginx (optimized for SPA)
- **Port**: 80 (internal), 3000 (external)

## Features

- Multi-stage build for optimized image size
- Nginx configured for SPA routing
- Gzip compression enabled
- Security headers configured
- Health check endpoint at `/health`
- Automatic restarts
- Efficient caching strategy

## Health Check

The container includes a health check that runs every 30 seconds:

```bash
# Check container health
docker-compose ps

# Manual health check
curl http://localhost:3000/health
```

## File Structure

```
docker-analyzer/
├── Dockerfile           # Multi-stage Docker build configuration
├── docker-compose.yml   # Docker Compose orchestration
├── nginx.conf          # Nginx server configuration
├── .dockerignore       # Files to exclude from build
└── README.md           # This file
```

## Troubleshooting

### Container won't start
```bash
# Check logs
docker-compose logs query-analyzer

# Check container status
docker-compose ps
```

### Port already in use
```bash
# Find process using port 3000
lsof -i :3000

# Or change the port in docker-compose.yml
```

### Application not loading
```bash
# Check if container is healthy
docker-compose ps

# Check nginx logs
docker-compose exec query-analyzer cat /var/log/nginx/error.log
```

### Rebuild from scratch
```bash
# Remove containers and volumes
docker-compose down -v

# Rebuild without cache
docker-compose build --no-cache

# Start fresh
docker-compose up -d
```

## Performance

The Docker image is optimized for:
- **Size**: Multi-stage build reduces final image size
- **Speed**: Nginx serves static files efficiently
- **Caching**: Static assets cached for 1 year
- **Compression**: Gzip enabled for all text-based content

## Security

Security features included:
- Runs as non-root user (Nginx default)
- Security headers configured
- No unnecessary packages in final image
- Alpine Linux base (minimal attack surface)

## Support

For issues or questions about the analyzer application itself, see the main project README.
For Docker-specific issues, check the logs and troubleshooting section above.

