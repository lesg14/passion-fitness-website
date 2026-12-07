# 📋 Checklist de Despliegue: Render + Vercel

## Fase 1: Preparación Local ✅

- [x] Archivo `Procfile` creado en backend/
- [x] Archivo `runtime.txt` creado en backend/
- [x] `requirements.txt` actualizado con gunicorn, psycopg, django-cors-headers, dj-database-url, whitenoise
- [x] `frontend/vite.config.js` actualizado con build config
- [x] Archivos `.env.example` creados (backend y frontend)
- [x] Archivos `.env.production.example` creados (backend y frontend)
- [x] `DEPLOYMENT_RENDER_VERCEL.md` completo

## Fase 2: Configuración de Código

### Backend (Django)

- [ ] Revisar `backend/config/settings.py`:
  - [ ] CORS_ALLOWED_ORIGINS configurado
  - [ ] CSRF_TRUSTED_ORIGINS configurado
  - [ ] DEBUG = env_bool('DJANGO_DEBUG', True) presente
  - [ ] ALLOWED_HOSTS = env_list() presente
  - [ ] Database config con dj_database_url presente
  - [ ] STATIC_ROOT y STATICFILES_STORAGE configurados
  - [ ] CACHES con Redis configurado (opcional pero recomendado)

- [ ] Archivo `.env` local creado (nunca comitear):
  ```
  DJANGO_DEBUG=True
  DJANGO_SECRET_KEY=local-only-key
  DB_ENGINE=sqlite
  ```

### Frontend (React/Vite)

- [ ] Archivo `.env.local` creado (nunca comitear):
  ```
  VITE_API_URL=http://localhost:8000
  VITE_DEBUG=true
  ```

- [ ] API client actualizado (verificar en `src/api.js`):
  - [ ] Usa import.meta.env.VITE_API_URL
  - [ ] Credentials: 'include' en fetch calls
  - [ ] Manejo correcto de CSRF tokens

## Fase 3: Git & GitHub

- [ ] Crear rama `production` si no existe:
  ```
  git checkout -b production
  ```

- [ ] Agregar archivos nuevos:
  ```
  git add .
  git commit -m "Preparacion para despliegue en Render + Vercel"
  ```

- [ ] Push a GitHub:
  ```
  git push -u origin production
  ```

- [ ] Verificar que rama `production` está en GitHub

## Fase 4: Render Backend

### Paso 1: Crear Servicio PostgreSQL

