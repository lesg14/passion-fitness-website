# 📋 Resumen Ejecutivo: Despliegue Passion Fitness

Guía visual y resumida del despliegue en producción.

---

## 🎯 Objetivo

Desplegar **Passion Fitness** en producción con:
- **Backend**: Render (Django + PostgreSQL + Redis)
- **Frontend**: Vercel (React/Vite)
- **Dominio**: Personalizado (opcional)

---

## 📊 Arquitectura Producción

```
┌─────────────────────────────────────────────────────────────┐
│                     USUARIO FINAL                           │
│                                                              │
│  Navegador → https://passion-fitness-web.vercel.app        │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ↓
        ┌──────────────────────────────┐
        │  VERCEL (Frontend)           │
        │  - React App                 │
        │  - Vite Build                │
        │  - CDN Global                │
        └──────────────┬───────────────┘
                       │ HTTPS
                       ↓
        ┌──────────────────────────────────────┐
        │  RENDER (Backend)                    │
        │  ┌─────────────────────────────────┐ │
        │  │ Django API                      │ │
        │  │ - REST Endpoints                │ │
        │  │ - CORS/CSRF Enabled             │ │
        │  │ - Gunicorn Server               │ │
        │  └─────────────────────────────────┘ │
        │                                      │
        │  ┌─────────────────────────────────┐ │
        │  │ PostgreSQL (Render DB)          │ │
        │  │ - Members, Payments, etc.       │ │
        │  │ - Automatic Backups             │ │
        │  └─────────────────────────────────┘ │
        │                                      │
        │  ┌─────────────────────────────────┐ │
        │  │ Redis (Render Cache)            │ │
        │  │ - Session Cache                 │ │
        │  │ - Performance Optimization      │ │
        │  └─────────────────────────────────┘ │
        │                                      │
        │  https://passion-fitness-api.onrender.com
        └──────────────────────────────────────┘
```

---

## ⏱️ Timeline Estimado

| Fase | Tiempo | Pasos |
|------|--------|-------|
| **Preparación** | 15 min | Setup local, archivos de config |
| **Git Setup** | 5 min | Crear rama production, push |
| **Render BD** | 2 min | Crear PostgreSQL |
| **Render Cache** | 2 min | Crear Redis (opcional) |
| **Render Deploy** | 10 min | Crear Web Service, migraciones |
| **Vercel Deploy** | 5 min | Conectar GitHub, build |
| **Verificación** | 10 min | Testing y troubleshooting |
| **Total** | **~50 min** | **Desde cero a producción** |

---

## 📝 Checklist Rápido (Orden de Ejecución)

### Día 1: Preparación (15 min)

- [ ] Descargar / actualizar archivos:
  - [ ] `Procfile` → backend/
  - [ ] `runtime.txt` → backend/
  - [ ] `requirements.txt` ← actualizado
  - [ ] `vite.config.js` ← actualizado
  - [ ] `.env.example` → backend/
  - [ ] `.env.example` → frontend/

- [ ] Crear rama production:
  ```powershell
  git checkout -b production
  ```

- [ ] Push a GitHub:
  ```powershell
  git add .
  git commit -m "Preparacion para produccion"
  git push -u origin production
  ```

### Día 2: Render Backend (20 min)

**Crear Base de Datos:**

