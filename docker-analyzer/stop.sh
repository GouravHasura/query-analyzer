#!/bin/bash

# Hasura Query Analyzer - Stop Script
# This script stops the Docker container

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Stopping Hasura Query Analyzer${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Check if container is running
if ! docker ps | grep -q hasura-query-analyzer; then
    echo -e "${YELLOW}Container is not running${NC}"
    exit 0
fi

# Stop the container
echo -e "${BLUE}Stopping container...${NC}"
if docker-compose down; then
    echo -e "${GREEN}✓ Container stopped successfully${NC}"
else
    echo -e "${RED}✗ Failed to stop container${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}✓ Cleanup Complete${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "${YELLOW}To start again, run:${NC} ${BLUE}./start.sh${NC}"
echo ""

