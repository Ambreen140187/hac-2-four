# Phase IV: Local Kubernetes Deployment Guide

## Overview

This guide walks you through deploying the Todo Chatbot application on a local Minikube Kubernetes cluster using Helm Charts, following the spec-driven agentic DevOps workflow.

## Prerequisites

### 1. Install Docker Desktop

1. Download Docker Desktop from: https://www.docker.com/products/docker-desktop/
2. Install and start Docker Desktop
3. Verify installation:
   ```bash
   docker --version
   docker ps
   ```

### 2. Install Minikube

**Windows (using Chocolatey):**
```bash
choco install minikube
```

**Windows (using winget):**
```bash
winget install minikube
```

**Manual Download:**
- Download from: https://minikube.sigs.k8s.io/docs/start/
- Add to PATH

Verify: `minikube version`

### 3. Install kubectl

**Windows (using Chocolatey):**
```bash
choco install kubernetes-cli
```

**Windows (using winget):**
```bash
winget install kubectl
```

Verify: `kubectl version --client`

### 4. Install Helm

**Windows (using Chocolatey):**
```bash
choco install kubernetes-helm
```

**Windows (using winget):**
```bash
winget install Helm.Helm
```

Verify: `helm version`

### 5. Install kubectl-ai (Optional - for AI-assisted operations)

```bash
kubectl krew install ai
```

Or download from: https://github.com/sozercan/kubectl-ai

### 6. Install Kagent (Optional - for AI troubleshooting)

Follow instructions at: https://github.com/kagent-dev/kagent

---

## Step 1: Start Minikube Cluster

Start Minikube with Docker driver and ingress addon:

```bash
minikube start --driver=docker --cpus=2 --memory=4096 --disk-size=10gb
```

Enable ingress addon:

```bash
minikube addons enable ingress
```

Enable metrics-server (optional, for HPA):

```bash
minikube addons enable metrics-server
```

Verify cluster:

```bash
minikube status
kubectl get nodes
```

---

## Step 2: Build Docker Images

### Build Frontend Image

```bash
cd D:\hack-2-p4\phase\Phasef\frontend
docker build -t todo-frontend:latest .
```

### Build Backend Image

```bash
cd D:\hack-2-p4\phase\Phasef\backend
docker build -t todo-backend:latest .
```

### Load Images into Minikube

```bash
minikube image load todo-frontend:latest
minikube image load todo-backend:latest
```

Verify images:

```bash
minikube image list | findstr todo
```

---

## Step 3: Configure Secrets

**IMPORTANT:** Update the secrets with your actual values!

Edit `charts\todo-app\values.yaml`:

```yaml
secrets:
  cohereApiKey: "YOUR_ACTUAL_COHERE_API_KEY"
  databaseUrl: "sqlite:///./todo_app.db"
  betterAuthSecret: "your-secure-random-string-here"
```

Or create a values override file `charts\todo-app\values.local.yaml`:

```yaml
secrets:
  cohereApiKey: "your-cohere-api-key"
  databaseUrl: "sqlite:///./todo_app.db"
  betterAuthSecret: "uEv9dldhqNUyoa5ZbamwyTa0kHP014pO"
```

---

## Step 4: Deploy with Helm

### Navigate to Umbrella Chart

```bash
cd D:\hack-2-p4\phase\Phasef\charts\todo-app
```

### Install/Upgrade Helm Release

```bash
helm install todo-app . --namespace todo --create-namespace
```

Or with local values override:

```bash
helm install todo-app . --namespace todo --create-namespace -f values.local.yaml
```

### Check Deployment Status

```bash
helm list -n todo
helm status todo-app -n todo
```

---

## Step 5: Verify Deployment

### Check Pods

```bash
kubectl get pods -n todo
```

Expected output:
```
NAME                                  READY   STATUS    RESTARTS   AGE
todo-frontend-xxxxxxxxxx-xxxxx        1/1     Running   0          2m
todo-backend-xxxxxxxxxx-xxxxx         1/1     Running   0          2m
```

### Check Services

```bash
kubectl get services -n todo
```

### Check Ingress

```bash
kubectl get ingress -n todo
```

### View Logs

```bash
# Frontend logs
kubectl logs -f deployment/todo-frontend -n todo

# Backend logs
kubectl logs -f deployment/todo-backend -n todo
```

---

## Step 6: Access the Application

