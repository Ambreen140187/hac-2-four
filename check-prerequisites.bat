@echo off
REM Phase IV: Prerequisites Check Script
REM This script verifies all prerequisites are installed

setlocal enabledelayedexpansion

echo ============================================
echo Phase IV: Prerequisites Check
echo ============================================
echo.

set ERRORS=0

REM Check Docker
echo [1/5] Checking Docker...
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [X] Docker is NOT installed or not running
    echo     Download: https://www.docker.com/products/docker-desktop/
    set /a ERRORS+=1
) else (
    echo [OK] Docker is installed and running
    docker --version
)
echo.

REM Check Minikube
echo [2/5] Checking Minikube...
where minikube >nul 2>&1
if %errorlevel% neq 0 (
    echo [X] Minikube is NOT installed
    echo     Install: choco install minikube
    echo     Or: winget install minikube
    set /a ERRORS+=1
) else (
    echo [OK] Minikube is installed
    minikube version
)
echo.

REM Check kubectl
echo [3/5] Checking kubectl...
where kubectl >nul 2>&1
if %errorlevel% neq 0 (
    echo [X] kubectl is NOT installed
    echo     Install: choco install kubernetes-cli
    echo     Or: winget install kubernetes-cli
    set /a ERRORS+=1
) else (
    echo [OK] kubectl is installed
    kubectl version --client --short 2>nul || kubectl version --client
)
echo.

REM Check Helm
echo [4/5] Checking Helm...
where helm >nul 2>&1
if %errorlevel% neq 0 (
    echo [X] Helm is NOT installed
    echo     Install: choco install kubernetes-helm
    echo     Or: winget install Helm.Helm
    set /a ERRORS+=1
) else (
    echo [OK] Helm is installed
    helm version --short
)
echo.

REM Check krew (optional)
echo [5/5] Checking krew (optional for kubectl-ai)...
where kubectl-krew >nul 2>&1
if %errorlevel% neq 0 (
    echo [-] krew is NOT installed (optional)
    echo     Install: https://krew.sigs.k8s.io/docs/user-guide/setup/install/
) else (
    echo [OK] krew is installed
)
echo.

echo ============================================
if %ERRORS% neq 0 (
    echo Prerequisites Check: FAILED
    echo.
    echo %ERRORS% required tool(s) missing.
    echo Please install the missing tools and try again.
    echo.
    echo After installation, run: deploy-k8s.bat
) else (
    echo Prerequisites Check: PASSED
    echo.
    echo All required tools are installed.
    echo.
    echo Next steps:
    echo   1. Ensure Docker Desktop is running
    echo   2. Update COHERE_API_KEY in charts\todo-app\values.yaml
    echo   3. Run: deploy-k8s.bat
)
echo ============================================

endlocal
exit /b %ERRORS%
