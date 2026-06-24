# Container Registry Workflow Strategy

This repository contains the complete production-grade configuration, automation scripts, and technical documentation for implementing an immutable container image management lifecycle using GitHub Container Registry (GHCR).

---

## 🏗️ Architecture Diagram

The diagram below illustrates the end-to-end continuous delivery pipeline, structural ownership boundaries, network-level validation barriers, and lifecycle management workflows established in this repository:

```
+-------------------------------------------------------------------------------------------------------------------------+
|                                                   LOCAL WORKSTATION                                                     |
|                                                                                                                         |
|  +------------------+      +-------------------+      +--------------------------------------------------------------+  |
|  |                  |      |                   |      | Docker Engine Daemon (Build Context Isolation)               |  |
|  |  Source Code     | ---> |   Dockerfile      | ---> |                                                              |  |
|  |  (app.js Node)   |      |  (Multi-Stage)    |      | Tag 1: ghcr.io/azwaluwu/container-registry-workflow:latest   |  |
|  |                  |      |                   |      | Tag 2: ghcr.io/azwaluwu/container-registry-workflow:1.0.0    |  |
|  +------------------+      +-------------------+      | Tag 3: ghcr.io/azwaluwu/container-registry-workflow:sha-XYZ  |  |
|                                                       +--------------------------------------------------------------+  |
+-------------------------------------------------------------------------------------------------------------------------+
                                                                                                  |
                                                                             Secure Network Layer | (TLS / Authenticated via 
                                                                                                  |  GitHub PAT scoped to write:packages)
                                                                                                  v
+-------------------------------------------------------------------------------------------------------------------------+
|                                            GITHUB CONTAINER REGISTRY (GHCR)                                             |
|                                                                                                                         |
|   +-----------------------------------------------------------------------------------------------------------------+   |
|   | Global OCI Package Distribution Boundary                                                                        |   |
|   |                                                                                                                 |   |
|   |  [ manifest list (multi-tag point to single digest) ] <--- Integrity Barrier (SHA-256 Validation Check)          |   |
|   |      ├── :latest (Environment Forward-Pointer)                                                                  |   |
|   |      ├── :1.0.0  (Semantic Release Immutable)                                                                   |   |
|   |      └── :sha-3a2ae6a (Commit-Traceable Hash)                                                                   |   |
|   |                                                                                                                 |   |
|   |  +-----------------------------------------------------------------------------------------------------------+  |   |
|   |  | Package Retention & Lifecycle Cleanup Engine                                                              |  |   |
|   |  | 🏢 Policy: Purge untagged container manifests & clear dangling layer commits older than 30 days.           |  |   |
|   |  +-----------------------------------------------------------------------------------------------------------+  |   |
|   +-----------------------------------------------------------------------------------------------------------------+   |
+-------------------------------------------------------------------------------------------------------------------------+
                                                                                                  |
                                                                             Secure Network Layer | (Authenticated via
                                                                                                  |  GitHub PAT scoped to read:packages)
                                                                                                  v
+-------------------------------------------------------------------------------------------------------------------------+
|                                              TARGET DEPLOYMENT SERVER / HOST                                            |
|                                                                                                                         |
|   +-----------------------------------------------------------------------------------------------------------------+   |
|   | Native Runtime Environment                                                                                      |   |
|   |                                                                                                                 |   |
|   |  +-----------------------+       +------------------------------------+       +------------------------------+  |   |
|   |  | Executed Pull Script  | ----> | Local Engine Layer Cache Check     | ----> | Running Container Instance   |  |   |
|   |  | (pull-and-run.sh)     |       | (Idempotent Lifecycle Enforcement) |       | Name: app-production         |  |   |
|   |  +-----------------------+       +------------------------------------+       | Binding Address: 0.0.0.0:3000|  |   |
|   +-----------------------------------------------------------------------------------------------------------------+   |
+-------------------------------------------------------------------------------------------------------------------------+

```

---

## 🚨 Problem Statement

Modern cloud-native engineering requires fast software iterations, but maintaining reliable target infrastructure demands strict configuration consistency. Standard deployment pipelines often suffer from structural friction due to:

* **Mutable Overwrites (`latest` Anti-Pattern):** Relying solely on a moving target tag like `:latest` makes rollback mechanisms fragile and introduces risk, as it obscures the explicit state of the underlying application code running at any given moment.
* **Lack of Code-to-Artifact Traceability:** Operating systems running decoupled containers make it difficult to trace running instances back to specific Git repository commits, increasing troubleshooting overhead during incidents.
* **Storage Bloat and Unbounded Costs:** High-frequency CI pipelines quickly generate hundreds of experimental images, leading to rapid storage exhaustion and unexpected infrastructure costs if retention policies are not enforced.
* **Rate-Limiting Bottlenecks:** Public image registries impose strict data orchestration quotas on free tiers, which can cause deployment blockages during sudden scaling events or infrastructure failovers.

