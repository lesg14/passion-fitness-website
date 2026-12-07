# 🔧 Troubleshooting: Despliegue Render + Vercel

Soluciones rápidas para problemas comunes durante el despliegue.

---

## 🚀 Backend (Render)

### Error: "Database does not exist"

**Síntomas:**
```
psycopg2.OperationalError: could not connect to server
```

**Soluciones:**

1. **Verificar variables de entorno en Render**
   - Dashboard → tu servicio web → Environment
   - Revisar que `DATABASE_URL` está presente
   - Render la proporciona automáticamente al crear la BD

2. **Revisar logs de migración**
   - Dashboard → Logs
   - Buscar "migrate" para ver si se ejecutó
   - Si falta, agregar a Procfile:
     ```
     release: python manage.py migrate
     ```

3. **Forzar redeploy**
   - Dashboard → tu servicio
   - Click **Manual Deploy**
   - Esperar a que complete

**Verificación:**
```bash
# En Render Shell
python manage.py dbshell
# Si entra, la BD está OK
```

---

### Error: "ALLOWED_HOSTS"

**Síntomas:**
```
DisallowedHost at /api/...
Invalid HTTP_HOST header: 'passion-fitness-api.onrender.com'
```

**Solución:**

1. Render Dashboard → Environment
2. Verificar/agregar:
   ```
   DJANGO_ALLOWED_HOSTS=passion-fitness-api.onrender.com,localhost,127.0.0.1
   ```
3. Click **Manual Deploy**

**Nota:** Render cambia el dominio ocasionalmente. Verificar en Render Dashboard → tu servicio web para ver el URL actual.

---

### Error: "CORS origin not allowed"

**Síntomas (en Frontend Console):**
```
Access to XMLHttpRequest at 'https://passion-fitness-api.onrender.com/api/...' 
from origin 'https://passion-fitness-web.vercel.app' has been blocked by CORS policy
```

**Soluciones:**

1. **Backend:** Verificar variables CORS en Render
   ```
   DJANGO_CORS_ALLOWED_ORIGINS=https://passion-fitness-web.vercel.app,https://tudominio.com
   DJANGO_CSRF_TRUSTED_ORIGINS=https://passion-fitness-web.vercel.app,https://tudominio.com
   ```

2. **Verificar que django-cors-headers está instalado**
   ```
   # En requirements.txt
   django-cors-headers>=4.3,<5
   ```

3. **Verificar INSTALLED_APPS en settings.py**
   ```python
   INSTALLED_APPS = [
       ...
       'corsheaders',  # Debe estar presente
       ...
   ]
   ```

4. **Verificar MIDDLEWARE en settings.py**
   ```python
   MIDDLEWARE = [
       'corsheaders.middleware.CorsMiddleware',  # Debe ser primero
       'django.middleware.security.SecurityMiddleware',
       ...
   ]
   ```

5. **Redeploy**
   ```
   git push origin production
   ```
   Render redeploy automáticamente

---

### Error: "SECRET_KEY not configured"

**Síntomas:**
```
ImproperlyConfigured: Define DJANGO_SECRET_KEY para entornos que no sean de desarrollo
```

**Solución:**

1. **Generar SECRET_KEY (local)**
   ```powershell
   python -c "import secrets; print(secrets.token_urlsafe(64))"
   ```
   Output: `AbCdEfGhIjKlMnOpQrStUvWxYz...`

2. **Agregar a Render Environment**
   - Dashboard → tu servicio → Environment
   - Agregar:
     ```
     DJANGO_SECRET_KEY=<valor-copiado-arriba>
     ```

3. **Manual Deploy**

**Importante:** Nunca comitear SECRET_KEY en Git

---

### Error: "Port already in use"

**Síntomas:**
```
Error: listen EADDRINUSE: address already in use :::PORT
```

**Solución (Local):**

```powershell
# Encontrar proceso
netstat -ano | findstr :8000

# Matar proceso (donde PID es el número)
taskkill /PID <PID> /F

# O cambiar puerto en manage.py runserver
python manage.py runserver 8001
```

**En Render:** No es un problema común, Render gestiona puertos automáticamente

---

### Error: "Static files not served"

**Síntomas:**
- CSS/JS no cargan
- 404 en archivos estáticos
- Dashboard sin estilos

**Soluciones:**

1. **Verificar STATIC_ROOT en settings.py**
   ```python
   STATIC_ROOT = BASE_DIR / 'staticfiles'
   ```

2. **Verificar STATIC_URL**
   ```python
   STATIC_URL = 'static/'
   ```

3. **Build command debe incluir collectstatic**
   ```
   pip install -r requirements.txt && python manage.py collectstatic --noinput
   ```
   (Ya está en Procfile de ejemplo)

