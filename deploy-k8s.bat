@echo off
REM Phase IV: Local Kubernetes Deployment Script
REM This script automates the deployment of the Todo Chatbot to Minikube

setlocal enabledelayedexpansion

echo ============================================
echo Phase IV: Local Kubernetes Deployment
echo ============================================
echo.

REM Check if Docker is running
echo [1/8] Checking Docker status...
docker ps >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Docker is not running. Please start Docker Desktop and try again.
    exit /b 1
)
echo Docker is running.
echo.

REM Check if Minikube is installed
echo [2/8] Checking Minikube installation...
where minikube >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Minikube is not installed. Please install Minikube first.
    echo Download from: https://minikube.sigs.k8s.io/docs/start/
    exit /b 1
)
echo Minikube is installed.
echo.

REM Check if Helm is installed
echo [3/8] Checking Helm installation...
where helm >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Helm is not installed. Please install Helm first.
    echo Download from: https://helm.sh/docs/intro/install/
    exit /b 1
)
echo Helm is installed.
echo.

REM Start Minikube if not running
echo [4/8] Starting Minikube cluster...
minikube status >nul 2>&1
if %errorlevel% neq 0 (
    echo Starting Minikube with Docker driver...
    minikube start --driver=docker --cpus=2 --memory=4096 --disk-size=10gb
    if %errorlevel% neq 0 (
        echo ERROR: Failed to start Minikube.
        exit /b 1
    )
) else (
    echo Minikube is already running.
)
echo.

REM Enable ingress addon
echo [5/8] Enabling ingress addon...
minikube addons enable ingress
echo.

REM Enable metrics-server addon
echo Enabling metrics-server addon...
minikube addons enable metrics-server
echo.

REM Build Docker images
echo [6/8] Building Docker images...

echo Building frontend image...
cd /d "%~dp0frontend"
docker build -t todo-frontend:latest .
if %errorlevel% neq 0 (
    echo ERROR: Failed to build frontend image.
    exit /b 1
)

echo Building backend image...
cd /d "%~dp0backend"
docker build -t todo-backend:latest .
if %errorlevel% neq 0 (
    echo ERROR: Failed to build backend image.
    exit /b 1
)
echo.

REM Load images into Minikube
echo [7/8] Loading images into Minikube...
minikube image load todo-frontend:latest
minikube image load todo-backend:latest
echo.

REM Deploy with Helm
echo [8/8] Deploying with Helm...
cd /d "%~dp0charts\todo-app"

REM Check if release exists
helm list -n todo | findstr todo-app >nul 2>&1
if %errorlevel% equ 0 (
    echo Upgrading existing deployment...
    helm upgrade todo-app . --namespace todo
) else (
    echo Installing new deployment...
    helm install todo-app . --namespace todo --create-namespace
)

if %errorlevel% neq 0 (
    echo ERROR: Helm deployment failed.
    exit /b 1
)

echo.
echo ============================================
echo Deployment Complete!
echo ============================================
echo.
echo To access the application:
echo.
echo 1. Port-forward frontend:
echo    kubectl port-forward service/todo-frontend 3000:3000 -n todo
echo.
echo 2. Port-forward backend:
echo    kubectl port-forward service/todo-backend 8000:8000 -n todo
echo.
echo 3. Open browser to: http://localhost:3000
echo.
echo To view logs:
echo    kubectl logs -f deployment/todo-frontend -n todo
echo    kubectl logs -f deployment/todo-backend -n todo
echo.
echo To check deployment status:
echo    kubectl get pods -n todo
echo    kubectl get services -n todo
echo.

endlocal
