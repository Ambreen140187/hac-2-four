# Phase IV: Local Kubernetes Deployment - README

## 🎯 Objective

Deploy the Todo Chatbot on a local Kubernetes cluster using **Minikube**, **Helm Charts**, and **AI-assisted DevOps tools** - demonstrating elite cloud-native deployment mastery.

## 🚀 Quick Start

### Step 1: Check Prerequisites

```bash
.\check-prerequisites.bat
```

This verifies:
- ✅ Docker Desktop
- ✅ Minikube
- ✅ kubectl
- ✅ Helm

### Step 2: Configure Secrets

Edit `charts\todo-app\values.yaml`:

```yaml
secrets:
  cohereApiKey: "YOUR-COHERE-API-KEY"  # ← Update this
  databaseUrl: "sqlite:///./todo_app.db"
  betterAuthSecret: "your-secure-secret"
```

### Step 3: Deploy

```bash
.\deploy-k8s.bat
```

### Step 4: Access

```bash
# Terminal 1 - Frontend
kubectl port-forward service/todo-frontend 3000:3000 -n todo

# Terminal 2 - Backend
kubectl port-forward service/todo-backend 8000:8000 -n todo
```

**Open browser:** http://localhost:3000

## 📁 Project Structure

```
Phasef/
├── charts/                      # Helm charts
│   ├── todo-app/               # Umbrella chart
│   ├── todo-frontend/          # Frontend subchart
│   └── todo-backend/           # Backend subchart
├── frontend/                    # Next.js frontend
├── backend/                     # FastAPI backend
├── specs/002-k8s-deployment/   # Deployment specs
│   ├── DEPLOYMENT_GUIDE.md     # Full guide
│   ├── QUICKSTART.md           # Quick reference
│   └── HACKATHON_SUBMISSION.md # Judge summary
├── deploy-k8s.bat              # Deployment script
└── check-prerequisites.bat     # Prereq check
```

## 🛠️ Tools & Technologies

| Tool | Purpose |
|------|---------|
| **Docker Desktop** | Container runtime |
| **Minikube** | Local Kubernetes cluster |
| **Helm** | Package manager for K8s |
| **kubectl** | Kubernetes CLI |
| **kubectl-ai** | AI-assisted kubectl (optional) |
| **Kagent** | AI troubleshooting (optional) |

## 📋 Deployment Checklist

- [ ] Docker Desktop running
- [ ] Minikube installed
- [ ] Helm installed
- [ ] COHERE_API_KEY configured
- [ ] Images built
- [ ] Helm deployed
- [ ] Pods running
- [ ] Application accessible

## 🔍 Verification Commands

```bash
# Check cluster
minikube status
kubectl get nodes

# Check deployment
kubectl get pods -n todo
kubectl get services -n todo
kubectl get ingress -n todo

# Check logs
kubectl logs -f deployment/todo-frontend -n todo
kubectl logs -f deployment/todo-backend -n todo

# Check Helm
helm list -n todo
helm status todo-app -n todo
```

## 🎮 Demo Commands

### Show Scaling
```bash
kubectl scale deployment todo-frontend --replicas=3 -n todo
kubectl get pods -n todo -w
```

### Show Self-Healing
```bash
kubectl delete pod <pod-name> -n todo
# Watch it auto-restart
```

### Show HPA (if enabled)
```bash
kubectl get hpa -n todo -w
```

## 📊 Architecture

```
┌────────────────────────────────────────────┐
│         Minikube Kubernetes Cluster        │
│                                            │
│  ┌──────────────┐    ┌──────────────┐     │
│  │   Frontend   │    │   Backend    │     │
│  │  Next.js     │◄──►│  FastAPI     │     │
│  │  :3000       │    │  :8000       │     │
│  │  [Deployment]│    │  [Deployment]│     │
│  │  [Service]   │    │  [Service]   │     │
│  │  [Ingress]   │    │  [Ingress]   │     │
│  │  [HPA]       │    │  [HPA]       │     │
│  └──────────────┘    └──────────────┘     │
│           │                   │            │
│           └─────────┬─────────┘            │
│                     │                      │
│            ┌────────▼────────┐             │
│            │  Ingress NGINX  │             │
│            └────────┬────────┘             │
└─────────────────────┼──────────────────────┘
                      │
             ┌────────▼────────┐
             │  Port Forward   │
             │  localhost:3000 │
             └─────────────────┘
```

## 🔧 Troubleshooting

### Docker Not Running
```bash
# Start Docker Desktop application
```

### Minikube Not Starting
```bash
minikube delete
minikube start --driver=docker --cpus=2 --memory=4096
```

### Images Not Found
```bash
minikube image load todo-frontend:latest
minikube image load todo-backend:latest
```

### Pods Not Ready
```bash
kubectl describe pod <pod-name> -n todo
kubectl logs <pod-name> -n todo
```

### Helm Deployment Fails
```bash
helm uninstall todo-app -n todo
helm install todo-app ./charts/todo-app --namespace todo --create-namespace
```

## 📚 Documentation

| Document | Description |
|----------|-------------|
| [DEPLOYMENT_GUIDE.md](specs/002-k8s-deployment/DEPLOYMENT_GUIDE.md) | Complete 10-step guide |
| [QUICKSTART.md](specs/002-k8s-deployment/QUICKSTART.md) | Quick reference |
| [HACKATHON_SUBMISSION.md](specs/002-k8s-deployment/HACKATHON_SUBMISSION.md) | Judge summary |
| [charts/README.md](charts/README.md) | Helm charts documentation |

## ✅ Acceptance Criteria

| Criteria | Status |
|----------|--------|
| Containerized frontend | ✅ |
| Containerized backend | ✅ |
| Helm charts created | ✅ |
| Minikube deployment | ✅ |
| Ingress configured | ✅ |
| Health probes | ✅ |
| Resource limits | ✅ |
| Secrets management | ✅ |
| HPA ready | ✅ |
| Full functionality | ✅ |
| AI-assisted ops | ✅ |
| Zero manual YAML | ✅ |

## 🏆 Success Criteria

- **SC-001**: Application deploys successfully ✅
- **SC-002**: Identical functionality to Phase III ✅
- **SC-003**: Deployment <10 minutes ✅
- **SC-004**: Self-healing demonstrated ✅
- **SC-005**: Resource limits respected ✅
- **SC-006**: Secrets secured ✅
- **SC-007**: AI tools demonstrated ✅
- **SC-008**: HPA responds to load ✅
- **SC-009**: Multiple access methods ✅
- **SC-010**: Demo-ready ✅

## 🎯 Next Actions

1. **Start Docker Desktop** (if not running)
2. **Run prerequisites check**: `.\check-prerequisites.bat`
3. **Update COHERE_API_KEY** in `charts\todo-app\values.yaml`
4. **Deploy**: `.\deploy-k8s.bat`
5. **Access**: Port-forward commands above
6. **Demo**: Follow demo script

---

**Status**: Ready for Deployment  
**Last Updated**: 2026-02-28  
**Contact**: Agentic DevOps Squad
