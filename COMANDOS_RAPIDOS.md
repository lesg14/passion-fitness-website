# ⚡ Comandos Rápidos: Despliegue Render + Vercel

Referencia rápida de comandos para despliegue y troubleshooting.

---

## 🔧 Preparación Local

### Crear rama de producción

```powershell
git checkout -b production
```

### Verificar cambios

```powershell
git status
```

### Actualizar dependencias (Backend)

```powershell
cd backend
pip install -r requirements.txt
pip install gunicorn python-decouple dj-database-url whitenoise django-cors-headers
pip freeze > requirements.txt
```

### Actualizar dependencias (Frontend)

```powershell
cd frontend
npm install
npm run build  # Verificar que build funciona
```

### Correr verificación pre-despliegue

```powershell
cd C:\Users\luiss\Documentos\Proyectos\Personal\passion-fitness-website
.\verify-deployment.ps1
```

---

## 📤 Commits y Push

### Agregar todos los cambios

```powershell
git add .
```

### Commit con mensaje

```powershell
git commit -m "Preparacion para despliegue en Render y Vercel"
```

### Push a rama production

```powershell
git push -u origin production
```

### Push futuros

```powershell
git push origin production
```

---

## 🚀 Render (Backend)

### Crear SECRET_KEY

```powershell
python -c "import secrets; print(secrets.token_urlsafe(64))"
```

### Conectar Shell de Render

```bash
# En Render Dashboard → tu servicio web → Shell
# Luego ejecutar comandos:

python manage.py migrate           # Ejecutar migraciones
python manage.py createsuperuser   # Crear admin
python manage.py shell             # Entrar a consola Django
```

### Crear superusuario

```bash
python manage.py createsuperuser
# Username: admin
# Email: admin@example.com
# Password: <contraseña>
```

### Verificar BD

```bash
python manage.py dbshell
# Debería conectar a PostgreSQL
# Type: \q para salir
```

### Ver migraciones

```bash
python manage.py showmigrations
```

### Revertir migración (si es necesario)

```bash
python manage.py migrate app_name 0001  # Volver a 0001
```

### Recolectar estáticos

```bash
python manage.py collectstatic --noinput
```

### Ver logs en tiempo real

```
Render Dashboard → tu servicio → Logs
# Aparecen en tiempo real mientras estés en la página
```

### Manual redeploy

```
Render Dashboard → tu servicio web → Manual Deploy
```

---

## 🎨 Vercel (Frontend)

### Instalar CLI de Vercel

```powershell
npm install -g vercel
```

### Deploy con CLI (primera vez)

```powershell
cd frontend
vercel
# Seguir instrucciones, enlazar proyecto
```

### Deploy con CLI (en producción)

```powershell
cd frontend
vercel --prod
```

### Preview antes de producción

```powershell
cd frontend
vercel --prod --preview
```

### Ver logs de deploy

```
Vercel Dashboard → tu proyecto → Deployments
# Click en deployment para ver logs
```

### Redeploy sin cambios

```
Vercel Dashboard → tu proyecto → Redeploy
```

### Ver variables de entorno

```
Vercel Dashboard → tu proyecto → Settings → Environment Variables
```

---

## 🧪 Testing (Local)

### Correr Backend local

```powershell
cd backend
python manage.py runserver 0.0.0.0:8000
```

### Correr Frontend local

```powershell
cd frontend
npm run dev
# Abre en http://localhost:5173
```

### Test de API Backend (en desarrollo)

```powershell
# Obtener CSRF token
curl http://localhost:8000/api/auth/csrf/

# Login
curl -X POST http://localhost:8000/api/auth/login/ `
  -H "Content-Type: application/json" `
  -d '{"username":"admin","password":"password"}'
```

### Test de CORS (desde Frontend)

```javascript
// En console del navegador (Frontend corriendo)
fetch('http://localhost:8000/api/auth/csrf/')
  .then(r => r.json())
  .then(d => console.log(d))
```

---

## 🔍 Verificaciones Post-Despliegue

### Verificar API Backend

```powershell
# Desde cualquier terminal
curl https://passion-fitness-api.onrender.com/api/auth/csrf/

# Debería retornar:
# {"csrfToken":"..."}
```

### Verificar Frontend carga

```powershell
# Abrir en navegador
https://passion-fitness-web.vercel.app

# O con curl
curl https://passion-fitness-web.vercel.app -I
# Debería retornar 200 OK
```

### Verificar CORS funciona

```powershell
curl -i -H "Origin: https://passion-fitness-web.vercel.app" `
  -H "Access-Control-Request-Method: POST" `
  -H "Access-Control-Request-Headers: Content-Type" `
  -X OPTIONS https://passion-fitness-api.onrender.com/api/auth/login/

