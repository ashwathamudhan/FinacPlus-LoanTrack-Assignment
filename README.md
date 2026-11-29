# LoanTrack – DevOps & SRE Assignment

LoanTrack is a three-tier loan management application built for the FinacPlus DevOps internship technical assignment. It demonstrates containerization, Kubernetes orchestration, persistent storage, reliability testing and automated deployment.

## Application Preview

![LoanTrack dashboard](readme-assets/dashboard.jpg)

Users can create loan records and view existing loans through a simple web dashboard. New records are stored in PostgreSQL.

## Architecture

![Three-tier Kubernetes architecture](readme-assets/architecture.jpeg)

The browser communicates with Nginx, which serves the frontend and proxies API requests to Flask. Flask communicates with PostgreSQL through an internal service. PostgreSQL uses a PersistentVolumeClaim (PVC) to retain data across pod replacements.

## Tools & Technologies

| Layer | Technology |
|---|---|
| Frontend | HTML, CSS, JavaScript, Nginx |
| Backend | Python, Flask |
| Database | PostgreSQL |
| Containers | Docker, Docker Compose |
| Orchestration | Kubernetes, Minikube, kubectl |
| Automation | Bash |
| Version control | Git, GitHub |
| Development | Windows 11, VS Code, Docker Desktop |

## Project Structure

```text
.
├── frontend/          # UI, Nginx configuration and Dockerfile
├── backend/           # Flask API, database connection and Dockerfile
├── db/                # PostgreSQL initialization and Dockerfile
├── k8s/               # Deployments, Services, ConfigMap, Secret template, PVC
├── scripts/deploy.sh  # Deployment automation
├── compose.yaml       # Local three-tier deployment
├── .env.example       # Environment variable template
├── BRANCHING.md       # Git workflow
├── EVIDENCE.md        # Testing and troubleshooting evidence
└── AI_USAGE.md        # AI assistance disclosure
```

## Getting Started

**Prerequisites:** Git, Docker with Compose v2, Minikube, kubectl and Bash. On Windows, start Docker Desktop before running the commands.

Clone the repository:

```bash
git clone https://github.com/ashwathamudhan/FinacPlus-LoanTrack-Assignment.git
cd FinacPlus-LoanTrack-Assignment
```

### Option 1 – Docker Compose

Run from the project root using PowerShell:

```powershell
Copy-Item .env.example .env
```

Edit `.env` with your local database configuration before starting the application.

```powershell
docker compose up -d --build
docker compose ps
```

Open [http://localhost:8081](http://localhost:8081).

Stop the application without deleting its database volume:

```powershell
docker compose down
```

### Option 2 – Kubernetes with Minikube

Create a local Secret configuration from the template (PowerShell):

```powershell
Copy-Item k8s/secret.example.yaml k8s/secret.yaml
```

Edit the local Secret file with your database credentials. Keep the credentials consistent with the application's configuration.

Run the deployment automation from the project root using Bash (on Windows, use a Bash environment that can access the Windows Docker, Minikube and kubectl executables):

```bash
bash scripts/deploy.sh
```

Verify the deployment using PowerShell:

```powershell
kubectl get deployments,pods,services,pvc -n loantrack
minikube service frontend -n loantrack --url
```

Use the Minikube profile/context selected by the deployment script. If using a named profile, pass `-p <profile>` to Minikube and `--context <profile>` to kubectl. Open the returned URL in a browser. On Windows with the Docker driver, keep the service tunnel terminal open.

## Application Endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/` | Loan management dashboard |
| GET | `/api/loans` | Retrieve loan records |
| POST | `/api/loans` | Create a loan record |
| GET | `/healthz` | Liveness check |
| GET | `/readyz` | Readiness check |

## Reliability & Security

- Backend pod self-healing and manual scaling from one to three replicas.
- Rolling update to `v2` and successful rollback to `1.0.0`.
- PostgreSQL persistence using a 1 Gi PVC.
- Non-root runtime users for all three application containers.
- Internal ClusterIP services for backend and database; NodePort for frontend.
- ConfigMap and Secret-based configuration; local credential files excluded from Git.

## Final Results

| Verification | Observed result |
|---|---|
| Kubernetes deployments | All three ready (1/1 each) |
| Database storage | PVC Bound, 1 Gi |
| Loan creation and retrieval | Successful; seven records in final test |
| Health and readiness | `OK` and `{"status":"ready"}` |
| Pod replacement | Backend recovered automatically |
| Database persistence | Six records retained after database pod deletion |
| Deployment automation | Successful deployment and application access |

![Successful loan creation](readme-assets/loan-created.jpg)

![Final Kubernetes and API verification](readme-assets/kubernetes-verification.jpg)

## Documentation

- [Evidence and troubleshooting](EVIDENCE.md)
- [Git branching workflow](BRANCHING.md)
- [AI usage disclosure](AI_USAGE.md)

---

If you found this project useful, consider giving the repository a ⭐.
