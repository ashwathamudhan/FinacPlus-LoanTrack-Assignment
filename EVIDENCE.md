# LoanTrack – Evidence Log

This document records genuine verification results and supporting screenshots.

## Stage 1 – Environment Setup

Status: Verification details to be recorded.

## Stage 2 – Git and GitHub

Status: In progress.

Evidence to capture:

- Git repository initialization
- Main and develop branches
- Feature branch
- Pull request and review comment
- Merge history

## Later Stages

Docker, database reliability, Kubernetes operations, automation and troubleshooting evidence will be added as each task is completed.

## Troubleshooting Records

Record actual problems, diagnostic commands, root causes and fixes. Do not fabricate failures or results.

# LoanTrack – Evidence

## Stage 3 – Application Development

### Git Branch

Branch: feature/three-tier-app

### Application Structure

- Frontend: HTML, CSS, JavaScript
- Backend: Python Flask
- Database: PostgreSQL

### Implemented Endpoints

- GET /loans
- POST /loans
- GET /healthz
- GET /readyz

### Verification

- Python syntax check: Pending
- JavaScript syntax check: Pending
- Database initialization: Pending Stage 5
- API integration tests: Pending Stage 5
- Frontend integration test: Pending Stage 5

### Evidence Files

- evidence/stage3-project-structure.png
- evidence/stage3-python-syntax.png

### Issues Encountered

Record actual errors, diagnosis, root cause and fix.
Do not invent troubleshooting incidents.

## Stage 4 – Docker and Containerization

### Docker Environment

- Docker version: 28.4.0
- Docker Engine verification: Successful
- Hello-world container execution: Successful

### Docker Image Build Results

| Component | Image                    | Image ID     | Size    |
| --------- | ------------------------ | ------------ | ------- |
| Backend   | loantrack-backend:1.0.0  | 442345f9e36d | 213 MB  |
| Frontend  | loantrack-frontend:1.0.0 | a6391593abfb | 92.6 MB |
| Database  | loantrack-db:1.0.0       | 39fec74ec9e3 | 420 MB  |

### Backend Containerization

- Implemented a multi-stage Docker build using Python 3.12 slim.
- Configured an isolated Python virtual environment.
- Verified non-root execution using appuser with UID and GID 10001.
- Configured a health check using the /healthz endpoint.
- Added a backend .dockerignore file.

### Frontend Containerization

- Created an Nginx-based frontend image.
- Configured reverse proxy routing from /api/ to the backend service.
- Configured a separate frontend health endpoint.
- Verified that the temporary frontend container was running and healthy.
- Used host port 8081 mapped to container port 80.

### Database Containerization

- Built a custom PostgreSQL 16 Alpine image.
- Configured SQL migration and seed initialization.
- Configured a database health check using pg_isready.
- Stopped and removed the temporary database test container.

### Integration Status

All three Docker images have been successfully built. Full application integration, service networking and persistent database storage will be configured and verified in Stage 5 using Docker Compose.

## Stage 6 - Database and Reliability Testing

### 6.1 Database Initialization

- Migration file:
- Seed file:
- Number of seeded records:

### 6.2 Database Connectivity

Command and output:

```text
Paste actual output
```

### 6.3 Health and Readiness Checks

- /healthz response:
- /readyz response:

### 6.4 Loan Creation Through UI

- Borrower name: Reliability Test User
- Loan amount: 750000
- Property city: Chennai

PostgreSQL verification:

```text
Paste actual SQL output
```

### 6.5 Database Failure Test

Command: docker compose stop db

- Health endpoint response:
- Readiness endpoint response:

### 6.6 Database Recovery Test

Command: docker compose start db

- Database status:
- Readiness response:
- Frontend recovery:

### 6.7 Backend Startup Retry and Backoff

Command: docker compose up -d --no-deps backend

Backend retry and recovery logs:

```text
Paste actual retry and recovery logs
```