4. **Usar WhiteNoise para servir estáticos**
   - Agregar a requirements.txt:
     ```
     whitenoise>=6.5,<7
     ```
   - Agregar a MIDDLEWARE en settings.py:
     ```python
     MIDDLEWARE = [
         'django.middleware.security.SecurityMiddleware',
         'whitenoise.middleware.WhiteNoiseMiddleware',  # Aquí
         ...
     ]
     ```

5. **Redeploy**

---

### Error: "Redis connection refused"

**Síntomas:**
```
ConnectionError: Error -1 connecting to localhost:6379. Connection refused.
```

**Soluciones:**

1. **Si Redis es opcional:**
   - Comentar CACHES en settings.py o no configurar DJANGO_CACHE_URL
   - Usar caché en memoria por defecto (menos eficiente pero funciona)

2. **Si necesitas Redis:**
   - Crear instancia Redis en Render:
     - Dashboard → Redis → New → Redis
     - Esperar a que esté lista
   - Copiar `REDIS_URL` proporcionada
   - Agregar a Environment:
     ```
     DJANGO_CACHE_URL=redis://default:CONTRASEÑA@host:6379/0
     ```
   - Manual Deploy

3. **Verificar conexión (en Shell de Render)**
   ```bash
   python manage.py shell
   from django.core.cache import cache
   cache.set('test', 'value')
   print(cache.get('test'))  # Debería imprimir 'value'
   ```

---

## 🎨 Frontend (Vercel)

### Error: "Cannot find module 'react'"

**Síntomas:**
```
Error: Module not found: Can't resolve 'react'
```

**Soluciones:**

1. **Local: reinstalar dependencias**
   ```powershell
   cd frontend
   rm node_modules -Recurse -Force
   npm install
   npm run build
   ```

2. **Verificar package.json**
   - Debe contener react y react-dom:
     ```json
     "dependencies": {
       "react": "^18.3.1",
       "react-dom": "^18.3.1"
     }
     ```

3. **Redeploy en Vercel**
   - Vercel Dashboard → tu proyecto
   - Click **Redeploy**

---

### Error: "VITE_API_URL undefined"

**Síntomas:**
- Requests a `undefined/api/...` en Network tab
- API calls fallan
- Console: `Cannot read property of undefined`

**Soluciones:**

1. **Verificar variables en Vercel**
   - Project Settings → Environment Variables
   - Verificar que existe: `VITE_API_URL`
   - Valor: `https://passion-fitness-api.onrender.com`

2. **Redeploy**
   - Vercel Dashboard → tu proyecto → Redeploy

3. **Verificar en frontend/vite.config.js**
   ```javascript
   define: {
       'process.env.VITE_API_URL': JSON.stringify(
           process.env.VITE_API_URL || 'http://localhost:8000'
       ),
   }
   ```

4. **Verificar en src/api.js**
   ```javascript
   const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000';
   console.log('API_URL:', API_URL); // Debería imprimir URL correcta
   ```

---

### Error: "Build failed"

**Síntomas (Vercel Logs):**
```
npm ERR! build failed with 1 error
```

**Soluciones:**

1. **Local: verificar que build funciona**
   ```powershell
   cd frontend
   npm install
   npm run build
   ```
   Debe crear carpeta `dist/`

2. **Revisar logs en Vercel**
   - Vercel Dashboard → tu proyecto → Deployments
   - Click en deploy fallido → Logs
   - Leer mensaje de error específico

3. **Problemas comunes**
   - Faltan dependencias: `npm install`
   - vite.config.js con errores: revisar sintaxis
   - Archivos con problemas: revisar en console local

4. **Redeploy**
   ```powershell
   cd frontend
   git add .
   git commit -m "Fix build error"
   git push origin production
   ```
   Vercel redeploy automáticamente

---

### Error: "CORS origin not allowed"

**Síntomas (Frontend Console):**
```
Access to XMLHttpRequest... has been blocked by CORS policy
```

