# 🚀 Guía Rápida - Passion Fitness

## Accesos Rápidos

### Para Nuevos Desarrolladores
1. **Setup inicial**: [Puesta en Marcha](README.md#puesta-en-marcha-windows)
2. **Entender arquitectura**: [Decisiones de Arquitectura](README.md#decisiones-de-arquitectura)
3. **Stack tecnológico**: [Stack Tecnológico](README.md#stack-tecnológico)
4. **Estructura**: [Estructura del Proyecto](README.md#estructura-del-proyecto)

### Para Implementar Funcionalidades
1. **Qué puedo hacer**: [Capacidades del Sistema](README.md#capacidades-del-sistema)
2. **Qué NO puedo hacer**: [Restricciones y Limitaciones](README.md#restricciones-y-limitaciones)
3. **API disponible**: [API REST](README.md#api)
4. **Testing**: [Testing](README.md#testing)

### Para Desplegar a Producción
1. **Checklist pre-deploy**: [Preparación para Producción](README.md#checklist-previo-al-despliegue)
2. **Configuración BD**: [Base de Datos](README.md#base-de-datos)
3. **Seguridad**: [Checklist → Seguridad](#)

### Para Mantener el Sistema
1. **Gestión de personal**: [Gestión de Personal](README.md#gestión-de-personal)
2. **Kiosco**: [Kiosco de Acceso](README.md#kiosco-de-acceso-acceso)
3. **Bitácora**: [Mantenimiento](README.md#mantenimiento)

---

## Comandos Frecuentes

### Setup Desarrollo
```powershell
# Backend
py -m venv .venv
.\.venv\Scripts\pip install -r backend\requirements.txt
cd backend
..\.venv\Scripts\python manage.py migrate
..\.venv\Scripts\python manage.py createsuperuser
..\.venv\Scripts\python manage.py runserver

# Frontend (otra terminal)
cd frontend
npm install
npm run dev
```

### Testing
```powershell
# Backend
cd backend
..\.venv\Scripts\python manage.py test

# Frontend
cd frontend
npm run build
```

### Gestión de Personal
```powershell
cd backend

# Crear cuenta de puerta
..\.venv\Scripts\python manage.py crear_usuario_puerta

# Crear credenciales de miembros (V2)
..\.venv\Scripts\python manage.py crear_credenciales_miembros

# Purgar bitácora (cada 12 meses)
..\.venv\Scripts\python manage.py purgar_bitacora_acceso
```

---

## Estructura de Base de Datos

```
Miembros ──┐
           ├─→ Membresías ──┐
Planes ────┤               ├─→ Pagos ──→ Auditoría
           └────────────────┘
Usuarios (Staff, Admin, Puerta) ──→ Control de Acceso
```

---

## Rutas Principales

| URL | Rol | Uso |
|-----|-----|-----|
| `/` | Staff/Admin | Dashboard |
| `/acceso` | Puerta | Kiosco de acceso |
| `/admin/` | Admin | Administración Django |
| `/api/` | Staff/Admin | API REST |

---

## Tabla de Roles

| Rol | Crear | Registrar | Anular | Congelar | Admin |
|-----|-------|-----------|--------|----------|-------|
| **Recepción** | Miembros | Pagos | ❌ | ❌ | ❌ |
| **Administrador** | Todo | Todo | ✅ | ✅ | ✅ |
| **Puerta** | ❌ | ❌ | ❌ | ❌ | ❌ |
| **Miembro** | ❌ | ❌ | ❌ | ❌ | ❌ |

---

## Validaciones Críticas

```
Documento:    1-10 dígitos (único)
Teléfono:     Exactamente 10 dígitos
Email:        Formato válido
Fecha Nac:    ≤ hoy (Colombia)
Membresía:    Sin solapamientos
Pago:         Atómico con membresía
Anulación:    Irreversible
```

---

## ADR (Decisiones de Arquitectura)

| ADR | Decisión |
|-----|----------|
| **0001** | Monolito Django |
| **0002** | Apps por dominio |
| **0003** | Templates Django (reemplazada) |
| **0004** | SQLite (dev) |
| **0005** | Autenticación Django |
| **0006** | Integridad de pagos |
| **0007** | Dominio Colombia |
| **0008** | React/Vite (frontend) |
| **0009** | API REST sesión |
| **0010** | PostgreSQL (producción) |

👉 [Ver todas](docs/adr/README.md)

---

## Estados de Membresía

```
Archivado (no operativo)
Sin membresía
Próxima (inicio futuro)
Activo (>3 días)
Vence en 3 días
Vence en 2 días
Vence mañana
Vence hoy
Vencido
```

---

## Checklist Mínimo Pre-Producción

- [ ] PostgreSQL privado con TLS
- [ ] Redis privado (opcional)
- [ ] HTTPS válido
- [ ] `DJANGO_DEBUG=False`
- [ ] `DJANGO_SECRET_KEY` generada
- [ ] Backups programados
- [ ] `manage.py check --deploy` sin errores
- [ ] Testing en prod: miembro, pago, kiosco, roles
- [ ] Bitácora purga programada

---

## Contactos y Recursos

| Recurso | Ubicación |
|---------|-----------|
| **Documentación** | [docs/adr/](docs/adr/README.md) |
| **Reglas de negocio** | [AGENTS.md](AGENTS.md) |
| **Decisiones** | [ASUNCIONES.md](ASUNCIONES.md) |
| **Changelog** | [CHANGELOG_README.md](CHANGELOG_README.md) |
| **README completo** | [README.md](README.md) |

---

## Desarrollo Futuro (V2+)

- 📱 Portal de Miembros
- 💳 Pago online
- 🚪 Integración física de puertas
- 📊 Reportes avanzados
- 🔔 Notificaciones (WhatsApp, email)
- 📲 Apps móviles (staff, miembro)

---

**Versión**: 1.0.0 (V1)  
**Última actualización**: 2026-12-07  
**Estado**: ✅ Producción lista (con checklist)
