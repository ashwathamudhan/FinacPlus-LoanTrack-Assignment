
#!/usr/bin/env bash

set -euo pipefail

# Move to the project root
cd "$(dirname "${BASH_SOURCE[0]}")/.."

NAMESPACE="loantrack"
PROFILE="${MINIKUBE_PROFILE:-minikube}"
IMAGE_TAG="1.0.0"

# Support Linux tools and Windows executables
resolve_tool() {
    if grep -qi microsoft /proc/version 2>/dev/null; then
        if command -v "$1.exe" >/dev/null 2>&1; then
            command -v "$1.exe"
            return 0
        fi
    fi

    if command -v "$1" >/dev/null 2>&1; then
        command -v "$1"
    elif command -v "$1.exe" >/dev/null 2>&1; then
        command -v "$1.exe"
    else
        echo "Required tool not found: $1" >&2
        return 1
    fi
}

MINIKUBE="$(resolve_tool minikube)"

DOCKER="$(resolve_tool docker)"

mk() {
    "$MINIKUBE" -p "$PROFILE" "$@"
}

k() { 
    mk kubectl -- --context "$PROFILE" "$@"; 
    }

echo "======================================"
echo " LoanTrack Kubernetes Deployment"
echo "======================================"

# Verify local Secret file
if [[ ! -f k8s/secret.yaml ]]; then
    echo "ERROR: k8s/secret.yaml is missing."
    echo "Create it from k8s/secret.example.yaml."
    exit 1
fi

# Verify Docker is running
"$DOCKER" info >/dev/null

# Step 1: Start Minikube
echo "[1/8] Starting Minikube..."
mk start --driver=docker

# Step 2: Build application images
echo "[2/8] Building application images..."

mk image build -t "loantrack-db:$IMAGE_TAG" ./db
mk image build -t "loantrack-backend:$IMAGE_TAG" ./backend
mk image build -t "loantrack-frontend:$IMAGE_TAG" ./frontend

# Step 3: Create namespace
echo "[3/8] Applying namespace..."
k apply -f k8s/namespace.yaml

# Step 4: Apply configuration
echo "[4/8] Applying configuration and Secret..."
k apply -n "$NAMESPACE" -f k8s/configmap.yaml
k apply -n "$NAMESPACE" -f k8s/secret.yaml

# Step 5: Deploy PostgreSQL
echo "[5/8] Deploying PostgreSQL..."
k apply -n "$NAMESPACE" -f k8s/db-pvc.yaml
k apply -n "$NAMESPACE" -f k8s/db-service.yaml
k apply -n "$NAMESPACE" -f k8s/db-deployment.yaml

k rollout status deployment/db \
    -n "$NAMESPACE" --timeout=300s

# Step 6: Deploy backend
echo "[6/8] Deploying backend..."
k apply -n "$NAMESPACE" -f k8s/backend-service.yaml
k apply -n "$NAMESPACE" -f k8s/backend-deployment.yaml

k rollout status deployment/backend \
    -n "$NAMESPACE" --timeout=300s

# Step 7: Deploy frontend
echo "[7/8] Deploying frontend..."
k apply -n "$NAMESPACE" -f k8s/frontend-service.yaml
k apply -n "$NAMESPACE" -f k8s/frontend-deployment.yaml

k rollout status deployment/frontend \
    -n "$NAMESPACE" --timeout=300s

# Step 8: Verify resources
echo "[8/8] Verifying deployment..."
k get all -n "$NAMESPACE"
k get pvc -n "$NAMESPACE"

echo "======================================"
echo " LoanTrack deployed successfully!"
echo " Application URL:"
echo " Keep this terminal open on Windows."
echo "======================================"

mk service frontend -n "$NAMESPACE" --url
