# AI Usage Disclosure

## Tool Used

ChatGPT (OpenAI)

## Purpose

AI assistance is being used to understand DevOps concepts, plan implementation steps, explain commands and configuration, and support troubleshooting and documentation.

## Verification

Commands, configurations and generated suggestions will be reviewed and tested locally before being considered complete.

## Responsibility

The project owner is responsible for understanding the implementation, verifying the results, and ensuring that the submitted evidence reflects actual work.

## Usage Log

### Stage 2 – Git and GitHub

AI assistance used for Git workflow guidance, repository documentation and explanation of version-control concepts.

Additional usage will be documented during later stages.

## Stage 4 – Docker and Containerization

**AI tool used:** ChatGPT

**Purpose of AI assistance:**

- Understanding Docker images, containers and Dockerfiles.
- Preparing a multi-stage Dockerfile for the Flask backend.
- Understanding non-root container execution.
- Preparing Nginx configuration and the frontend Dockerfile.
- Preparing the PostgreSQL Dockerfile and database initialization configuration.
- Understanding Docker health checks and .dockerignore files.
- Troubleshooting container name conflicts and host port binding errors.

**Manual implementation and verification:**

- Created Docker configuration files using VS Code.
- Executed Docker build commands using PowerShell.
- Verified the backend non-root user.
- Diagnosed the frontend port conflict using netstat and Windows port exclusion commands.
- Resolved the port conflict by switching the frontend host port from 8080 to 8081.
- Verified the frontend container health status.
- Built and inspected all three Docker images.

**Learning outcomes:**

Understood Docker build contexts, multi-stage builds, image tagging, container networking, port mapping, health checks, database initialization and basic container security.

| Database reliability testing | ChatGPT | Suggested database failure and recovery commands | Executed and verified the commands locally |
| Startup retry testing | ChatGPT | Suggested bypassing Compose dependencies | Verified actual backend retry and recovery logs |
| Volume persistence testing | ChatGPT | Explained named volume behavior | Compared database records before and after container recreation |

where AI was misleading !!

During the earlier stages, feature branches were merged
directly into main instead of develop. This caused the
Stage 6 feature branch to lack the application files.

The issue was identified when Docker Compose could not
find its configuration file. The integration branch was
synchronized, and the branching workflow was corrected
before continuing.

## Deployment Automation and Troubleshooting

**AI tool used:** ChatGPT

**Tasks assisted:**

- Bash deployment script development.
- Windows and WSL command compatibility.
- Kubernetes rollout troubleshooting.
- PostgreSQL volume permission troubleshooting.
- Deployment automation and idempotency testing.

**Suggestions accepted:**

- Ordered Kubernetes manifest deployment.
- Rollout status verification.
- Bash error handling.
- Separate Minikube profiles for safe testing.

**Changes made and reasons:**

- Adapted tool resolution for Windows and WSL compatibility.
- Added LF line-ending configuration for Bash scripts.
- Updated PostgreSQL volume configuration after observing permission errors during fresh cluster deployment.
- Selected Minikube-managed kubectl to address client and server version compatibility.

**AI limitations and corrections:**

The initial deployment configuration did not account for PostgreSQL volume ownership during first-time initialization. This was identified through an actual fresh-cluster deployment failure and PostgreSQL container logs. The configuration was subsequently revised to support non-root database initialization.
