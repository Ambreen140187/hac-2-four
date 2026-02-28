# Phase IV: Kubernetes Deployment Artifacts

This directory contains Helm charts for deploying the Todo Chatbot application to Kubernetes.

## Chart Structure

```
charts/
├── todo-app/           # Umbrella chart
│   ├── Chart.yaml      # Chart metadata with dependencies
│   ├── values.yaml     # Configuration values
│   └── templates/      # Kubernetes manifests
│       ├── _helpers.tpl
│       └── secrets.yaml
├── todo-frontend/      # Frontend subchart
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/
│       ├── _helpers.tpl
│       ├── deployment.yaml
│       ├── service.yaml
│       ├── ingress.yaml
│       └── hpa.yaml
└── todo-backend/       # Backend subchart
    ├── Chart.yaml
    ├── values.yaml
    └── templates/
        ├── _helpers.tpl
        ├── deployment.yaml
        ├── service.yaml
        ├── ingress.yaml
        └── hpa.yaml
```

## Quick Start

### Prerequisites

- Docker Desktop running
- Minikube installed
- Helm installed
- kubectl installed

### Deployment

1. **Check prerequisites:**
   ```bash
   .\check-prerequisites.bat
   ```

2. **Update secrets:**
   Edit `charts\todo-app\values.yaml` and set:
   - `secrets.cohereApiKey` - Your Cohere API key
   - `secrets.databaseUrl` - Database connection string
   - `secrets.betterAuthSecret` - Authentication secret

3. **Deploy:**
   ```bash
   .\deploy-k8s.bat
   ```

4. **Access application:**
   ```bash
   kubectl port-forward service/todo-frontend 3000:3000 -n todo
   kubectl port-forward service/todo-backend 8000:8000 -n todo
   ```

5. **Open browser:** http://localhost:3000

## Configuration

### Values Reference

Edit `charts/todo-app/values.yaml`:

```yaml
secrets:
  cohereApiKey: "your-cohere-api-key"
  databaseUrl: "sqlite:///./todo_app.db"
  betterAuthSecret: "your-auth-secret"

todo-frontend:
  replicaCount: 1
  image:
    repository: todo-frontend
    tag: "latest"
  service:
    type: ClusterIP
    port: 3000
  ingress:
    enabled: true
    className: nginx

todo-backend:
  replicaCount: 1
  image:
    repository: todo-backend
    tag: "latest"
  service:
    type: ClusterIP
    port: 8000
  ingress:
    enabled: true
    className: nginx
```

## Commands

### Install
```bash
helm install todo-app ./charts/todo-app --namespace todo --create-namespace
```

### Upgrade
```bash
helm upgrade todo-app ./charts/todo-app --namespace todo
```

### Uninstall
```bash
helm uninstall todo-app --namespace todo
kubectl delete namespace todo
```

### Status
```bash
helm status todo-app --namespace todo
helm list --namespace todo
```

## Troubleshooting

### Check Pods
```bash
kubectl get pods -n todo
kubectl describe pod <pod-name> -n todo
```

### View Logs
```bash
kubectl logs -f deployment/todo-frontend -n todo
kubectl logs -f deployment/todo-backend -n todo
```

### Check Events
```bash
kubectl get events -n todo --sort-by='.lastTimestamp'
```

### Restart Deployment
```bash
kubectl rollout restart deployment/todo-frontend -n todo
kubectl rollout restart deployment/todo-backend -n todo
```

## Features

- ✅ Multi-stage Docker builds
- ✅ Kubernetes secrets management
- ✅ Liveness and readiness probes
- ✅ Resource limits and requests
- ✅ Horizontal Pod Autoscaler (HPA) ready
- ✅ Ingress configuration
- ✅ Configurable via Helm values
- ✅ Production-ready deployment

## Architecture

```
                    ┌─────────────────┐
                    │   Minikube      │
                    │   Kubernetes    │
                    └────────┬────────┘
                             │
              ┌──────────────┴──────────────┐
              │                              │
     ┌────────▼────────┐          ┌─────────▼────────┐
     │  todo-frontend  │          │   todo-backend   │
     │  Deployment     │          │   Deployment     │
     │  (Next.js)      │          │   (FastAPI)      │
     └────────┬────────┘          └─────────┬────────┘
              │                              │
     ┌────────▼────────┐          ┌─────────▼────────┐
     │  ClusterIP      │          │  ClusterIP       │
     │  Service :3000  │          │  Service :8000   │
     └────────┬────────┘          └─────────┬────────┘
              │                              │
              └──────────────┬───────────────┘
                             │
                    ┌────────▼────────┐
                    │  Ingress (nginx)│
                    └────────┬────────┘
                             │
                    ┌────────▼────────┐
                    │  Port Forward   │
                    │  or Minikube IP │
                    └────────┬────────┘
                             │
                    ┌────────▼────────┐
                    │  User Browser   │
                    └─────────────────┘
```

## Resources

- [Helm Documentation](https://helm.sh/docs/)
- [Minikube Documentation](https://minikube.sigs.k8s.io/docs/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [DEPLOYMENT_GUIDE.md](../../specs/002-k8s-deployment/DEPLOYMENT_GUIDE.md)
- [QUICKSTART.md](../../specs/002-k8s-deployment/QUICKSTART.md)
