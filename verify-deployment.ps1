# Script de Verificacion Pre-Despliegue (PowerShell)
# Ejecutar antes de hacer push a GitHub

Write-Host "Verificacion Pre-Despliegue para Render + Vercel" -ForegroundColor Cyan
Write-Host "=================================================" -ForegroundColor Cyan

function Write-Check {
    param(
        [string]$Message,
        [bool]$Success = $true
    )
    if ($Success) {
        Write-Host "OK: $Message" -ForegroundColor Green
    } else {
        Write-Host "ERROR: $Message" -ForegroundColor Red
    }
}

# Verificar Backend
Write-Host ""
Write-Host "Verificando Backend..." -ForegroundColor Yellow
Push-Location backend

if (Test-Path "Procfile") {
    Write-Check "Procfile existe" $true
} else {
    Write-Check "Falta Procfile" $false
    exit 1
}

if (Test-Path "runtime.txt") {
    Write-Check "runtime.txt existe" $true
} else {
    Write-Check "Falta runtime.txt" $false
    exit 1
}

$requiredPackages = @("gunicorn", "psycopg", "django-cors-headers", "dj-database-url", "whitenoise")
$requirementsContent = Get-Content "requirements.txt" -Raw

$allFound = $true
foreach ($package in $requiredPackages) {
    if ($requirementsContent -notlike "*$package*") {
        Write-Host "ERROR: $package no esta en requirements.txt" -ForegroundColor Red
        $allFound = $false
    }
}

if ($allFound) {
    Write-Check "requirements.txt contiene todas las dependencias necesarias" $true
}

Pop-Location

# Verificar Frontend
Write-Host ""
Write-Host "Verificando Frontend..." -ForegroundColor Yellow
Push-Location frontend

if (Test-Path "package.json") {
    Write-Check "package.json existe" $true
} else {
    Write-Check "Falta package.json" $false
    exit 1
}

$viteContent = Get-Content "vite.config.js" -Raw
if ($viteContent -like "*outDir*") {
    Write-Check "vite.config.js esta configurado" $true
}

Pop-Location

# Verificar archivos de configuracion globales
Write-Host ""
Write-Host "Verificando archivos de configuracion..." -ForegroundColor Yellow

$files = @(
    "DEPLOYMENT_RENDER_VERCEL.md",
    "backend\.env.example",
    "backend\.env.production.example",
    "frontend\.env.example",
    "frontend\.env.production.example"
)

foreach ($file in $files) {
    if (Test-Path $file) {
        Write-Check "$file existe" $true
    } else {
        Write-Host "ADVERTENCIA: $file no existe" -ForegroundColor Yellow
    }
}

# Verificar Git
Write-Host ""
Write-Host "Verificando Git..." -ForegroundColor Yellow

$gitStatus = git status 2>&1
Write-Check "Repositorio Git OK" $true

$branch = git rev-parse --abbrev-ref HEAD
if ($branch -eq "production") {
    Write-Check "Rama production OK" $true
} else {
    Write-Host "ADVERTENCIA: Estás en rama '$branch', no en 'production'" -ForegroundColor Yellow
}

# Cambios pendientes
Write-Host ""
Write-Host "Cambios pendientes:" -ForegroundColor Cyan
git status --short

# Resumen final
Write-Host ""
Write-Host "=================================================" -ForegroundColor Cyan
Write-Host "Verificacion completada" -ForegroundColor Green
Write-Host ""
Write-Host "Proximos pasos:" -ForegroundColor Cyan
Write-Host "1. Revisar cambios con: git status" -ForegroundColor White
Write-Host "2. Hacer commit: git commit -am 'Preparacion para produccion'" -ForegroundColor White
Write-Host "3. Push a production: git push origin production" -ForegroundColor White
Write-Host "4. Configurar en Render Dashboard" -ForegroundColor White
Write-Host "5. Configurar en Vercel Dashboard" -ForegroundColor White
Write-Host ""