### Option 1: Port Forward (Recommended for Local Testing)

**Frontend:**
```bash
kubectl port-forward service/todo-frontend 3000:3000 -n todo
```

**Backend:**
```bash
kubectl port-forward service/todo-backend 8000:8000 -n todo
```

Access:
- Frontend: http://localhost:3000
- Backend: http://localhost:8000

### Option 2: Minikube Tunnel

```bash
minikube tunnel
```

Then access via service IP.

### Option 3: Ingress (if configured)

```bash
minikube ip
```

Add to hosts file (`C:\Windows\System32\drivers\etc\hosts`):
```
<minikube-ip> todo-frontend.local
<minikube-ip> todo-backend.local
```

Access:
- Frontend: http://todo-frontend.local
- Backend: http://todo-backend.local

---

## Step 7: Test Functionality

### Test Frontend

Open browser to http://localhost:3000 and verify:
- Login/Signup pages load
- Dashboard is accessible
- UI is responsive

### Test Backend API

```bash
curl http://localhost:8000/health
```

### Test Chatbot

1. Navigate to the chatbot interface
2. Send a test message
3. Verify Cohere API response

### Test Task Persistence

1. Create a new task
2. Refresh the page
3. Verify task persists

---

## Step 8: AI-Assisted Operations (Optional)

### Using kubectl-ai

Generate a deployment:
```bash
kubectl ai "Deploy a Next.js frontend with 2 replicas"
```

Troubleshoot pods:
```bash
kubectl ai "Why is the todo-frontend pod not ready?"
```

### Using Kagent

```bash
kagent analyze -n todo
kagent recommend -n todo
```

---

## Step 9: Scaling and HPA

### Manual Scaling

```bash
kubectl scale deployment todo-frontend --replicas=3 -n todo
```

### Configure HPA (if metrics-server enabled)

```bash
kubectl autoscale deployment todo-frontend --cpu-percent=80 --min=1 --max=5 -n todo
```

Check HPA status:
```bash
kubectl get hpa -n todo
```

---

## Step 10: Cleanup

### Uninstall Helm Release

```bash
helm uninstall todo-app -n todo
```

### Delete Namespace

```bash
kubectl delete namespace todo
```

### Stop Minikube

```bash
minikube stop
```

### Delete Minikube Cluster (Optional)

```bash
minikube delete
```

---

## Troubleshooting

### Pods Not Starting

```bash
kubectl describe pod <pod-name> -n todo
kubectl logs <pod-name> -n todo
```

### Image Pull Errors

Ensure images are loaded:
```bash
minikube image list
```

Reload if needed:
```bash
minikube image load todo-frontend:latest
```

### Service Not Accessible

Check service configuration:
```bash
kubectl get service todo-frontend -n todo -o yaml
```

### Cohere API Errors

1. Verify API key in secrets:
   ```bash
   kubectl get secret todo-secrets -n todo -o jsonpath='{.data}' | echo
   ```

2. Update values.yaml and redeploy:
   ```bash
   helm upgrade todo-app . -n todo
   ```

---

## Acceptance Criteria Checklist

- [ ] Minikube cluster running with Docker driver
- [ ] Ingress addon enabled
- [ ] Frontend Docker image built and loaded
- [ ] Backend Docker image built and loaded
- [ ] Secrets configured correctly
- [ ] Helm deployment successful
- [ ] All pods running (Ready 1/1)
- [ ] Services accessible via port-forward
- [ ] Frontend UI loads correctly
- [ ] Backend API responds to health checks
- [ ] Chatbot functionality works with Cohere
- [ ] Task persistence works
- [ ] Health probes configured
- [ ] Resource limits set
- [ ] HPA ready (if metrics-server enabled)

---

## Demo Script

1. **Show cluster**: `minikube status`
2. **Show pods**: `kubectl get pods -n todo`
3. **Show services**: `kubectl get services -n todo`
4. **Access frontend**: Open http://localhost:3000
5. **Demonstrate chatbot**: Send a message
6. **Show scaling**: `kubectl scale deployment todo-frontend --replicas=3 -n todo`
7. **Show logs**: `kubectl logs -f deployment/todo-backend -n todo`

---

## Next Steps

- Configure persistent storage for database
- Set up CI/CD pipeline
- Enable TLS/SSL for ingress
- Configure monitoring with Prometheus/Grafana
- Set up centralized logging