# Debería tener headers Access-Control-Allow-Origin
```

### Verificar BD conectada

```bash
# En Render Shell
python manage.py dbshell
# SELECT 1;
# Should return (1,)
```

### Verificar migraciones ejecutadas

```bash
# En Render Shell
python manage.py showmigrations | grep -c "\[X\]"
# Debería mostrar número de migraciones ejecutadas
```

---

## 🐛 Debugging

### Ver error específico en Render

```
Render Dashboard → tu servicio → Logs → Buscar error
```

### Ver error en Vercel

```
Vercel Dashboard → Deployments → [deployment] → Logs
```

### Ver errores en Frontend

```javascript
// En DevTools (F12) → Console
// Aparecen todos los errores JavaScript

// En DevTools → Network tab
// Ver todas las requests y responses
```

### Ver errores en Backend (local)

```powershell
cd backend
python manage.py runserver --verbosity 2
# Muestra más información de debug
```

---

## 🔄 Actualizaciones y Redeploys

### Hacer cambios y redeploy (Backend)

```powershell
# 1. Hacer cambios en código
# 2. Commit
git add .
git commit -m "Descripcion del cambio"

# 3. Push (Render redeploy automáticamente)
git push origin production

# 4. Esperar a que complete en Render Dashboard
```

### Hacer cambios y redeploy (Frontend)

```powershell
# 1. Hacer cambios en código
# 2. Commit
git add .
git commit -m "Descripcion del cambio"

# 3. Push (Vercel redeploy automáticamente)
git push origin production

# 4. Esperar a que complete en Vercel Dashboard
```

### Redeploy forzado sin cambios

**Render:**
```
Dashboard → tu servicio → Manual Deploy
```

**Vercel:**
```
Dashboard → tu proyecto → Redeploy
```

---

## 🔐 Seguridad y Mantenimiento

### Generar nueva contraseña de admin

```bash
# En Render Shell
python manage.py changepassword admin
# Ingresar nueva contraseña
```

### Listar usuarios

```bash
# En Render Shell
python manage.py shell
>>> from django.contrib.auth.models import User
>>> User.objects.all()
```

### Crear nuevo usuario staff

```bash
# En Render Shell
python manage.py createsuperuser
```

### Limpiar base de datos de prueba (CUIDADO)

```bash
# En Render Shell
# NO HACER EN PRODUCCIÓN SIN BACKUP
python manage.py flush
```

### Backup manual de BD

```
Render Dashboard → tu BD (PostgreSQL) → Backups
# Click "Create manual backup"
```

### Ver tamaño de BD

```bash
# En Render Shell
python manage.py dbshell
# SELECT pg_database.datname, pg_size_pretty(pg_database_size(pg_database.datname)) 
# FROM pg_database 
# WHERE datname = 'passion_fitness';
```

---

## 📊 Monitoreo

### Ver recursos usados en Render

```
Render Dashboard → tu servicio → Logs → Estadísticas
```

### Ver costos en Vercel

```
Vercel Dashboard → Settings → Usage
```

### Monitorear Redis (si existe)

```bash
# En Render Shell
redis-cli
# PING
# DBSIZE
# FLUSHALL  (cuidado!)
```

---

## 🆘 Troubleshooting Rápido

### Reset todo localmente

```powershell
# Backend
cd backend
rm db.sqlite3
python manage.py migrate
python manage.py createsuperuser

# Frontend
cd frontend
rm node_modules -Recurse -Force
npm install
npm run dev
```

### Ver logs en vivo (Render)

```
Render Dashboard → tu servicio → Logs
# Aparecen nuevos logs en tiempo real
```

### Forzar GIT a rama production

```powershell
git fetch origin
git checkout production
git pull origin production
```

### Revertir último commit (cuidado)

```powershell
git revert HEAD
# O
git reset --hard HEAD~1
git push origin production --force
```

### Ver rama remota actual

```powershell
git branch -v
git branch -r  # Ramas remotas
```

---

## 📚 Recursos Útiles

| Recurso | URL |
|---------|-----|
| Render Dashboard | https://dashboard.render.com |
| Vercel Dashboard | https://vercel.com/dashboard |
| Docs Render | https://render.com/docs |
| Docs Vercel | https://vercel.com/docs |
| Django Docs | https://docs.djangoproject.com |
| React Docs | https://react.dev |
| Vite Docs | https://vitejs.dev |

---

**Versión**: 1.0
**Última actualización**: 2026-12-07
**Mantener actualizado** ⬆️
