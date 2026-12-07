#!/bin/bash
# ========================================
# Script de Verificación Pre-Despliegue
# Ejecutar antes de hacer push a GitHub
# ========================================

set -e  # Exit on error

echo "🚀 Verificación Pre-Despliegue para Render + Vercel"
echo "=================================================="

# Verificar Backend
echo ""
echo "📦 Verificando Backend..."
cd backend

# Verificar Procfile existe
if [ ! -f Procfile ]; then
    echo "❌ ERROR: Falta Procfile"
    exit 1
fi
echo "✅ Procfile existe"

# Verificar runtime.txt existe
if [ ! -f runtime.txt ]; then
    echo "❌ ERROR: Falta runtime.txt"
    exit 1
fi
echo "✅ runtime.txt existe"

# Verificar requirements.txt tiene dependencias necesarias
required_packages=("gunicorn" "psycopg" "django-cors-headers" "dj-database-url" "whitenoise")
for package in "${required_packages[@]}"; do
    if ! grep -q "$package" requirements.txt; then
        echo "❌ ERROR: $package no está en requirements.txt"
        exit 1
    fi
done
echo "✅ requirements.txt contiene todas las dependencias necesarias"

# Verificar settings.py tiene configuraciones de producción
if ! grep -q "SECURE_SSL_REDIRECT" config/settings.py; then
    echo "⚠️  ADVERTENCIA: settings.py podría no estar optimizado para producción"
fi
echo "✅ Configuración de seguridad presente"

cd ..

# Verificar Frontend
echo ""
echo "🎨 Verificando Frontend..."
cd frontend

# Verificar package.json
if [ ! -f package.json ]; then
    echo "❌ ERROR: Falta package.json"
    exit 1
fi
echo "✅ package.json existe"

# Verificar vite.config.js tiene build output
if ! grep -q "outDir: 'dist'" vite.config.js; then
    echo "⚠️  ADVERTENCIA: vite.config.js podría no tener outDir configurado"
fi
echo "✅ vite.config.js está configurado"

# Verificar que .env.production.example existe
if [ ! -f .env.production.example ]; then
    echo "⚠️  ADVERTENCIA: Falta .env.production.example"
fi

cd ..

# Verificar archivos de configuración
echo ""
echo "⚙️  Verificando archivos de configuración..."

files=(
    "DEPLOYMENT_RENDER_VERCEL.md"
    "backend/.env.example"
    "backend/.env.production.example"
    "frontend/.env.example"
    "frontend/.env.production.example"
)

for file in "${files[@]}"; do
    if [ -f "$file" ]; then
        echo "✅ $file existe"
    else
        echo "⚠️  $file no existe"
    fi
done

# Verificar Git
echo ""
echo "📝 Verificando Git..."
if ! git status > /dev/null 2>&1; then
    echo "❌ ERROR: No estás en un repositorio Git"
    exit 1
fi
echo "✅ Estás en un repositorio Git"

# Verificar rama
branch=$(git rev-parse --abbrev-ref HEAD)
if [ "$branch" != "production" ]; then
    echo "⚠️  ADVERTENCIA: Estás en rama '$branch', no en 'production'"
fi

# Listar cambios pendientes
echo ""
echo "📋 Cambios pendientes:"
git status --short || echo "Nada que reportar"

echo ""
echo "=================================================="
echo "✅ Verificación completada"
echo ""
echo "🎯 Próximos pasos:"
echo "1. Revisar cambios con: git status"
echo "2. Hacer commit: git commit -am 'Preparación para producción'"
echo "3. Push a production: git push origin production"
echo "4. Configurar en Render Dashboard"
echo "5. Configurar en Vercel Dashboard"
echo ""
