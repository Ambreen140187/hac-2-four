# Phase IV Quick Start

## Quick Deploy (Prerequisites Already Installed)

```bash
# 1. Start Minikube
minikube start --driver=docker --cpus=2 --memory=4096

# 2. Enable addons
minikube addons enable ingress
minikube addons enable metrics-server

# 3. Build images
cd frontend && docker build -t todo-frontend:latest .
cd ..\backend && docker build -t todo-backend:latest .

# 4. Load images into Minikube
minikube image load todo-frontend:latest
minikube image load todo-backend:latest

# 5. Update secrets in charts\todo-app\values.yaml
# Edit: cohereApiKey, databaseUrl, betterAuthSecret

# 6. Deploy with Helm
cd ..\charts\todo-app
helm install todo-app . --namespace todo --create-namespace

# 7. Verify
kubectl get pods -n todo

# 8. Access
kubectl port-forward service/todo-frontend 3000:3000 -n todo
kubectl port-forward service/todo-backend 8000:8000 -n todo
```

## Access URLs

- Frontend: http://localhost:3000
- Backend API: http://localhost:8000
- Backend Health: http://localhost:8000/health

## Quick Commands

```bash
# View logs
kubectl logs -f deployment/todo-frontend -n todo
kubectl logs -f deployment/todo-backend -n todo

# Scale
kubectl scale deployment todo-frontend --replicas=3 -n todo

# Check HPA
kubectl get hpa -n todo

# Uninstall
helm uninstall todo-app -n todo
kubectl delete namespace todo
```

## Troubleshooting

```bash
# Check pod status
kubectl get pods -n todo

# Describe pod
kubectl describe pod <pod-name> -n todo

# Check events
kubectl get events -n todo --sort-by='.lastTimestamp'
```