### 6.8 Database Persistence Test

Commands:

- docker compose down
- docker compose up -d

Before:

```text
Paste actual SQL output
```

After:

```text
Paste actual SQL output
```

### 6.9 Volume Removal Test

Commands:

- docker compose down -v
- docker compose up -d

Result:

```text
Paste actual SQL output
```

Conclusion:
Describe whether the old records were removed and
the original seed records were recreated.

## Stage 8 - Kubernetes Configuration

### Namespace, ConfigMap and Secret

Commands:

```bash
kubectl get namespace loantrack
kubectl get configmap,secret -n loantrack
```

Output:

Paste actual terminal output here.

### Security

Database credentials are stored in a Kubernetes Secret.
The actual secret.yaml is excluded from Git.
Only secret.example.yaml with dummy values is committed.

### Kubernetes - PostgreSQL Deployment

#### Database Deployment and Pod

```bash
kubectl get deployment,pods -n loantrack
```

Output:
Paste actual output here.

#### Database Service

```bash
kubectl get svc -n loantrack
```

Output:
Paste actual output here.

#### Persistent Storage

```bash
kubectl get pvc -n loantrack
kubectl get pv
```

Output:
Paste actual output here.

#### Database Initialization

Paste relevant initialization logs and SELECT COUNT(\*)
query output here.

#### Design Decision

PostgreSQL uses a single-replica Deployment with a PVC.
The Recreate strategy avoids overlapping database instances
during Deployment updates. Persistent storage allows data
to survive Pod replacement.

### Kubernetes - Backend Deployment

#### Backend Pod and Service

```bash
kubectl get pods,svc -n loantrack
```

Output:
Paste actual terminal output here.

#### Database DNS Resolution

```bash
python -c "import socket; print(socket.gethostbyname('db'))"
```

Output:
Paste actual output here.

Fully qualified DNS name:
db.loantrack.svc.cluster.local

#### Database Connectivity

Paste the TCP connectivity test command and actual output.

#### Health and Readiness

Paste the /healthz and /readyz test commands and outputs.

#### Loans API

Paste the API test command and actual response.

#### Design Decision

The backend uses a RollingUpdate strategy with
maxSurge: 1 and maxUnavailable: 0.

Liveness checks process health, while readiness checks
database availability. A startup probe allows additional
time for application initialization.

## Kubernetes Application Functionality Testing

- Application access: `minikube service frontend -n loantrack --url`
- Initial database record count:
- Test borrower: Kubernetes Test User
- Loan amount: 450000
- Property city: Bengaluru
- Loan status: PENDING
- Record count after submission:
- PostgreSQL verification result:
- Browser refresh verification:
- Final test result:

### Evidence

- Kubernetes application screenshot
- New loan submission screenshot
- PostgreSQL query output
- Backend API logs

## Kubernetes DNS and Internal Connectivity Testing

### Database Service DNS

- Short DNS name: `db`
- Fully qualified DNS name: `db.loantrack.svc.cluster.local`
- Resolved ClusterIP:
- DNS verification result:

### Backend-to-Database Connectivity

- Source: Flask backend Pod
- Destination: Database Service
- Destination port: 5432
- TCP connection result:

### Frontend-to-Backend Connectivity

- Source: Nginx frontend Pod
- Destination: Backend Service
- Destination port: 5000
- Health endpoint result:
- Readiness endpoint result:
- Loan API result:
- Nginx reverse proxy result:

### Service Exposure

- Database: ClusterIP
- Backend: ClusterIP
- Frontend: NodePort
- Frontend NodePort: 30080

### Actual Terminal Outputs

Paste verified DNS, TCP connectivity and HTTP response outputs here.

### Kubernetes Horizontal Scaling Test