- [ ] Ir a [render.com/dashboard](https://dashboard.render.com)
- [ ] Click **Databases** → **New** → **PostgreSQL**
- [ ] Nombre: `passion-fitness-db`
- [ ] Plan: Starter (gratuito)
- [ ] Region: Mismo que el servicio web
- [ ] Copiar `DATABASE_URL` (Render la proporciona automáticamente)

### Paso 2: Crear Servicio Redis (Opcional)

- [ ] Click **Redis** → **New** → **Redis**
- [ ] Nombre: `passion-fitness-cache`
- [ ] Plan: Starter (gratuito)
- [ ] Region: Mismo que el servicio web y BD
- [ ] Copiar `REDIS_URL`

### Paso 3: Crear Web Service

- [ ] Click **Web Service** → **New** → **Web Service**
- [ ] Conectar repositorio GitHub (passion-fitness-website)
- [ ] Rama: `production`
- [ ] Name: `passion-fitness-api`
- [ ] Plan: Starter o superior según necesidad

### Paso 4: Configurar Build y Deploy

**Build Command:**
```
pip install -r requirements.txt && python manage.py collectstatic --noinput
```

**Start Command:**
```
gunicorn config.wsgi --bind 0.0.0.0:$PORT
```

### Paso 5: Configurar Variables de Entorno en Render

Agregar estas variables en **Environment**:

```
DJANGO_DEBUG=False
DJANGO_SECRET_KEY=<generar-con-python-secrets>
DJANGO_ALLOWED_HOSTS=passion-fitness-api.onrender.com
DJANGO_SECURE_SSL_REDIRECT=True
DJANGO_SECURE_HSTS_SECONDS=31536000
DJANGO_SECURE_HSTS_INCLUDE_SUBDOMAINS=True
DJANGO_SECURE_HSTS_PRELOAD=False
DJANGO_BEHIND_HTTPS_PROXY=True
DJANGO_CORS_ALLOWED_ORIGINS=https://passion-fitness-web.vercel.app
DJANGO_CSRF_TRUSTED_ORIGINS=https://passion-fitness-web.vercel.app
DJANGO_MEMBER_PORTAL_ENABLED=False
DB_ENGINE=postgresql
```

Render proporciona automáticamente:
- `DATABASE_URL` (de la BD PostgreSQL creada)
- `REDIS_URL` (si creaste Redis)

- [ ] Verificar que todas las variables están configuradas
- [ ] Click **Create Web Service**
- [ ] Esperar a que el build complete
- [ ] Verificar logs: **Logs** → Ver "Build succeeded"

## Fase 5: Vercel Frontend

### Paso 1: Preparar Código

- [ ] Archivo `.env.production` local (NO comitear):
  ```
  VITE_API_URL=https://passion-fitness-api.onrender.com
  ```

- [ ] Verificar `frontend/package.json` tiene build script:
  ```json
  "build": "vite build"
  ```

### Paso 2: Deploy en Vercel

**Opción A: Dashboard**

- [ ] Ir a [vercel.com](https://vercel.com)
- [ ] Click **Add New** → **Project**
- [ ] Importar repositorio GitHub
- [ ] Configuración:
  - [ ] Framework: **React**
  - [ ] Root Directory: `frontend`
  - [ ] Build Command: `npm run build`
  - [ ] Output Directory: `dist`
  - [ ] Install Command: `npm install`

**Opción B: CLI**

```powershell
cd frontend
npm install -g vercel
vercel --prod
```

### Paso 3: Configurar Variables de Entorno en Vercel

- [ ] Project Settings → **Environment Variables**
- [ ] Agregar:
  ```
  VITE_API_URL = https://passion-fitness-api.onrender.com
  ```
- [ ] Redeploy automático

### Paso 4: Verificar Deploy

- [ ] Visitar https://passion-fitness-web.vercel.app
- [ ] Verificar que carga sin errores
- [ ] Abrir DevTools (F12) → Console
- [ ] No debe haber errores de CORS

## Fase 6: Verificación Post-Despliegue

### Backend

- [ ] Verificar API está disponible:
  ```powershell
  curl https://passion-fitness-api.onrender.com/api/auth/csrf/
  ```
  Debería retornar: `{"csrfToken":"..."}`

- [ ] Verificar BD conectada:
  - [ ] En Render Dashboard → Logs, verificar "migration completed"
  - [ ] No debe haber errores de conexión

- [ ] Verificar CORS:
  ```powershell
  curl -H "Origin: https://passion-fitness-web.vercel.app" \
       -H "Access-Control-Request-Method: POST" \
       -X OPTIONS https://passion-fitness-api.onrender.com/api/auth/login/
  ```

### Frontend

- [ ] Cargar https://passion-fitness-web.vercel.app
- [ ] No debe haber errores en Console
- [ ] Verificar que conecta con Backend:
  - [ ] Network tab → Ver requests a passion-fitness-api.onrender.com
  - [ ] Verificar que retornan 200/201 (no 403 CORS)

### Funcionalidad

- [ ] Login funciona con credenciales de administrador
- [ ] Dashboard se carga correctamente
- [ ] Búsqueda de miembros funciona
- [ ] Crear nuevo pago funciona
- [ ] Generar reportes funciona

## Fase 7: Crear Cuenta de Administrador

- [ ] En Render Dashboard, ir a tu Web Service
- [ ] Click **Shell**
- [ ] Ejecutar:
  ```bash
  python manage.py createsuperuser
  ```
  - Usuario: `admin`
  - Email: `admin@tuempresa.com`
  - Contraseña: `<contraseña-fuerte>`

## Fase 8: Configuración Avanzada (Opcional)

### Dominio Personalizado

**Render (Backend):**
- [ ] Ir a Settings → **Custom Domain**
- [ ] Agregar dominio (ej: api.passion-fitness.com)
- [ ] Seguir instrucciones DNS

**Vercel (Frontend):**
- [ ] Project Settings → **Domains**
- [ ] Agregar dominio (ej: passion-fitness.com)
- [ ] Seguir instrucciones DNS

### Backups Automáticos

**PostgreSQL en Render:**
- [ ] Ir a BD settings
- [ ] Habilitar **Automated Backups**
- [ ] Elegir frecuencia diaria

### Monitoreo y Alertas

**Render:**
- [ ] Settings → **Notifications**
- [ ] Habilitar alertas de deploy y errores
- [ ] Email: tu correo

**Vercel:**
- [ ] Project Settings → **Notifications**
- [ ] Habilitar alertas
- [ ] Email: tu correo

## Fase 9: Documentación y Acceso

- [ ] Guardar URLs importantes:
  - Backend: https://passion-fitness-api.onrender.com
  - Frontend: https://passion-fitness-web.vercel.app
  - Admin: https://passion-fitness-api.onrender.com/admin
  
- [ ] Guardar credenciales en gestor de contraseñas seguro:
  - Render API Key
  - Vercel API Key
  - Admin Django credentials

- [ ] Compartir URLs con equipo

## Troubleshooting Rápido

| Problema | Solución |
|----------|----------|
| Error "Database does not exist" | Render ejecutó migraciones? Ver logs |
| Error CORS | Verificar DJANGO_CORS_ALLOWED_ORIGINS en Render |
| Error 404 en Frontend | Verificar VITE_API_URL en Vercel |
| Build falla en Render | Ver logs completos, revisar requirements.txt |
| Build falla en Vercel | npm install local, revisar vite.config.js |

## Post-Despliegue

- [ ] Realizar backup manual de BD (Render provides this)
- [ ] Cambiar contraseña de admin cada 90 días
- [ ] Revisar logs regularmente
- [ ] Monitorear uso de recursos en Render
- [ ] Testing manual de flujos críticos semanales

---

**Estado**: 📋 Checklist completo
**Versión**: 1.0
**Próxima revisión**: Después de primer despliegue
