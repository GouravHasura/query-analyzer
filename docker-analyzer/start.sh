#!/bin/bash

# Hasura Query Analyzer - Quick Start Script
# This script builds and starts the Docker container

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Hasura Query Analyzer - Docker Setup${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}Error: Docker is not running!${NC}"
    echo -e "${YELLOW}Please start Docker Desktop and try again.${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Docker is running${NC}"

# Check if docker-compose is available
if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}Error: docker-compose is not installed!${NC}"
    echo -e "${YELLOW}Please install docker-compose and try again.${NC}"
    exit 1
fi

echo -e "${GREEN}✓ docker-compose is installed${NC}"
echo ""

# Check if container is already running
if docker ps | grep -q hasura-query-analyzer; then
    echo -e "${YELLOW}Container is already running!${NC}"
    read -p "Do you want to restart it? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${BLUE}Stopping existing container...${NC}"
        docker-compose down
    else
        echo -e "${GREEN}Opening browser...${NC}"
        if command -v open &> /dev/null; then
            open http://localhost:3000
        elif command -v xdg-open &> /dev/null; then
            xdg-open http://localhost:3000
        else
            echo -e "${YELLOW}Please open http://localhost:3000 in your browser${NC}"
        fi
        exit 0
    fi
fi

# Build the image
echo -e "${BLUE}Building Docker image...${NC}"
if docker-compose build; then
    echo -e "${GREEN}✓ Build successful${NC}"
else
    echo -e "${RED}✗ Build failed${NC}"
    exit 1
fi

echo ""

# Start the container
echo -e "${BLUE}Starting container...${NC}"
if docker-compose up -d; then
    echo -e "${GREEN}✓ Container started${NC}"
else
    echo -e "${RED}✗ Failed to start container${NC}"
    exit 1
fi

echo ""

# Wait for container to be healthy
echo -e "${BLUE}Waiting for application to be ready...${NC}"
sleep 3

# Check health
MAX_RETRIES=10
RETRY_COUNT=0
while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
    if curl -s http://localhost:3000/health > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Application is healthy${NC}"
        break
    fi
    RETRY_COUNT=$((RETRY_COUNT+1))
    echo -e "${YELLOW}Waiting... ($RETRY_COUNT/$MAX_RETRIES)${NC}"
    sleep 2
done

if [ $RETRY_COUNT -eq $MAX_RETRIES ]; then
    echo -e "${RED}Warning: Health check failed, but container may still be starting${NC}"
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}✓ Setup Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "${BLUE}Application URL:${NC} http://localhost:3000"
echo ""
echo -e "${YELLOW}Useful Commands:${NC}"
echo -e "  View logs:    ${BLUE}docker-compose logs -f${NC}"
echo -e "  Stop:         ${BLUE}docker-compose down${NC}"
echo -e "  Restart:      ${BLUE}docker-compose restart${NC}"
echo -e "  Rebuild:      ${BLUE}docker-compose up -d --build${NC}"
echo ""

# Try to open browser
if command -v open &> /dev/null; then
    echo -e "${GREEN}Opening browser...${NC}"
    open http://localhost:3000
elif command -v xdg-open &> /dev/null; then
    echo -e "${GREEN}Opening browser...${NC}"
    xdg-open http://localhost:3000
else
    echo -e "${YELLOW}Please open http://localhost:3000 in your browser${NC}"
fi