- Objective: Verify manual horizontal scaling.
- Component: Backend Deployment.
- Initial replicas: 1.
- Scale-up target: 3.
- Actual ready replicas: [Observed count]
- Backend Service endpoints: [Observed count]
- Application verification: [Observed result]
- Scale-down target: 1.
- Final ready replicas: [Observed count]
- Result: [PASS or FAIL]

Evidence:

- stage9-14-before-scaling.png
- stage9-15-backend-scaled-to-three.png
- stage9-16-replicaset-verification.png
- stage9-17-application-after-scaling.png
- stage9-18-backend-scaled-down.png

### D4 - Kubernetes Scaling and Load Balancing

- Backend scaled from 1 to 3 replicas.
- Total requests: 20.
- Successful requests: 20.
- HTTP status: 200 OK.
- Loan records returned: 6.

Request distribution:

- backend-6d5bdbdd69-jrbwz: 6 requests
- backend-6d5bdbdd69-btf8v: 7 requests
- backend-6d5bdbdd69-dn5dg: 7 requests

Result: PASS.
All three backend replicas served requests
through the Kubernetes backend Service.

### D4 - Kubernetes Operations

#### Backend Scaling and Load Balancing

#### Rolling Update and Rollback

#### Backend Pod Self-Healing

#### PostgreSQL Data Persistence

#### Final Kubernetes Resources

#### Database DNS and Connectivity Service name: db

Fully qualified DNS: db.loantrack.svc.cluster.local
Resolved IP: 10.104.26.213
Port: 5432
Connection result: Connected successfully

out put
PS C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack Assignment> Get-ChildItem .\k8s -Recurse -File | Select-Object FullName

FullName

---

C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack A...
C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack A...
C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack A...
C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack A...
C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack A...
C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack A...
C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack A...
C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack A...
C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack A...
C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack A...
C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack A...

PS C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack Assignment> minikube status
minikube
type: Control Plane
host: Running
kubelet: Running
apiserver: Running
kubeconfig: Configured

PS C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack Assignment> kubectl get deployments -n loantrack
NAME READY UP-TO-DATE AVAILABLE AGE
backend 1/1 1 1 20h
db 1/1 1 1 20h
frontend 1/1 1 1 20h
PS C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack Assignment> kubectl get pvc -n loantrack
NAME STATUS VOLUME CAPACITY ACCESS MODES STORAGECLASS VOLUMEATTRIBUTESCLASS AGE
db-pvc Bound pvc-2b7d6ea6-c760-4dab-b5e7-1d737b567413 1Gi RWO standard <unset> 20h
PS C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack Assignment> bash --version
GNU bash, version 5.2.21(1)-release (x86_64-pc-linux-gnu)
Copyright (C) 2022 Free Software Foundation, Inc.
License GPLv3+: GNU GPL version 3 or later <http://gnu.org/licenses/gpl.html>

This is free software; you are free to change and redistribute it.
There is NO WARRANTY, to the extent permitted by law.
PS C:\Users\Ashwath Amudhan C A\Desktop\Finacplus Dream Intern\FinacPlus LoanTrack Assignment

## Part E2 – Deployment Automation

### Deployment Script

- Script: `scripts/deploy.sh`
- Automation language: Bash
- Kubernetes environment: Minikube
- Container driver: Docker

### Clean Cluster Deployment

Command:

```bash
MINIKUBE_PROFILE=loantrack-final bash scripts/deploy.sh
```

Actual output:

[Paste successful deployment output here]

### Idempotency Verification

The deployment script was executed repeatedly against the same cluster.

| Verification | Before         | After          |
| ------------ | -------------- | -------------- |
| Deployments  | [Actual value] | [Actual value] |
| Services     | [Actual value] | [Actual value] |
| PVC UID      | [Actual UID]   | [Actual UID]   |
| Loan records | [Actual count] | [Actual count] |

Result: [Record the actual test result]

### Screenshots

- Clean cluster deployment
- Kubernetes resource verification
- Working LoanTrack application
- Idempotency verification