---

## 🎯 Approach & Methodology

To address these challenges, this project builds a predictable, fully automated pipeline utilizing a robust architectural layout, multi-tag image deployment, and localized orchestration scripts:

1. **Deterministic Multi-Stage Compilation:** Configured an isolated, scratch-to-production runtime pattern that decouples target dependencies from production layers, decreasing attack surfaces and reducing image weight down to minimal distributions.
2. **Atomic Multi-Tagging Strategy:** Created an automated compilation engine that simultaneously provisions three categories of asset designations: a Semantic Version indicator for public releases, a high-precision Git cryptographic signature for complete traceability, and a rolling target tag for consistent system delivery.
3. **Automated Continuous Integration Scripts:** Engineered resilient Bash scripts that handle contextual Git inspections, cross-compilation layer generation, remote user validation barriers, dynamic environment updates, and continuous deployment tracking.
4. **Declarative Lifecycle Management:** Implemented clear retention policies directly within the registry to enforce automated image housecleaning and maintain cost efficiency without manual infrastructure work.

---

## 🛠️ Technical Stack & Rationales

| Component / Tool | Technology Choice | Engineering Rationale |
| --- | --- | --- |
| **Runtime Base Engine** | Node.js (Alpine Base Distribution) | Selected for its fast single-threaded performance and non-blocking event model. Using the `alpine` flavor keeps container footprints minimal ($<50\text{MB}$ base size), reducing network latency during scaling phases. |
| **Containerization** | Docker Engine & Multi-Stage Builds | Allows decoupling build environments from execution runtimes. This pattern produces clean binary layer distributions and ensures that dev tools do not leak into production, lowering security risks. |
| **Artifact Registry** | GitHub Container Registry (GHCR) | Selected over Docker Hub due to its generous free tier limits and native integration with the repository workspace. Authenticating via fine-grained Personal Access Tokens (PATs) simplifies pipeline security. |
| **Automation Layer** | POSIX Compliance Shell / Bash Scripts | Chosen to ensure predictable scripting control across standard Unix environments without relying on third-party orchestration agents. |

---

## 📋 Step-by-Step Implementation Ledger

### Step 1: Base Workdir Init & Directory Foundations

Establish folder layouts, initiate tracking control structures, and isolate code elements:

```bash
# Instantiate base filesystem architecture directory
mkdir -p container-registry-workflow
cd container-registry-workflow

# Initialize secure tracking controls structure
git init

```

### Step 2: Minimal Native App Layer Creation

Create a clean application layer using native APIs to keep execution pipelines free of external third-party package management noise:

```javascript
// File Name: app.js
const http = require('http');

const server = http.createServer((req, res) => {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({
        message: "Hello World! Container Registry Workflow Sukses Terjalan.",
        status: "Production",
        timestamp: new Date()
    }));
});

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});

```

### Step 3: Optimization of Multi-Stage Docker Engine Directives

Construct a highly optimized build file using multi-stage isolation to keep dev tools out of your final image production layers:

```dockerfile
# File Name: Dockerfile

# Stage 1: Dependency Validation & Context Preparation
FROM node:18-alpine AS builder
WORKDIR /app
COPY app.js .

# Stage 2: Minimal Production Runtime Assembly
FROM node:18-alpine
WORKDIR /app
COPY --from=builder /app/app.js .

EXPOSE 3000
CMD ["node", "app.js"]

```

Prevent internal tracking data structures and extraneous file items from entering the container assembly line:

```text
# File Name: .dockerignore
.git
README.md
build-and-tag.sh
pull-and-run.sh

```

Execute a checkpoint test compile to verify architecture validity:

```bash
docker build -t local-test-app .

```

### Step 4: Tagging Automation Setup & First Git Commit

To make code changes easily traceable, commit your work to Git before running the build automation script. This allows the tracking script to pull precise cryptographic signatures directly from your repository's commit history:

```bash
git add .
git commit -m "feat: setup app, dockerfile, and tagging strategy"

```

Create the build automation script to apply all three tags simultaneously:

```bash
#!/bin/bash
# File Name: build-and-tag.sh
set -e

# Variable Definitions
REGISTRY="ghcr.io"
USERNAME="azwaluwu" # Adjusted to target account handle identifier
IMAGE_NAME="container-registry-workflow"
VERSION="1.0.0"

# Dynamically query tracking history log for active execution signature hash
GIT_SHA=$(git rev-parse --short HEAD 2>/dev/null || echo "no-git")

FULL_IMAGE_PATH="$REGISTRY/$USERNAME/$IMAGE_NAME"

echo "🔨 Building and Tagging Image Profiles..."

# Compile multi-stage targets and simultaneously provision unique identifiers
docker build -t $FULL_IMAGE_PATH:latest \
             -t $FULL_IMAGE_PATH:$VERSION \
             -t $FULL_IMAGE_PATH:sha-$GIT_SHA .

echo "✅ Build Process Finalized. Generated Local Registry Profiles:"
docker images | grep $IMAGE_NAME

```

