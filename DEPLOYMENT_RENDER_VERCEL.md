# 🚀 Guía de Despliegue: Render + Vercel

Configuración paso a paso para desplegar **Passion Fitness** en producción:
- **Backend**: Render (Django + PostgreSQL)
- **Frontend**: Vercel (React/Vite)

---

## 📋 Tabla de Contenidos

1. [Requisitos Previos](#requisitos-previos)
2. [Preparación Backend](#preparación-backend)
3. [Despliegue Backend en Render](#despliegue-backend-en-render)
4. [Despliegue Frontend en Vercel](#despliegue-frontend-en-vercel)
5. [Configuración de CORS y CSRF](#configuración-de-cors-y-csrf)
6. [Verificación Post-Despliegue](#verificación-post-despliegue)
7. [Troubleshooting](#troubleshooting)

---

## Requisitos Previos

### Cuentas Necesarias
- [ ] Cuenta en [Render.com](https://render.com)
- [ ] Cuenta en [Vercel.com](https://vercel.com)
- [ ] Repositorio en GitHub (público o privado)
- [ ] Git instalado y configurado localmente

### Variables Necesarias
- [ ] Dominio personalizado (opcional pero recomendado)
- [ ] Nombre para las aplicaciones (ej: `passion-fitness-api`, `passion-fitness-web`)
- [ ] Email de administrador

### Preparación Local
```powershell
# 1. Crear rama de producción
cd C:\Users\luiss\Documentos\Proyectos\Personal\passion-fitness-website
git checkout -b production

# 2. Verificar que todo está en Git
git status

# 3. Push a GitHub
git push -u origin production
```

---

## Preparación Backend

### 1. Actualizar requirements.txt

Agregar dependencias necesarias para producción:

```powershell
cd backend

# Agregar dependencias
pip install gunicorn python-decouple dj-database-url whitenoise

# Actualizar requirements.txt
pip freeze > requirements.txt
```

**Verificar que requirements.txt contiene:**
```
django>=5.1,<5.3
djangorestframework>=3.16,<4
psycopg[binary]>=3.2,<4
python-dotenv>=1.0,<2
redis>=5,<8
gunicorn>=21,<22
python-decouple>=3.8
dj-database-url>=2.1,<3
whitenoise>=6.5,<7
```

### 2. Crear archivo `Procfile`

Ubicación: `backend/Procfile`

```
release: python manage.py migrate
web: gunicorn config.wsgi --log-file -
```

### 3. Crear archivo `runtime.txt`

Ubicación: `backend/runtime.txt`

```
python-3.11.0
```

### 4. Actualizar `config/wsgi.py`

Verificar que está configurado correctamente:

```python
import os
from django.core.wsgi import get_wsgi_application

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'config.settings')
application = get_wsgi_application()
```

### 5. Crear archivo `.env.production` (Local, NO en Git)

```env
# Seguridad
DJANGO_DEBUG=False
DJANGO_SECRET_KEY=genera-con: python -c "import secrets; print(secrets.token_urlsafe(64))"
DJANGO_ALLOWED_HOSTS=passion-fitness-api.onrender.com,localhost,127.0.0.1

# CORS y CSRF
DJANGO_CORS_ALLOWED_ORIGINS=https://passion-fitness-web.vercel.app,https://tudominio.com
DJANGO_CSRF_TRUSTED_ORIGINS=https://passion-fitness-web.vercel.app,https://tudominio.com

# Base de Datos (Render la proporciona)
DB_ENGINE=postgresql
DB_NAME=passion_fitness
DB_USER=passion_fitness
DB_PASSWORD=TU_CONTRASEÑA_AQUI
DB_HOST=render-postgres-host
DB_PORT=5432

# Caché Redis (Render la proporciona)
DJANGO_CACHE_URL=redis://default:CONTRASEÑA@render-redis-host:6379/0
DJANGO_CACHE_KEY_PREFIX=passion_fitness_prod_

# Características
DJANGO_MEMBER_PORTAL_ENABLED=False
DJANGO_BEHIND_HTTPS_PROXY=True

# Email (opcional, para notificaciones futuras)
EMAIL_BACKEND=django.core.mail.backends.console.EmailBackend
```

### 6. Actualizar `config/settings.py` para Producción

Agregar estas líneas al final o en la sección correspondiente:

```python
# Production Settings
if not DEBUG:
    # HTTPS y Cookies
    SECURE_SSL_REDIRECT = True
    SESSION_COOKIE_SECURE = True
    CSRF_COOKIE_SECURE = True
    SECURE_BROWSER_XSS_FILTER = True
    SECURE_CONTENT_SECURITY_POLICY = {
        'default-src': ("'self'",),
        'script-src': ("'self'", "'unsafe-inline'"),
        'style-src': ("'self'", "'unsafe-inline'"),
        'img-src': ("'self'", "data:", "https:"),
    }
    
    # Base de Datos desde URL
    import dj_database_url
    db_config = dj_database_url.config(
        default=f'postgresql://{os.getenv("DB_USER")}:{os.getenv("DB_PASSWORD")}@{os.getenv("DB_HOST")}:{os.getenv("DB_PORT")}/{os.getenv("DB_NAME")}',
        conn_max_age=600,
        conn_health_checks=True,
    )
    DATABASES = {'default': db_config}
    
    # Caché
    CACHES = {
        'default': {
            'BACKEND': 'django_redis.cache.RedisCache',
            'LOCATION': os.getenv('DJANGO_CACHE_URL', 'redis://127.0.0.1:6379/1'),
            'OPTIONS': {
                'CLIENT_CLASS': 'django_redis.client.DefaultClient',
                'SOCKET_CONNECT_TIMEOUT': 5,
                'SOCKET_TIMEOUT': 5,
                'COMPRESSOR': 'django_redis.compressors.zlib.ZlibCompressor',
            },
            'KEY_PREFIX': os.getenv('DJANGO_CACHE_KEY_PREFIX', 'passion_fitness_'),
        }
    }
    
    # Archivos estáticos
    STATIC_ROOT = os.path.join(BASE_DIR, 'staticfiles')
    STATICFILES_STORAGE = 'whitenoise.storage.CompressedManifestStaticFilesStorage'
    
    # CORS (desde .env)
    CORS_ALLOWED_ORIGINS = env_list('DJANGO_CORS_ALLOWED_ORIGINS', [])
    
    # Security Headers
    SECURE_HSTS_SECONDS = 31536000
    SECURE_HSTS_INCLUDE_SUBDOMAINS = True
    SECURE_HSTS_PRELOAD = True
```

### 7. Push a GitHub

```powershell
cd backend
# Agregar archivos nuevos
git add Procfile runtime.txt requirements.txt config/settings.py

# Commit
git commit -m "Preparación para despliegue en Render"

# Push
git push origin production
```

---

## Despliegue Backend en Render

### Paso 1: Crear Servicio Web

1. Ve a [https://dashboard.render.com](https://dashboard.render.com)
2. Click en **New** → **Web Service**
3. Conecta tu repositorio GitHub
4. Selecciona rama `production`

### Paso 2: Configurar Servicio

**Build Command:**
```
pip install -r requirements.txt && python manage.py collectstatic --noinput
```

**Start Command:**
```
gunicorn config.wsgi --bind 0.0.0.0:$PORT
```

**Environment Variables:**
Agregar todas las variables del `.env.production`:

```
DJANGO_DEBUG=False
DJANGO_SECRET_KEY=<tu-secreto-aqui>
DJANGO_ALLOWED_HOSTS=passion-fitness-api.onrender.com,localhost
DJANGO_CORS_ALLOWED_ORIGINS=https://passion-fitness-web.vercel.app
DJANGO_CSRF_TRUSTED_ORIGINS=https://passion-fitness-web.vercel.app
DJANGO_MEMBER_PORTAL_ENABLED=False
DJANGO_BEHIND_HTTPS_PROXY=True
```

**Base de Datos:**
- Dejar que Render cree la BD automáticamente
- Render proporciona: `DATABASE_URL` automáticamente
- En settings.py, usar `dj-database-url` para parsear

**Redis (Caché):**
- Crear servicio Redis privado en Render
- Render proporciona: `REDIS_URL` automáticamente
- Configurar `DJANGO_CACHE_URL` con esta URL

### Paso 3: Crear Instancia PostgreSQL

1. En Render Dashboard → **Databases**
2. Click **New** → **PostgreSQL**
3. Nombre: `passion-fitness-db`
4. Plan: Starter (gratuito)
5. Region: Cercana a tu ubicación

Una vez creada:
- Render proporciona la URL en `DATABASE_URL`
- Copiar a environment variables del Web Service

### Paso 4: Crear Instancia Redis (Opcional)

1. En Render Dashboard → **Redis**
2. Click **New** → **Redis**
3. Nombre: `passion-fitness-cache`
4. Plan: Starter (gratuito)
5. Region: Misma que BD

Una vez creado:
- Render proporciona URL en `REDIS_URL`
- Copiar a environment variables del Web Service como `DJANGO_CACHE_URL`

### Paso 5: Deploy

1. Click en **Create Web Service**
2. Render iniciará el build automáticamente
3. Ver logs en el dashboard

```
✓ Build exitoso
✓ Migraciones ejecutadas (desde Procfile)
✓ Estáticos recolectados
✓ Servicio corriendo en https://passion-fitness-api.onrender.com
```

### Paso 6: Verificar Backend

```powershell
# Desde cualquier terminal
curl https://passion-fitness-api.onrender.com/api/auth/csrf/

# Debería retornar:
# {"csrfToken":"..."}
```

---

## Despliegue Frontend en Vercel

### Paso 1: Preparar Vite Config

Actualizar `frontend/vite.config.js`:

```javascript
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
	plugins: [react()],
	server: {
		proxy: {
			'/api': {
				target: 'http://127.0.0.1:8000',
				changeOrigin: true,
			},
			'/admin': {
				target: 'http://127.0.0.1:8000',
				changeOrigin: true,
			},
		},
	},
	build: {
		outDir: 'dist',
		sourcemap: false,
	},
	define: {
		'process.env.VITE_API_URL': JSON.stringify(
			process.env.VITE_API_URL || 'http://localhost:8000'
		),
	},
});
```

### Paso 2: Crear archivo `.env.production`

Ubicación: `frontend/.env.production`

```
VITE_API_URL=https://passion-fitness-api.onrender.com
```

**NO agregar a Git** - Vercel lo proporciona como variable de entorno.

### Paso 3: Actualizar `api.js` (Cliente HTTP)

Ubicación: `frontend/src/api.js`

```javascript
// Usar variable de entorno si está disponible
const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000';

export async function fetchWithAuth(endpoint, options = {}) {
	const url = `${API_URL}${endpoint}`;
	
	const response = await fetch(url, {
		credentials: 'include', // Incluir cookies
		headers: {
			'Content-Type': 'application/json',
			...options.headers,
		},
		...options,
	});
	
	return response;
}

export async function getCSRFToken() {
	try {
		const response = await fetchWithAuth('/api/auth/csrf/');
		if (response.ok) {
			const data = await response.json();
			return data.csrfToken;
		}
	} catch (error) {
		console.error('Error fetching CSRF token:', error);
	}
	return null;
}

// Ejemplo de otras funciones que necesitan actualización
export async function login(username, password, role) {
	const csrfToken = await getCSRFToken();
	
	const response = await fetchWithAuth('/api/auth/login/', {
		method: 'POST',
		headers: {
			'X-CSRFToken': csrfToken || '',
		},
		body: JSON.stringify({ username, password, role }),
	});
	
	return response.json();
}
```

### Paso 4: Push a GitHub

```powershell
cd frontend

# Agregar archivos
git add vite.config.js src/api.js .env.production

# Commit
git commit -m "Preparación para despliegue en Vercel"

# Push
git push origin production
```

### Paso 5: Desplegar en Vercel

#### Opción A: Usando Dashboard Vercel

1. Ve a [https://vercel.com](https://vercel.com)
2. Click **Add New** → **Project**
3. Importa tu repositorio GitHub
4. Selecciona rama `production`
5. Framework: **React**
6. Root Directory: `frontend`

#### Opción B: Usando CLI

```powershell
# Instalar Vercel CLI (global)
npm install -g vercel

# Ir a carpeta frontend
cd frontend

# Deploy
vercel --prod
```

### Paso 6: Configurar Variables de Entorno en Vercel

1. En Vercel Dashboard → Tu proyecto
2. Settings → **Environment Variables**
3. Agregar:

```
VITE_API_URL = https://passion-fitness-api.onrender.com
```

4. Redeploy automático

### Paso 7: Verificar Frontend

```
✓ Build exitoso
✓ Deploy en https://passion-fitness-web.vercel.app
✓ Acceso a todas las rutas
```

---

## Configuración de CORS y CSRF

### Actualizar Django Settings (Backend)

En `config/settings.py`:

```python
# CORS Configuration
CORS_ALLOWED_ORIGINS = env_list(
    'DJANGO_CORS_ALLOWED_ORIGINS',
    ['http://localhost:3000', 'http://localhost:5173']
)

CORS_ALLOW_CREDENTIALS = True

# CSRF Configuration
CSRF_TRUSTED_ORIGINS = env_list(
    'DJANGO_CSRF_TRUSTED_ORIGINS',
    ['http://localhost:3000', 'http://localhost:5173']
)

CSRF_COOKIE_SECURE = not DEBUG
CSRF_COOKIE_HTTPONLY = False  # Permitir JS acceso (Vite lo necesita)
CSRF_COOKIE_SAMESITE = 'Lax'

# Session
SESSION_COOKIE_SECURE = not DEBUG
SESSION_COOKIE_HTTPONLY = True
SESSION_COOKIE_SAMESITE = 'Lax'
```

### Variables de Entorno en Render

```
DJANGO_CORS_ALLOWED_ORIGINS=https://passion-fitness-web.vercel.app,https://tudominio.com
DJANGO_CSRF_TRUSTED_ORIGINS=https://passion-fitness-web.vercel.app,https://tudominio.com
```

### Variables de Entorno en Vercel

```
VITE_API_URL=https://passion-fitness-api.onrender.com
```

---

## Verificación Post-Despliegue

### Checklist

#### Backend (Render)

```powershell
# 1. Verificar servicio está corriendo
curl https://passion-fitness-api.onrender.com/api/auth/csrf/

# Respuesta esperada:
# {"csrfToken":"abcd1234..."}

# 2. Verificar BD conectada
curl https://passion-fitness-api.onrender.com/api/members/ \
  -H "Authorization: Bearer <token>"

# 3. Verificar migraciones ejecutadas
# Ver en logs de Render que "migrate" se ejecutó exitosamente

# 4. Verificar CORS
curl -H "Origin: https://passion-fitness-web.vercel.app" \
  -H "Access-Control-Request-Method: POST" \
  -H "Access-Control-Request-Headers: Content-Type" \
  -X OPTIONS https://passion-fitness-api.onrender.com/api/auth/login/
```

#### Frontend (Vercel)

```powershell
# 1. Verificar que carga
# Abrir: https://passion-fitness-web.vercel.app

# 2. Verificar que conecta con Backend
# Abrir Console del navegador (F12)
# No debe haber errores de CORS

# 3. Intentar login
# Usuario: admin
# Contraseña: (la que creaste)

# 4. Navegar por la aplicación
# Verificar que todos los endpoints funcionan
```

### Crear Cuenta Administrador

```powershell
# En Render, usar SSH o shell

# 1. Conectar al shell de Render
# En Dashboard → tu Web Service → Shell

# 2. Crear usuario
python manage.py createsuperuser

# Ingresar:
# Username: admin
# Email: admin@example.com
# Password: TU_CONTRASEÑA_FUERTE

# 3. Crear cuenta de puerta
python manage.py crear_usuario_puerta
```

---

## Troubleshooting

### Backend (Render)

#### Error: "Database does not exist"
```
Solución:
1. Verificar que DATABASE_URL está configurada
2. Ejecutar: python manage.py migrate
3. Ver logs de Render para ver detalles
```

#### Error: "ALLOWED_HOSTS"
```
Solución:
Verificar DJANGO_ALLOWED_HOSTS=passion-fitness-api.onrender.com en Render
```

#### Error: "CORS error"
```
Solución:
1. Verificar DJANGO_CORS_ALLOWED_ORIGINS
2. Incluir https://passion-fitness-web.vercel.app
3. Redeploy Backend
```

#### Error: "Secret key not set"
```
Solución:
1. Generar: python -c "import secrets; print(secrets.token_urlsafe(64))"
2. Agregar a Render: DJANGO_SECRET_KEY=<valor-aqui>
3. Redeploy
```

### Frontend (Vercel)

#### Error: "Cannot find module 'react'"
```
Solución:
1. Verificar package.json está en frontend/
2. npm install
3. Redeploy
```

#### Error: "API_URL undefined"
```
Solución:
1. Verificar VITE_API_URL en Vercel Environment Variables
2. Redeploy
3. Verificar en vite.config.js que usa import.meta.env
```

#### Error: "CORS origin not allowed"
```
Solución:
1. Verificar DJANGO_CORS_ALLOWED_ORIGINS en Backend (Render)
2. Incluir exact URL de Vercel: https://passion-fitness-web.vercel.app
3. Redeploy Backend
```

#### Error: "CSRF token missing"
```
Solución:
1. Verificar que api.js llama a /api/auth/csrf/
2. Verificar que CSRF_COOKIE_HTTPONLY=False en Django
3. Verificar que credentials='include' en fetch
```

---

## Próximos Pasos

### Configuración Avanzada (Opcional)

1. **Dominio personalizado**
   - Render: Agregar custom domain en Settings
   - Vercel: Agregar custom domain en Project Settings

2. **Certificado SSL**
   - Ambos lo incluyen automáticamente

3. **Backups automáticos**
   - PostgreSQL en Render: Habilitar en Settings
   - Programar backups diarios

4. **Monitoreo**
   - Render: Habilitar alertas
   - Vercel: Configurar notificaciones

5. **CI/CD**
   - Configurar checks antes de deploy
   - Testing automático en Pull Requests

---

## Resumen Rápido

| Paso | Plataforma | Acción |
|------|-----------|--------|
| 1 | Local | Crear `.env.production`, agregar Procfile, requirements.txt actualizado |
| 2 | GitHub | Push rama `production` |
| 3 | Render | Crear Web Service (Backend) |
| 4 | Render | Crear PostgreSQL Database |
| 5 | Render | Crear Redis Instance (opcional) |
| 6 | Render | Configurar variables de entorno |
| 7 | Vercel | Importar repositorio (Frontend) |
| 8 | Vercel | Configurar variables de entorno |
| 9 | Local | Verificar endpoints |
| 10 | Frontend | Login y pruebas básicas |

---

**Versión**: 1.0  
**Fecha**: 2026-12-07  
**Estado**: ✅ Guía Completa Lista
