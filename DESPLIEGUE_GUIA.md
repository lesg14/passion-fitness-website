# 🚀 Guía de Despliegue: Render + Vercel

**Passion Fitness** desplegado en producción en ~1 hora.

---

## 📋 Requisitos

- Cuentas en [Render.com](https://render.com) y [Vercel.com](https://vercel.com)
- Repositorio GitHub con rama `production`
- Código actualizado (Procfile, runtime.txt, requirements.txt ✅ ya está)

---

## ⚡ Timeline

| Paso | Plataforma | Duración |
|------|-----------|----------|
| Preparación local | Local | 10 min |
| Backend | Render | 20 min |
| Frontend | Vercel | 15 min |
| Verificación | Ambas | 10 min |
| **TOTAL** | - | **~55 min** |

---

## 1️⃣ Preparación Local (10 min)

### Crear archivos `.env` (nunca comitear)

**Backend:**
```powershell
cd backend
echo "DJANGO_DEBUG=True" > .env
echo "DJANGO_SECRET_KEY=local-only-key" >> .env
echo "DB_ENGINE=sqlite" >> .env
```

**Frontend:**
```powershell
cd frontend
echo "VITE_API_URL=http://localhost:8000" > .env.local
echo "VITE_DEBUG=true" >> .env.local
```

### Verificar que funciona localmente

```powershell
# Terminal 1: Backend
cd backend
python manage.py runserver

# Terminal 2: Frontend
cd frontend
npm run dev
# Abrir http://localhost:5173
# Probar login
```

### Verificar rama production en Git

```powershell
git branch -a
# Deberías ver: * production

# Si no existe, crearla:
git checkout -b production
```

### Commit y push (cuando estés listo)

```powershell
# Tu código ya está commitado (a6d09eb)
git push -u origin production
```

---

## 2️⃣ Render Backend (20 min)

### Crear PostgreSQL

1. Ir a [render.com/dashboard](https://dashboard.render.com)
2. **Databases** → **New** → **PostgreSQL**
3. Nombre: `passion-fitness-db`
4. Plan: Starter
5. Crear
6. **Copiar `DATABASE_URL`** (Render la proporciona)

### Crear Redis (Opcional, mejora performance)

1. **Redis** → **New** → **Redis**
2. Nombre: `passion-fitness-cache`
3. Plan: Starter
4. Crear
5. **Copiar `REDIS_URL`**

### Crear Web Service (Backend)

1. **Web Service** → **New** → **Web Service**
2. Conectar GitHub (passion-fitness-website)
3. Rama: `production`
4. Nombre: `passion-fitness-api`
5. Plan: Starter ($7/mes)

**Build Command:**
```
pip install -r requirements.txt && python manage.py collectstatic --noinput && python manage.py migrate
```

**Start Command:**
```
gunicorn config.wsgi:application --bind 0.0.0.0:$PORT
```

**Environment Variables** (agregar estas):

```
DJANGO_DEBUG=False
DJANGO_SECRET_KEY=<generar abajo>
DJANGO_ALLOWED_HOSTS=passion-fitness-api.onrender.com
DJANGO_CORS_ALLOWED_ORIGINS=https://passion-fitness-web.vercel.app
DJANGO_CSRF_TRUSTED_ORIGINS=https://passion-fitness-web.vercel.app
DB_ENGINE=postgresql
```

**Generar SECRET_KEY** (local):
```powershell
python -c "import secrets; print(secrets.token_urlsafe(64))"
# Copiar el valor y pegar en DJANGO_SECRET_KEY arriba
```

Render **proporciona automáticamente:**
- `DATABASE_URL` (de PostgreSQL)
- `REDIS_URL` (si creaste Redis)

6. Click **Create Web Service**
7. Esperar a que complete (ver "Build succeeded" en Logs)
8. Crear admin:

```bash
# En Render Dashboard → tu servicio → Shell
python manage.py createsuperuser
# Username: admin
# Email: admin@ejemplo.com
# Password: <fuerte>
```

---

## 3️⃣ Vercel Frontend (15 min)

### Verificar que vite.config.js está actualizado

✅ Ya está. Contiene:
- `outDir: 'dist'`
- `define` con `VITE_API_URL`

### Deploy

**Opción A: Dashboard**

1. Ir a [vercel.com](https://vercel.com)
2. **Add New** → **Project**
3. Importar repositorio (passion-fitness-website)
4. Framework: **React**
5. Root Directory: `frontend`
6. Create

**Opción B: CLI**

```powershell
npm install -g vercel
cd frontend
vercel --prod
```

### Configurar Variables de Entorno

1. Vercel Dashboard → tu proyecto → **Settings** → **Environment Variables**
2. Agregar:
   ```
   VITE_API_URL = https://passion-fitness-api.onrender.com
   ```
3. Redeploy automático

---

## 4️⃣ Verificación (10 min)

### Backend OK?

```powershell
# Desde cualquier terminal
curl https://passion-fitness-api.onrender.com/api/auth/csrf/
# Debería retornar: {"csrfToken":"..."}
```

### Frontend OK?

```
Abrir: https://passion-fitness-web.vercel.app
Verificar: No hay errores en Console (F12)
```

### Funciona todo?

1. Login: usuario `admin`, contraseña que creaste
2. Cargar dashboard
3. Crear un pago de prueba
4. Generar reporte

---

## 🆘 Troubleshooting Rápido

| Error | Solución |
|-------|----------|
| **"Database does not exist"** | Ver Render Logs → `python manage.py migrate` ejecutó? |
| **"ALLOWED_HOSTS"** | Render Environment: `DJANGO_ALLOWED_HOSTS=passion-fitness-api.onrender.com` |
| **CORS error en Frontend** | Backend: `DJANGO_CORS_ALLOWED_ORIGINS=https://passion-fitness-web.vercel.app` |
| **Frontend → "localhost:8000"** | Vercel: Verificar `VITE_API_URL=https://passion-fitness-api.onrender.com` |
| **"CSRF token missing"** | Frontend: Verificar `src/api.js` obtiene token y lo envía |
| **Migraciones no ejecutaron** | Render Shell: `python manage.py migrate` manual |

**Para debugging:**
- Render: Dashboard → tu servicio → **Logs** (en vivo)
- Vercel: Dashboard → Deployments → **Logs**
- Frontend Console: F12 → Console
- Network: F12 → Network (ver requests a API)

---

## 🔧 Comandos Útiles

```bash
# En Render Shell
python manage.py migrate           # Ejecutar migraciones
python manage.py createsuperuser   # Crear admin
python manage.py dbshell           # Acceder a BD
python manage.py shell             # Consola Django

# Verificar estado
curl https://passion-fitness-api.onrender.com/api/auth/csrf/
curl -H "Origin: https://passion-fitness-web.vercel.app" \
  -H "Access-Control-Request-Method: POST" \
  -X OPTIONS https://passion-fitness-api.onrender.com/api/auth/login/
```

---

## 📌 Configuración Ya Lista

| Archivo | Qué hace |
|---------|----------|
| **Procfile** | Render: ejecuta migraciones + gunicorn |
| **runtime.txt** | Python 3.11.0 |
| **requirements.txt** | Todas las dependencias (gunicorn, psycopg, django-cors-headers, etc.) |
| **settings.py** | CORS, CSRF, HTTPS, Bases de datos ✅ ya configurado |
| **vite.config.js** | Build output, manual chunks ✅ ya actualizado |

---

## ✅ Post-Despliegue

1. **Habilitar backups automáticos**
   - Render: tu BD → Settings → Automated Backups

2. **Monitorear logs regularmente**
   - Render/Vercel Dashboards

3. **Cambios futuros**
   ```
   git push origin production
   # Render + Vercel redeploy automáticamente
   ```

4. **Dominio personalizado** (opcional)
   - Render: Settings → Custom Domain
   - Vercel: Project Settings → Domains
   - Configurar DNS

---

## 💰 Costos

- Render Web Service: $7/mes
- PostgreSQL: Gratuito (Starter)
- Redis: Gratuito (Starter)
- Vercel: Gratuito (Hobby)
- **Total: $7/mes**

---

## 🎯 URLs Finales

```
Frontend: https://passion-fitness-web.vercel.app
Backend: https://passion-fitness-api.onrender.com
Admin: https://passion-fitness-api.onrender.com/admin
```

---

**¡Listo! Tu app está en producción.** 🎉

Para más detalles, consulta los comentarios en:
- [backend/config/settings.py](backend/config/settings.py) - Configuración Django
- [frontend/vite.config.js](frontend/vite.config.js) - Build config
- [backend/Procfile](backend/Procfile) - Instrucciones Render

---

*Versión 1.0 | 2026-12-07*