Provide runtime permissions and execute the script:

```bash
chmod +x build-and-tag.sh
./build-and-tag.sh

```

### Step 5: Verification of Authentication & Remote Push Actions

Authenticate against the network boundary using a GitHub Personal Access Token (PAT) configured with the `write:packages` scope:

```bash
# Execute local authorization challenge layer validation
echo "ghp_MOCK_TOKEN_PLACEHOLDER" | docker login ghcr.io -u azwaluwu --password-stdin

# Deliver compiled system images to storage location
docker push ghcr.io/azwaluwu/container-registry-workflow:latest
docker push ghcr.io/azwaluwu/container-registry-workflow:1.0.0
docker push ghcr.io/azwaluwu/container-registry-workflow:sha-3a2ae6a

```

### Step 6: Server Deployment Automation Setup

Create an execution script to handle continuous deployment routines on target infrastructure servers:

```bash
#!/bin/bash
# File Name: pull-and-run.sh
set -e

REGISTRY="ghcr.io"
USERNAME="azwaluwu"
IMAGE_NAME="container-registry-workflow"
TAG="latest"

FULL_IMAGE_PATH="$REGISTRY/$USERNAME/$IMAGE_NAME:$TAG"

echo "🔄 Pulling image target reference from OCI Registry..."
docker pull $FULL_IMAGE_PATH

echo "🛑 Deconstructing existing infrastructure workloads smoothly..."
docker rm -f app-production-container 2>/dev/null || true

echo "🚀 Activating container production workspace instances..."
docker run -d --name app-production-container -p 3000:3000 $FULL_IMAGE_PATH

echo "✅ Container running validation snapshot status:"
docker ps | grep app-production-container

```

Assign execution permissions and run the script:

```bash
chmod +x pull-and-run.sh
./pull-and-run.sh

```

---

## 📈 Detailed Tagging Strategy Documentation

To maintain high deployment reliability, this workflow implements a strict multi-tag structure for every built image:

1. **Semantic Versioning (SemVer) Tag (`:1.0.0`)**
* **Purpose:** Acts as an immutable release record for production workloads.
* **Use Case:** Used during planned releases to guarantee that the application configuration remains identical across all deployed environments.


2. **Git Commit SHA Hash Tag (`:sha-3a2ae6a`)**
* **Purpose:** Provides a direct, cryptographic link between the running container artifact and the exact commit in your source code repository.
* **Use Case:** Highly valuable during debugging sessions, allowing engineers to instantly pinpoint the code changes associated with a specific container build.


3. **Environment Target Tag (`:latest`)**
* **Purpose:** Functions as a dynamic pointer that always references the most recent stable build.
* **Use Case:** Simplifies infrastructure management by allowing orchestration tools to pull updates without requiring manual config edits.



---

## 🧹 Lifecycle & Storage Retention Configuration

To prevent storage bloat and efficiently manage container registry usage, a declarative lifecycle policy is enforced under the package settings interface:

1. Navigate to your user **Packages** tab profile page inside GitHub interface dashboard.
2. Drill directly into your `container-registry-workflow` target asset registry management window pane.
3. Select **Package Settings** from the configuration control options.
4. Locate the **Manage Retention & Automated Deletion Rules** section block.
5. Enable the following settings to optimize storage efficiency:
* **Prune Untagged Layer Manifests:** Automatically delete dangling reference blocks and untagged data layers within 24 hours of package replacement.
* **Time-Based Hash Eviction:** Set experimental untagged images or branch commit SHA artifacts to automatically expire and delete after 30 days.



---

## 🧠 Lessons Learned & Troubleshooting Discoveries

* **The Scope Permission Pitfall:** During initial testing, image uploads failed with a `denied` access error. This happened because the default GitHub authentication setup lacked the explicit `write:packages` permission scope, which is required to grant external terminal sessions authorization to write to GHCR.
* **Mismatched CLI Execution Subsystems:** Running the specialized Windows PowerShell initialization script (`.ps1`) within a POSIX Linux/WSL shell layer threw configuration syntax errors. This highlighted the importance of matching your automation scripts to the proper target terminal environment.
* **The Layer Caching Advantage:** Using multi-stage container builds drastically sped up subsequent compilations. Separating application logic from package dependencies allows the build engine to reuse cached layers, cutting down rebuild times.
