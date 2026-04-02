# Hasura Query Performance Analyzer

A professional Vue.js application for analyzing and visualizing GraphQL query performance in Hasura, with integrated PostgreSQL execution plan visualization.

---

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Components](#components)
- [Quick Start](#quick-start)
- [Docker Deployment](#docker-deployment)
- [Project Structure](#project-structure)
- [Usage Guide](#usage-guide)
- [Development](#development)
- [Architecture](#architecture)

---

## 🎯 Overview

This tool helps developers analyze and optimize GraphQL queries in Hasura by:
- Fetching compiled SQL from Hasura's explain endpoint
- Retrieving PostgreSQL execution plans
- Visualizing query execution with interactive trees
- Providing performance recommendations
- Integrating with Dalibo's PostgreSQL Explain Visualizer

---

## ✨ Features

### Core Functionality
- **GraphQL to SQL Analysis** - See how Hasura compiles your GraphQL queries
- **Execution Plan Visualization** - Interactive tree-based display of PostgreSQL query plans
- **Performance Metrics** - Real-time cost, timing, and row count analysis
- **Smart Recommendations** - Automatic detection of slow queries, sequential scans, and optimization opportunities
- **Educational Tooltips** - Comprehensive explanations for users unfamiliar with database terminology

### Advanced Features
- **Dynamic Header Management** - Add multiple custom headers (authentication, role-based, etc.)
- **Dalibo Integration** - One-click export to advanced PostgreSQL visualizer
- **Tabbed Interface** - SQL, Execution Plan, Analysis, and Raw JSON views
- **Color-Coded Severity** - Visual indicators for query performance (green/yellow/red)
- **Database Terms Glossary** - Built-in help for understanding query plans

### UI/UX
- **Professional Design** - Clean, modern interface with gradient effects
- **Responsive Layout** - Works on desktop and mobile
- **Zero External Dependencies** - Pure Vue 3 components
- **Fast & Lightweight** - Optimized bundle size

---

## 🧩 Components

### 1. Query Visualizer (`query-visualizer/`)

Main Vue.js application with four core components:

#### **App.vue** - Main Application
- GraphQL query input
- Hasura endpoint configuration
- Dynamic header management (+/- buttons)
- API integration with Hasura endpoints
- Tabbed results display
- Dalibo integration button

#### **PlanVisualizer.vue** - Execution Plan Display
- Tree-based visualization wrapper
- Recursive plan rendering
- Collapsible nodes
- Summary statistics

#### **PlanNode.vue** - Individual Plan Node
- Displays single operation in execution plan
- Shows cost, rows, time, buffers
- Color-coded severity (seq scans, high cost)
- Tooltips for 15+ PostgreSQL operation types:
  - Sequential Scan, Index Scan, Index Only Scan
  - Bitmap scans, Hash Join, Nested Loop, Merge Join
  - Aggregate, Sort, Limit, Hash, Materialize
  - Unique, Gather, Gather Merge

#### **PerformanceAnalysis.vue** - Insights & Recommendations
- **Key Metrics Display**:
  - Total execution time
  - Query cost estimation
  - Rows processed
- **Issue Detection**:
  - Sequential scans on large tables
  - Missing indexes
  - Slow queries (>200ms)
  - Expensive operations (cost >1000)
- **Educational Content**:
  - "Understanding Query Performance" section
  - Database terms explained (cost, scans, joins, aggregates)
  - 6 optimization tips with examples
- **Visual Indicators**:
  - Color-coded metrics
  - Icon-based recommendations
  - Help tooltips throughout

---

### 2. Dalibo Visualizer (`dalibo.html`)

- Open-source PostgreSQL Explain Visualizer (PEV2)
- Advanced plan visualization with interactive diagrams
- Integrated via wrapper HTML for automatic data loading

**Integration Flow**:
```
Vue App → Store plan in localStorage → Open dalibo-wrapper.html →
Auto-inject data → Display in Dalibo visualizer
```

---

### 3. Docker Setup (`docker-analyzer/`)

Production-ready Docker configuration:

#### **Core Files**
- `Dockerfile` - Multi-stage build (Node.js → Nginx)
- `docker-compose.yml` - Service orchestration
- `nginx.conf` - Production web server config
- `.dockerignore` - Build optimization

#### **Convenience Scripts**
- `start.sh` - Automated setup with health checks
- `stop.sh` - Clean shutdown
- `Makefile` - Quick commands (build, up, down, logs)

#### **Documentation**
- `README.md` - Quick reference
- `SETUP.md` - Detailed deployment guide
- `ARCHITECTURE.md` - Technical architecture

**Features**:
- Final image size: ~40MB
- Health checks every 30s
- Auto-restart on failure
- Gzip compression
- Static asset caching
- Security headers configured

---

## 🚀 Quick Start

### Local Development

```bash
# Navigate to the visualizer
cd query-visualizer

# Install dependencies
npm install

# Start development server
npm run dev

# Open browser
open http://localhost:5174
```

### Docker Deployment

```bash
# Navigate to docker directory
cd docker-analyzer

# Quick start (recommended)
./start.sh

# Or using docker-compose
docker-compose up -d

# Access application
open http://localhost:3000
```


---

## 🐳 Docker Deployment

### Prerequisites
- Docker Desktop (macOS/Windows) or Docker Engine (Linux)
- Docker Compose

### Commands

```bash
# Build image
docker-compose build

# Start container
docker-compose up -d

# View logs
docker-compose logs -f

# Stop container
docker-compose down

# Rebuild from scratch
docker-compose build --no-cache && docker-compose up -d
```

### Configuration

**Change Port** (edit `docker-compose.yml`):
```yaml
ports:
  - "8080:80"  # Change 8080 to desired port
```

**Health Check**:
```bash
curl http://localhost:3000/health
```

---

## 📁 Project Structure

```
performance-check/
├── query-visualizer/              # Main Vue.js application
│   ├── src/
│   │   ├── App.vue               # Main app component
│   │   ├── main.js               # Vue entry point
│   │   ├── style.css             # Global styles
│   │   └── components/
│   │       ├── PlanVisualizer.vue      # Plan tree wrapper
│   │       ├── PlanNode.vue            # Individual node
│   │       └── PerformanceAnalysis.vue # Metrics & tips
│   ├── public/
│   │   ├── dalibo.html           # PostgreSQL visualizer
│   │   └── dalibo-wrapper.html   # Auto-load wrapper
│   ├── package.json
│   └── vite.config.js
│
├── docker-analyzer/               # Docker deployment
│   ├── Dockerfile                # Multi-stage build
│   ├── docker-compose.yml        # Orchestration
│   ├── nginx.conf                # Web server config
│   ├── start.sh                  # Quick start script
│   ├── stop.sh                   # Stop script
│   ├── Makefile                  # Convenience commands
│   ├── README.md                 # Docker quick reference
│   ├── SETUP.md                  # Deployment guide
│   └── ARCHITECTURE.md           # Technical details
│
├── dalibo.html                    # Standalone visualizer
└── README.md                      # This file
```

---

## 📖 Usage Guide

### 1. Configure Connection

```
Hasura Endpoint: https://your-hasura.com
```

### 2. Add Headers (Optional)

Click **[+]** to add authentication or role headers:
```
Header Name: x-hasura-admin-secret
Header Value: your-secret-key
```

### 3. Input GraphQL Query

```graphql
query GetUsers {
  users(where: {status: {_eq: "active"}}) {
    id
    name
    email
  }
}
```

### 4. Analyze

Click **"Analyze Query"** to fetch:
- Compiled SQL (from `/v1/graphql/explain`)
- Execution Plan (from `/v2/query`)

### 5. Review Results

**Tabs**:
- **SQL** - Compiled SQL query
- **Execution Plan** - Interactive tree visualization
- **Analysis** - Performance metrics and recommendations
- **Raw JSON** - Original execution plan data

### 6. Advanced Visualization (Optional)

Click **"Open in Dalibo Visualizer"** for:
- Advanced plan diagrams
- Cost breakdown charts
- Node-by-node analysis

---

## 🛠️ Development

### Tech Stack

- **Frontend**: Vue 3 (Composition API)
- **Build Tool**: Vite
- **Styling**: Pure CSS (no frameworks)
- **Deployment**: Docker + Nginx

### Build for Production

```bash
cd query-visualizer
npm run build

# Output in dist/
```

### Customize Styling

Edit `query-visualizer/src/style.css` for global styles or component-scoped styles in `.vue` files.

### Add New Features

1. Create component in `src/components/`
2. Import in `App.vue`
3. Test with `npm run dev`
4. Build with `npm run build`

---

## 🏗️ Architecture

### Data Flow

```
User Input (GraphQL Query)
    ↓
App.vue (handles API calls)
    ↓
Hasura API
    ├─ /v1/graphql/explain → SQL Query
    └─ /v2/query → Execution Plan (JSON)
    ↓
Components Render
    ├─ PlanVisualizer → Tree Display
    │   └─ PlanNode (recursive) → Individual Operations
    └─ PerformanceAnalysis → Metrics & Tips
```

### Docker Architecture

```
Multi-Stage Build
    ↓
Stage 1: node:20-alpine
    - Install dependencies
    - Build Vue app (npm run build)
    ↓
Stage 2: nginx:alpine
    - Copy dist/ → /usr/share/nginx/html
    - Configure Nginx for SPA
    - Add health check
    ↓
Final Image (~40MB)
    - Serves on port 80
    - Mapped to host port 3000
```

### Component Hierarchy

```
App.vue (Root)
├── Input Section
│   ├── Endpoint Input
│   ├── Headers Manager (dynamic)
│   └── GraphQL Query Textarea
├── Results Tabs
│   ├── SQL Tab
│   ├── Execution Plan Tab
│   │   └── PlanVisualizer
│   │       └── PlanNode (recursive)
│   │           ├── Cost, Rows, Time
│   │           ├── Tooltips
│   │           └── Child Nodes
│   ├── Analysis Tab
│   │   └── PerformanceAnalysis
│   │       ├── Metrics (Time, Cost, Rows)
│   │       ├── Recommendations
│   │       ├── Database Terms Guide
│   │       └── Optimization Tips
│   └── Raw JSON Tab
└── Dalibo Integration Button
```

---

## 🎓 Key Concepts

### Execution Plan Nodes

| Node Type | Description | Performance |
|-----------|-------------|-------------|
| **Seq Scan** | Reads every row in table | ❌ Slow for large tables |
| **Index Scan** | Uses index to find rows | ✅ Fast with proper indexes |
| **Index Only Scan** | Reads only from index | ✅ Very efficient |
| **Nested Loop** | Iterates through join | ⚠️ OK for small sets |
| **Hash Join** | Hash-based join | ✅ Good for large sets |
| **Merge Join** | Sorted merge | ✅ Fast on sorted data |

### Performance Metrics

- **Cost**: Estimated computational effort (lower is better)
- **Execution Time**: Actual runtime in milliseconds
- **Rows**: Number of rows processed
- **Buffers**: Data blocks read from cache/disk

---

## 📝 License

This project is for internal use. See your organization's license policy.

---

## 🤝 Support

For issues or questions:
1. Check component tooltips (hover over ⓘ icons)
2. Review the "Database Terms Explained" section in Analysis tab
3. Consult `docker-analyzer/SETUP.md` for deployment issues
4. Refer to `docker-analyzer/ARCHITECTURE.md` for technical details

---

**Built with ❤️ for Hasura developers**