**Solución:** Ver sección [Backend - Error CORS](#error-cors-origin-not-allowed) arriba

---

### Error: "CSRF token missing"

**Síntomas:**
```
403 Forbidden: CSRF token missing
```

**Soluciones:**

1. **Verificar que se obtiene CSRF token**
   - Revisar src/api.js:
     ```javascript
     const csrfToken = await getCSRFToken();  // Debe existir esta función
     ```

2. **Verificar que se envía en headers**
   ```javascript
   const response = await fetch(url, {
       method: 'POST',
       headers: {
           'X-CSRFToken': csrfToken,  // Debe estar aquí
           ...
       },
       credentials: 'include',  // Importante para cookies
   });
   ```

3. **Backend: Verificar settings.py**
   ```python
   CSRF_COOKIE_HTTPONLY = False  # Permitir JS acceso
   CSRF_COOKIE_SECURE = not DEBUG  # True en producción
   CSRF_COOKIE_SAMESITE = 'Lax'
   ```

4. **Si sigue fallando:**
   - Backend: Redeploy
   - Frontend: Hard refresh (Ctrl+Shift+R)
   - Eliminar cookies del navegador y reintentar

---

### Error: "Page not found (404)"

**Síntomas:**
- Rutas no funcionan
- Recarga de página = 404
- SPA routing broken

**Soluciones:**

1. **Vercel necesita rewrite para SPA**
   - Crear `frontend/vercel.json`:
     ```json
     {
       "rewrites": [
         {
           "source": "/(.*)",
           "destination": "/index.html"
         }
       ]
     }
     ```

2. **Redeploy**
   ```powershell
   cd frontend
   git add vercel.json
   git commit -m "Add vercel.json for SPA routing"
   git push origin production
   ```

---

## 🔄 Ambos (Frontend + Backend)

### Problema: "Frontend conecta a Backend local en producción"

**Síntomas:**
- Frontend intenta conectar a localhost:8000
- Requests fallan
- API_URL es localhost

**Soluciones:**

1. **Verificar VITE_API_URL en Vercel**
   - Project Settings → Environment Variables
   - Debe ser: `https://passion-fitness-api.onrender.com`
   - NO `http://localhost:8000`

2. **Vercel: Redeploy completo**
   - Dashboard → Redeploy
   - Esperar a que complete

3. **Frontend local: Verificar .env.local**
   ```env
   VITE_API_URL=http://localhost:8000  # Solo para desarrollo
   ```

---

### Problema: "Credenciales no funciona en producción"

**Síntomas:**
- Login funciona local
- Login no funciona en producción
- Cookies no persisten

**Soluciones:**

1. **Backend: Verificar SECURE_COOKIE_*en settings.py**
   ```python
   SESSION_COOKIE_SECURE = not DEBUG  # True en prod
   SESSION_COOKIE_HTTPONLY = True
   SESSION_COOKIE_SAMESITE = 'Lax'
   ```

2. **Frontend: Verificar credentials en fetch**
   ```javascript
   const response = await fetch(url, {
       credentials: 'include',  // Crítico para cookies
       ...
   });
   ```

3. **CORS debe permitir credentials**
   ```python
   CORS_ALLOW_CREDENTIALS = True
   ```

4. **Verificar que dominio matches**
   - Frontend: `https://passion-fitness-web.vercel.app`
   - Backend: `https://passion-fitness-api.onrender.com`
   - Ambos deben estar en CORS_ALLOWED_ORIGINS

5. **Redeploy ambos**

---

### Problema: "Migraciones no ejecutaron"

**Síntomas:**
- Base de datos vacía
- Error "table does not exist"
- 500 errors en muchos endpoints

**Soluciones:**

1. **Verificar que Procfile tiene migrate**
   ```
   release: python manage.py migrate
   web: gunicorn config.wsgi --log-file -
   ```

2. **Verificar logs en Render**
   - Dashboard → Logs
   - Buscar "migrate"
   - Verificar que ejecutó sin errores

3. **Forzar migración manual**
   - Render Dashboard → tu servicio → Shell
   - Ejecutar:
     ```bash
     python manage.py migrate
     python manage.py createsuperuser  # Si falta admin
     ```

4. **Redeploy**
   ```powershell
   git push origin production
   ```

---

## 📊 Monitoreo y Logs

### Ver logs en Render

```
Dashboard → tu servicio web → Logs
```

**Filtrar por:**
- "ERROR" → Ver errores
- "migrate" → Ver migraciones
- "psycopg" → Ver errores de BD
- "CORS" → Ver problemas CORS

### Ver logs en Vercel

```
Dashboard → tu proyecto → Deployments → [seleccionar deployment] → Logs
```

### Ver logs local

**Backend:**
```powershell
cd backend
python manage.py runserver --verbosity 2
```

**Frontend:**
```powershell
cd frontend
npm run dev
```

Abrir DevTools (F12) → Console y Network

---

## 🆘 Si Nada Funciona

1. **Verificar que código está en rama `production` de GitHub**
   ```powershell
   git branch -a
   git status
   ```

2. **Render:**
   - Dashboard → tu servicio → Settings → Delete Service
   - Crear nuevo servicio desde cero
   - Verificar variables de entorno

3. **Vercel:**
   - Dashboard → tu proyecto → Settings → Delete
   - Crear nuevo proyecto desde cero

4. **Backend local:**
   ```powershell
   cd backend
   python manage.py runserver 0.0.0.0:8000
   ```
   - Debe funcionar sin errores

5. **Frontend local:**
   ```powershell
   cd frontend
   npm run dev
   ```
   - Debe funcionar sin errores

6. **Contactar soporte:**
   - Render: [render.com/support](https://render.com/support)
   - Vercel: [vercel.com/help](https://vercel.com/help)

---

**Última actualización**: 2026-12-07
**Versión**: 1.0