1. Ir a [render.com/dashboard](https://dashboard.render.com)
2. Click **Databases** → **New** → **PostgreSQL**
3. Nombre: `passion-fitness-db`
4. Plan: Starter
5. Crear
6. Copiar `DATABASE_URL` (te la proporciona)

**Crear Caché (Opcional):**

1. Click **Redis** → **New**
2. Nombre: `passion-fitness-cache`
3. Plan: Starter
4. Crear
5. Copiar `REDIS_URL`

**Crear Web Service:**

1. Click **Web Service** → **New**
2. Conectar GitHub (passion-fitness-website)
3. Rama: `production`
4. Nombre: `passion-fitness-api`

**Configurar Build:**
```
Build: pip install -r requirements.txt && python manage.py collectstatic --noinput
Start: gunicorn config.wsgi --bind 0.0.0.0:$PORT
```

**Configurar Environment Variables:**
```
DJANGO_DEBUG=False
DJANGO_SECRET_KEY=<generar-con-python-secrets>
DJANGO_ALLOWED_HOSTS=passion-fitness-api.onrender.com
DJANGO_CORS_ALLOWED_ORIGINS=https://passion-fitness-web.vercel.app
DJANGO_CSRF_TRUSTED_ORIGINS=https://passion-fitness-web.vercel.app
DB_ENGINE=postgresql
```

Render proporciona `DATABASE_URL` automáticamente.

5. Click **Create Web Service**
6. Esperar a que complete (~5-10 min)
7. Verificar en Logs: "Build succeeded"

**Crear Admin:**

1. Click en tu servicio web
2. Click **Shell**
3. Ejecutar:
   ```bash
   python manage.py createsuperuser
   # Usuario: admin
   # Email: admin@example.com
   # Contraseña: <fuerte>
   ```

### Día 3: Vercel Frontend (15 min)

**Opción A: Dashboard**

1. Ir a [vercel.com](https://vercel.com)
2. Click **Add New** → **Project**
3. Importar repositorio (passion-fitness-website)
4. Framework: **React**
5. Root: `frontend`
6. Build: `npm run build`
7. Output: `dist`
8. Create

**Opción B: CLI**

```powershell
npm install -g vercel
cd frontend
vercel --prod
```

**Configurar Variables:**

1. Vercel Dashboard → tu proyecto
2. Settings → **Environment Variables**
3. Agregar:
   ```
   VITE_API_URL=https://passion-fitness-api.onrender.com
   ```
4. Redeploy automático

### Día 4: Verificación (10 min)

**Backend OK?**
```powershell
curl https://passion-fitness-api.onrender.com/api/auth/csrf/
# Debería retornar {"csrfToken":"..."}
```

**Frontend OK?**
- Abrir https://passion-fitness-web.vercel.app
- No debe haber errores en Console (F12)

**Login OK?**
- Usuario: `admin`
- Contraseña: (la que creaste)
- Debe entrar al dashboard

**Dashboard OK?**
- Ver miembros
- Crear pago
- Generar reportes
- TODO debe funcionar

---

## 🎓 Conceptos Clave

### Render

**Web Service** = Servidor donde corre Django
- Auto-escalable
- Migraciones automáticas (Procfile)
- SSL/TLS incluido
- Logs en tiempo real

**PostgreSQL** = Base de datos
- 100GB gratuitos (Starter)
- Backups automáticos
- Acceso desde Web Service automático
- Dashboard visual para mirar datos

**Redis** = Caché (opcional)
- Mejora performance
- Sesiones más rápidas
- Usar si BD es lenta

### Vercel

**Deployment** = Versión desplegada de tu Frontend
- Auto-build de Git
- Preview en cada PR
- Global CDN (muy rápido)
- SSL/TLS incluido

**Environment Variables** = Secretos para el build
- `VITE_API_URL` → URL del backend
- Diferentes por ambiente (dev, staging, prod)

---

## 🔐 Variables Críticas (No Olvidar)

| Variable | Backend | Frontend | Valor |
|----------|---------|----------|-------|
| `DJANGO_SECRET_KEY` | ✅ | - | Generar con secrets |
| `DJANGO_DEBUG` | ✅ | - | False |
| `DJANGO_ALLOWED_HOSTS` | ✅ | - | passion-fitness-api.onrender.com |
| `DJANGO_CORS_ALLOWED_ORIGINS` | ✅ | - | https://passion-fitness-web.vercel.app |
| `VITE_API_URL` | - | ✅ | https://passion-fitness-api.onrender.com |
| `DATABASE_URL` | ✅ | - | Render proporciona |
| `DB_ENGINE` | ✅ | - | postgresql |

---

## 🆘 Troubleshooting de 1 Minuto

| Problema | Causa | Solución |
|----------|-------|----------|
| **Frontend → "Can't reach API"** | Variables no actualizadas | Vercel: check ENV vars, Redeploy |
| **Backend → "ALLOWED_HOSTS"** | URL incorrecta en Django | Render: check DJANGO_ALLOWED_HOSTS |
| **Backend → "Database error"** | Migraciones no ejecutaron | Render: Shell → `python manage.py migrate` |
| **Frontend → "CORS error"** | Backend no permite origen | Render: check DJANGO_CORS_ALLOWED_ORIGINS |
| **Login → "CSRF error"** | Token no enviado | Frontend: check api.js getCSRFToken() |

---

## 📞 URLs Importantes

Una vez desplegado:

| Recurso | URL |
|---------|-----|
| **Frontend** | https://passion-fitness-web.vercel.app |
| **Backend** | https://passion-fitness-api.onrender.com |
| **Admin Django** | https://passion-fitness-api.onrender.com/admin |
| **Render Dashboard** | https://dashboard.render.com |
| **Vercel Dashboard** | https://vercel.com/dashboard |
| **GitHub Repo** | https://github.com/tu-usuario/passion-fitness-website |

---

## 📚 Próximas Optimizaciones

Después de desplegar:

1. **Dominio Personalizado**
   - Render + Vercel soportan dominios custom
   - Configurar DNS
   - SSL automático

2. **Monitoring**
   - Habilitar alertas en Render
   - Habilitar alertas en Vercel
   - Recibir notificaciones en email

3. **Backups**
   - Render: Habilitar backups automáticos de BD
   - Programar diarios

4. **Performance**
   - Render: Monitorear CPU/RAM
   - Vercel: Usar Web Vitals
   - Optimizar imágenes si es necesario

5. **CI/CD Avanzado**
   - Agregar tests en GitHub Actions
   - Testing automático antes de deploy
   - Staging environment

---

## ✅ Post-Despliegue Verificación Completa

Una vez que todo funciona:

```powershell
# 1. Backend responde
curl https://passion-fitness-api.onrender.com/api/auth/csrf/ -v

# 2. Frontend carga
curl https://passion-fitness-web.vercel.app -I

# 3. CORS funciona
curl -i -H "Origin: https://passion-fitness-web.vercel.app" \
  -H "Access-Control-Request-Method: POST" \
  -X OPTIONS https://passion-fitness-api.onrender.com/api/auth/login/

# 4. Login funciona
# Abrir Frontend, login con admin:password

# 5. Dashboard funciona
# Navegar por la app, crear datos de prueba
```

---

## 📊 Resumen de Costos

| Servicio | Gratuito | Pagado |
|----------|----------|--------|
| **Render Web Service** | ✅ $7/mes | - |
| **PostgreSQL (100GB)** | ✅ Starter | - |
| **Redis** | ✅ Starter | - |
| **Vercel Hobby** | ✅ Ilimitado | - |
| **Dominio personalizado** | ❌ | ~$12/año |
| **SSL/TLS** | ✅ Incluido | - |

**Total aproximado en producción:** $7-15/mes

---

## 📞 Support

Si algo no funciona:

1. **Ver TROUBLESHOOTING_DEPLOYMENT.md** (soluciones completas)
2. **Ver logs en Dashboard**:
   - Render: Dashboard → Logs
   - Vercel: Dashboard → Deployments → Logs
3. **Consultar documentación oficial**:
   - Render: render.com/docs
   - Vercel: vercel.com/docs

---

**🎉 ¡Listo! Tu app está en producción**

**Próximo paso:** Monitorear y mantener actualizado

---

*Versión: 1.0*  
*Fecha: 2026-12-07*  
*Estado: ✅ Listo para producción*
