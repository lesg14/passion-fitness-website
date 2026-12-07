# Passion Fitness

Sistema integral de control de membresías, pagos y acceso para gimnasios. Combina un **backend Django** robusto con una **API REST** y un **frontend React/Vite** moderno.

## 📑 Tabla de Contenidos

1. [Visión General](#visión-general)
2. [Stack Tecnológico](#stack-tecnológico)
3. [Estructura del Proyecto](#estructura-del-proyecto)
4. [Decisiones de Arquitectura](#decisiones-de-arquitectura)
5. [Capacidades del Sistema](#capacidades-del-sistema)
6. [Restricciones y Limitaciones](#restricciones-y-limitaciones)
7. [Flujo Arquitectónico](#flujo-arquitectónico)
8. [Puesta en Marcha](#puesta-en-marcha-windows)
9. [Gestión de Personal](#gestión-de-personal)
10. [Kiosco de Acceso](#kiosco-de-acceso-acceso)
11. [Portal de Miembros](#portal-de-miembros-futuro---v2)
12. [Base de Datos](#base-de-datos)
13. [Preparación para Producción](#preparación-para-producción-v1)
14. [API REST](#api)
15. [Testing](#testing)

---

## Visión General

Passion Fitness es una solución empresarial para gestionar:
- 👥 **Miembros**: Registro, perfiles, documentación (Habeas Data)
- 💳 **Membresías y Pagos**: Seguimiento completo con auditoría e integridad
- 📊 **Dashboard**: Métricas de ingresos, planes y estado de miembros
- 🚪 **Control de Acceso**: Kiosco con verificación de vigencia en tiempo real
- 📱 **Portal de Miembros** (futuro): Consulta de estado, racha y asistencia

---

## Stack Tecnológico

### Backend
| Tecnología | Versión | Uso |
|------------|---------|-----|
| **Python** | 3.x | Lenguaje base |
| **Django** | 5.1.x | Framework web y ORM |
| **Django REST Framework** | 3.16.x | API REST autenticada |
| **PostgreSQL** | 18+ | Base de datos en producción |
| **Redis** | 5–8 | Caché y límites de tasa distribuidos |
| **SQLite** | Built-in | Desarrollo local |
| **psycopg** | 3.2.x | Driver PostgreSQL para Python |
| **python-dotenv** | 1.0.x | Gestión de variables de entorno |

### Frontend
| Tecnología | Versión | Uso |
|------------|---------|-----|
| **React** | 18.3.1 | Framework UI |
| **Vite** | 8.3.4 | Build tool y dev server |
| **Recharts** | 3.10.1 | Gráficos interactivos |
| **Lucide React** | 0.468.0 | Iconografía |
| **JavaScript (ES Modules)** | — | Lenguaje frontend |

### DevOps & Infraestructura
| Componente | Versión | Uso |
|-----------|---------|-----|
| **Git** | — | Control de versiones |
| **Python venv** | Built-in | Entorno virtual aislado |
| **npm** | Latest | Gestor de dependencias frontend |

---

## Estructura del Proyecto

```
passion-fitness-website/
├── backend/                       # Backend Django
│   ├── manage.py                  # CLI de Django
│   ├── requirements.txt           # Dependencias Python
│   ├── db.sqlite3                 # BD local (desarrollo)
│   ├── config/                    # Configuración Django
│   │   ├── settings.py            # Configuración general, BD, auth, cache
│   │   ├── urls.py                # Enrutamiento principal
│   │   ├── wsgi.py                # WSGI para producción
│   │   └── asgi.py                # ASGI (futuro)
│   └── apps/                      # Aplicaciones por dominio
│       ├── members/               # Miembros, documentación, Habeas Data
│       ├── plans/                 # Planes de membresía
│       ├── billing/               # Membresías, pagos, transacciones atómicas
│       ├── access/                # Kiosco, asistencia, bitácora de acceso
│       ├── dashboard/             # API REST, estadísticas, panel
│       └── admin/                 # Administración Django (built-in)
├── frontend/                      # Frontend React/Vite
│   ├── package.json               # Scripts y dependencias npm
│   ├── vite.config.js             # Configuración Vite y proxy a Django
│   ├── index.html                 # Punto de entrada HTML
│   └── src/
│       ├── main.jsx               # Bootstrap React
│       ├── App.jsx                # Enrutamiento principal
│       ├── api.js                 # Cliente HTTP (sesiones, CSRF)
│       ├── memberSearch.js        # Búsqueda y filtrado de miembros
│       ├── AccessKiosk.jsx        # Pantalla del kiosco de entrada
│       ├── Dashboard.jsx          # Panel de staff/admin
│       ├── MemberPortal.jsx       # Portal de miembros (futuro)
│       ├── DoorAccountManagement.jsx # Gestión de cuentas de puerta
│       ├── StaffManagement.jsx    # Gestión de personal (recepción)
│       ├── RevenueChart.jsx       # Gráfico de ingresos
│       ├── MemberStatusChart.jsx  # Gráfico de estados de miembros
│       ├── PlansChart.jsx         # Distribución de planes
│       ├── styles.css             # Estilos globales
│       └── passion-fitness-logo.png
│
├── docs/
│   └── adr/                       # Architecture Decision Records
│       ├── 0001-monolito-django.md
│       ├── 0002-apps-por-dominio.md
│       ├── 0003-renderizado-con-plantillas-django.md
│       ├── 0004-sqlite.md
│       ├── 0005-autenticacion-y-administracion.md
│       ├── 0006-integridad-y-trazabilidad-de-pagos.md
│       ├── 0007-dominio-colombia.md
│       ├── 0008-papel-de-react-vite.md
│       ├── 0009-api-rest-sesion.md
│       ├── 0010-postgresql-operacion.md
│       └── README.md
│
├── .env.example                   # Template de variables de entorno
├── .gitignore
├── AGENTS.md                      # Reglas de negocio para agentes IA
├── ASUNCIONES.md                  # Supuestos y decisiones pendientes
└── README.md
```

---

## Decisiones de Arquitectura

El proyecto está guiado por decisiones arquitectónicas documentadas en [`docs/adr/`](docs/adr/README.md):

### Core Architecture
- **[ADR-0001](docs/adr/0001-monolito-django.md)**: Monolito Django con ORM integrado, sin microservicios
- **[ADR-0002](docs/adr/0002-apps-por-dominio.md)**: Aplicaciones organizadas por dominio de negocio (`members`, `billing`, `access`, etc.)
- **[ADR-0005](docs/adr/0005-autenticacion-y-administracion.md)**: Autenticación Django nativa con roles (`is_staff`, `is_superuser`)

### Datos y Persistencia
- **[ADR-0004](docs/adr/0004-sqlite.md)**: SQLite para desarrollo; PostgreSQL en producción
- **[ADR-0006](docs/adr/0006-integridad-y-trazabilidad-de-pagos.md)**: Transacciones atómicas, auditoría e integridad en pagos
- **[ADR-0010](docs/adr/0010-postgresql-operacion.md)**: PostgreSQL 18+ para operación, con soporte para caché Redis

### Localización
- **[ADR-0007](docs/adr/0007-dominio-colombia.md)**: Zona horaria Colombia (`America/Bogota`), documentación local, cumplimiento legal

### Frontend
- **[ADR-0008](docs/adr/0008-papel-de-react-vite.md)**: React/Vite como dashboard interactivo (reemplaza templates Django en ADR-0003)
- **[ADR-0009](docs/adr/0009-api-rest-sesion.md)**: API REST con autenticación por sesión y protección CSRF

---

## Capacidades del Sistema

### Gestión de Miembros
✅ Registro de miembros con validación de documento (CC, CE, TI, PAS)  
✅ Consentimiento Habeas Data (Ley 1581 de 2012, obligatorio)  
✅ Búsqueda avanzada por nombre, documento, email  
✅ Archivo lógico de miembros (conserva historial)  
✅ Seguimiento de cambios de documento con auditoría  
✅ Datos de contacto editables (teléfono, email, fecha de nacimiento)  

### Planes y Membresías
✅ Crear y editar planes con precio y duración configurable  
✅ Planes de pareja (dos personas, precio por persona)  
✅ Planes gratuitos (duración cero, cortesías)  
✅ Desactivación lógica de planes (preserva membresías existentes)  
✅ Encadenamiento automático de membresías (inician después del vencimiento)  
✅ Congelación de membresías (5 días adicionales, una sola vez)  
✅ Corrección de fecha de inicio (desplaza fin, conserva duración)  
✅ Cálculo dinámico de estado (vence hoy, mañana, 2 días, 3 días, activo, próximo, vencido)  

### Pagos y Renovaciones
✅ Registro de pagos con 5 métodos (efectivo, Nequi, Daviplata, transferencia, tarjeta)  
✅ Renovación de membresías con encadenamiento automático  
✅ Inscripción de parejas (dos pagos, dos membresías, transacción atómica)  
✅ Anulación de pagos con auditoría completa (motivo, usuario, fecha/hora)  
✅ Exclusión de pagos anulados de ingresos y métricas  
✅ Historial inmutable de pagos (no se eliminan, solo se anulan)  

### Dashboard y Reportes
✅ Métricas en tiempo real: miembros activos, próximos, vencidos, por vencer  
✅ Gráfico de ingresos históricos (últimos 1–12 meses)  
✅ Distribución de planes activos  
✅ Alertas de renovación (3, 7 días, hoy, mañana)  
✅ Búsqueda en historial de pagos por nombre, documento, plan, referencia  

### Kiosco de Acceso
✅ Check-in por documento (1–10 dígitos)  
✅ Verificación de vigencia en tiempo real  
✅ Respuestas codificadas por color (verde, naranja, rojo)  
✅ Bitácora de acceso (12 meses)  
✅ Límites de tasa (10 intentos/min, bloqueo por 5 inválidos)  
✅ Ingreso manual desde recepción (sin crear pagos)  
✅ Asistencia diaria automática (un registro por miembro/día)  

### Portal de Miembros (Futuro, V2)
⏳ Inicio de sesión por miembro no archivado  
⏳ Consulta de plan vigente y días restantes  
⏳ Calendario de asistencia mensual  
⏳ Racha de asistencia (días consecutivos operativos)  
⏳ Historial de pagos (solo lectura)  
⏳ Alertas de renovación si está próximo a vencer  

### Gestión de Personal
✅ Crear cuentas de recepción con permisos limitados  
✅ Crear cuentas de puerta (kiosco, sin staff)  
✅ Cambio de contraseña con invalidación de sesiones  
✅ Desactivación de cuentas (conserva historial)  
✅ Restablecimiento de contraseña por administrador  

---

## Restricciones y Limitaciones

### Restricciones de Negocio
❌ **Documento único**: No se puede registrar dos miembros con el mismo número de documento  
❌ **Membresías sin solapamiento**: Un miembro no puede tener dos membresías operativas simultáneas  
❌ **Pago anulado → membresía inactiva**: La anulación no es reversible (requiere BD directa)  
❌ **Pago ↔ Membresía 1:1**: Cada pago crea exactamente una membresía; no hay pagos huérfanos  
❌ **Transacción atómica**: Si falla crear la membresía, el pago no se registra  
❌ **Miembro no archivado**: No se pueden crear pagos ni renovaciones si está archivado  
❌ **Plan activo**: Solo se pueden crear membresías con planes activos (recepción no ve inactivos)  
❌ **Congelación una sola vez**: Una membresía solo se puede congelar si no fue congelada antes  
❌ **Corrección solo hoy**: Solo se puede corregir la fecha de inicio si es el día actual en Colombia  
❌ **Pareja sin corrección**: Las membresías de pareja no permiten corrección de fecha de inicio  
❌ **Pareja sin anulación**: Los pagos de pareja no se pueden anular  
❌ **Planes de pareja inmutables**: No se puede cambiar el tipo de un plan una vez que tiene membresías  
❌ **Gratuitas sin congelación**: Las membresías de planes gratuitos no se pueden congelar ni corregir  
❌ **Nueva anulación no sobrescribe**: Si un pago ya fue anulado, no se pueden cambiar el motivo, usuario o fecha  

### Restricciones Técnicas
❌ **Zona horaria fija**: Todas las fechas se calculan en `America/Bogota`; no se puede cambiar por usuario  
❌ **Sin backup automático**: Las copias se programan externamente (proveedor)  
❌ **Sin funcionamiento sin conexión**: El kiosco y el acceso manual requieren conexión al servidor  
❌ **Apertura física simulada**: El kiosco no abre una puerta real; es un placeholder para integración futura  
❌ **Redis no obligatorio**: Sin Redis, el caché es local (LocMemCache); múltiples workers no comparten límites  
❌ **Admin sin restricciones**: Django Admin permite editar pagos y fechas fuera del flujo de API  
❌ **Sin recuperación de contraseña**: No hay envío de email; solo administrador puede restablecer  
❌ **Portal deshabilitado en V1**: `DJANGO_MEMBER_PORTAL_ENABLED=False` por defecto  
❌ **No hay importación de Excel**: El histórico de bases debe importarse manualmente  

### Restricciones de Acceso
❌ **Staff no ve archivados**: Recepción solo ve miembros activos (excepto búsqueda explícita)  
❌ **Staff no crea planes**: Solo administrador puede crear, editar o pausar planes  
❌ **Staff no anula**: Solo administrador puede anular pagos  
❌ **Staff no congela**: Solo administrador puede congelar membresías  
❌ **Staff no ve admin panel**: Recepción no accede a Django Admin  
❌ **Puerta sin staff**: Cuentas de kiosco no tienen `is_staff` ni permisos de recepción  
❌ **Miembro no es staff**: Portal de miembros usa cuentas separadas sin `is_staff`  

### Restricciones de Datos
❌ **Documento 1–10 dígitos**: Sin letras ni caracteres especiales  
❌ **Teléfono exactamente 10 dígitos**: Si se proporciona  
❌ **Email formato válido**: Si se proporciona  
❌ **Fecha nacimiento ≤ hoy**: No se acepta futuro  
❌ **Plan duración ≥ 0**: Cero es válido (cortesía)  
❌ **Plan precio ≥ 0**: Cero es válido (plan gratuito)  
❌ **Sin historial de miembros eliminados**: Los archivos lógicos se conservan permanentemente  
❌ **Sin edición de fecha de pago**: La fecha es histórica; no se puede cambiar tras registrar  

### Restricciones de Producción
❌ **Vite solo desarrollo**: Build estático (`npm run build`) en frontend; no es proxy en prod  
❌ **Sin runserver en prod**: Requiere servidor WSGI (Gunicorn, uWSGI, etc.)  
❌ **HTTPS obligatorio**: Las cookies de sesión requieren `Secure` en producción  
❌ **Proxy inverso necesario**: Para exponer `/`, `/api/`, `/admin/` bajo mismo origen  
❌ **Secretos en entorno**: `DJANGO_SECRET_KEY`, `DB_PASSWORD` fuera de código  
❌ **Base separada en prod**: PostgreSQL privada, no SQLite  
❌ **Migraciones sincronizadas**: No ejecutar varias instancias simultáneamente  
❌ **Límites de tasa aproximados**: `LocMemCache` no garantiza exactitud; usar proxy para producción  

---

## Flujo Arquitectónico

```
┌─────────────────────────────────────────────────────────────────────┐
│                        React/Vite Frontend                          │
│                  (Vite 8.3.4 + React 18.3.1)                        │
│    Dashboard | Kiosco | Portal | Staff | Admin | Door Account      │
└──────────────────────┬──────────────────────────────────────────────┘
                       │
       ┌───────────────┴───────────────┐
       │  HTTPS / Same Origin          │
       │  Session + CSRF Protected     │
       │                               │
       ▼                               ▼
┌─────────────────────────┐  ┌──────────────────────────┐
│   Django REST API       │  │   Django Admin           │
│   (DRF 3.16.x)          │  │   (Auth, Moderation)     │
│                         │  │                          │
│ • /api/members/         │  │ • Users (staff, admin)   │
│ • /api/payments/        │  │ • Plans                  │
│ • /api/plans/           │  │ • Members                │
│ • /api/memberships/     │  │ • Payments               │
│ • /api/access/          │  │ • Memberships            │
│ • /api/dashboard/       │  │ • Access Logs            │
│ • /api/auth/            │  │ • Audit Trail            │
└──────────┬──────────────┘  └────────────┬─────────────┘
           │                              │
           └──────────────┬───────────────┘
                          │
         ┌────────────────┴─────────────────┐
         │   Django ORM + Models            │
         │   (Monolith Architecture)        │
         │                                  │
         │ • members (CC, CE, TI, PAS)      │
         │ • plans (pareja, gratuitos)      │
         │ • memberships (congeladas)       │
         │ • payments (anulables)           │
         │ • attendance (asistencia)        │
         │ • access_logs (bitácora)         │
         └────────────────┬─────────────────┘
                          │
         ┌────────────────┴──────────────────┐
         │                                   │
         ▼                                   ▼
    PostgreSQL 18+              Redis 5–8 (Caché + Límites)
    (Producción)                 (Sesiones, Rate Limiting)
                                 
         SQLite (Desarrollo)      LocMemCache (Dev, proceso único)
```

---

## Capacidades vs. Restricciones: Matriz Rápida

| Capacidad | Recepción | Administrador | Puerta | Miembro |
|-----------|-----------|---------------|--------|---------|
| Registrar miembro | ✅ | ✅ | ❌ | ❌ |
| Registrar pago | ✅ | ✅ | ❌ | ❌ |
| Crear plan | ❌ | ✅ | ❌ | ❌ |
| Anular pago | ❌ | ✅ | ❌ | ❌ |
| Congelar membresía | ❌ | ✅ | ❌ | ❌ |
| Ver miembros archivados | ❌ | ✅* | ❌ | ❌ |
| Check-in kiosco | ❌ | ❌ | ✅ | ❌ |
| Ver portal | ❌ | ❌ | ❌ | ✅ |
| Cambiar propia contraseña | ✅ | ✅ | ✅ | ✅ |
| Acceder a Django Admin | ❌ | ✅ | ❌ | ❌ |

**\* Requiere `include_archived=true` en API*

---

## Puesta en Marcha (Windows)

Instala las dependencias y prepara Django desde la raíz:

```powershell
py -m venv .venv
.\.venv\Scripts\pip install -r backend\requirements.txt
Push-Location backend
..\.venv\Scripts\python manage.py migrate
..\.venv\Scripts\python manage.py createsuperuser  # Crear cuenta de Administrador
..\.venv\Scripts\python manage.py runserver
```

En otra terminal, inicia el frontend:

```powershell
Push-Location frontend
npm install
npm run dev
```

- **Dashboard React**: http://localhost:5173/
- **Administración Django**: http://127.0.0.1:8000/admin/

Mantén ambas terminales abiertas. En la pantalla de login de React puedes elegir la pestaña **Staff / Recepción** o **Administrador** según el perfil del usuario.

---

## Gestión de Personal

### Recepción (Staff)
1. Entra como **Administrador**
2. Ve a **Personal** → **Crear Recepcionista**
3. Asigna usuario único y contraseña única
4. La cuenta accede desde la pestaña **Staff / Recepción**

Si olvida su contraseña:
- Administrador va a **Personal** → **Recepcionistas** → selecciona → **Restablecer Contraseña**

### Administrador
En **Personal → Mi cuenta de administrador**, cada admin:
- ✏️ Edita nombres, apellidos, correo (solo los propios datos)
- 🔑 Cambia contraseña (requiere la actual)
- 🔒 El cambio mantiene la sesión actual e invalida las otras

No hay recuperación automática; contacta al equipo de soporte si está bloqueado.

### Cuentas de Puerta (Kiosco)
En **Personal → Cuentas de Puerta**:
- ✏️ Crear cuenta para el dispositivo
- 🔑 Consultar o restablecer contraseña
- 🔒 Activar/desactivar acceso
- ❌ No se eliminan; solo se desactivan

Crear cuenta de puerta también desde CLI:

```powershell
cd backend
..\.venv\Scripts\python manage.py crear_usuario_puerta
```

---

## Kiosco de Acceso (`/acceso`)

### Setup Inicial
```powershell
cd backend
..\.venv\Scripts\python manage.py crear_usuario_puerta
```

### Flujo de Uso
1. Abre http://[server]/acceso en el equipo de entrada
2. Inicia sesión con la cuenta de puerta
3. Miembro digita su cédula (1–10 dígitos)
4. Sistema verifica vigencia y muestra:
   - 🟢 **Verde**: Vigente, más de 3 días restantes → Permitido
   - 🟠 **Naranja**: Vigente, 1–3 días restantes → Permitido (alerta)
   - 🔴 **Rojo**: Vence hoy, vencido, archivado o documento inválido → Denegado

### Mantenimiento
Purgar bitácora cada 12 meses:
```powershell
cd backend
..\.venv\Scripts\python manage.py purgar_bitacora_acceso
```

### Ingreso Manual (Recepción/Admin)
En **Ingresos y Bitácora** (dentro del panel):
- Buscar miembro no archivado
- Registrar ingreso sin crear pago
- Auditoría automática: usuario, fecha, hora

---

## Portal de Miembros (Futuro - V2)

## Base de Datos

## Kiosco de acceso

La pantalla de entrada está en `/acceso`. Crea primero la cuenta del dispositivo (no es personal y solo puede registrar ingresos):

```powershell
cd backend
..\.venv\Scripts\python manage.py migrate
..\.venv\Scripts\python manage.py crear_usuario_puerta
```

Abre `/acceso` en el equipo de la entrada, activa el dispositivo con esa cuenta y el miembro digita su cédula (1 a 10 números). Verde: más de 3 días restantes; naranja: 1 a 3 días; rojo: vence hoy o acceso denegado con el motivo y la indicación de acercarse a recepción. La apertura de la puerta está simulada. La bitácora se conserva 12 meses; ejecuta periódicamente `..\.venv\Scripts\python manage.py purgar_bitacora_acceso`. `migrate` también cambia la unicidad del documento a solo el número y falla si existen números repetidos con distinto tipo.

En **Ingresos y bitácora**, recepción y administración pueden buscar un miembro y registrar su ingreso manual en línea. Se aplican las mismas reglas de vigencia que en el kiosco; no se abre la puerta, no se crean pagos ni se modifican membresías. Cada intento queda auditado con el usuario responsable, y los reingresos no duplican la asistencia diaria. La pantalla muestra el día actual y permite consultar otra fecha; recepción no ve registros asociados a miembros archivados. Ejecuta `migrate` al actualizar para incorporar los campos de auditoría. Si el servidor o la base de datos no están disponibles, esta función no opera fuera de línea.

El portal no forma parte de **V1**. Está deshabilitado por defecto (`DJANGO_MEMBER_PORTAL_ENABLED=False`).

**Para pruebas aisladas en un entorno de desarrollo**, puede habilitarse así:

```powershell
# En .env o en el servidor
DJANGO_MEMBER_PORTAL_ENABLED=True
```

Crear credenciales de miembros (usuario = documento, contraseña = documento):
```powershell
cd backend
..\.venv\Scripts\python manage.py crear_credenciales_miembros
```

Capacidades del portal:
- 👤 Iniciar sesión con documento + contraseña
- 📅 Calendario de asistencia mensual
- 📊 Porcentaje de asistencia (mes actual)
- 🔥 Racha de días consecutivos con asistencia (mín. 3 días)
- 💳 Historial de pagos (solo lectura)
- ⏰ Alertas: "vence hoy", "vence mañana", "vence en 2/3 días"

**⚠️ IMPORTANTE**: Las credenciales generadas solo son para pruebas. No usar en producción.

---

El desarrollo local usa SQLite por defecto. Para preparar PostgreSQL 18 local:

1. Crea una base y un rol desde `psql` o pgAdmin. En `psql`, conectado como administrador de PostgreSQL:

```sql
CREATE ROLE passion_fitness LOGIN;
\password passion_fitness
CREATE DATABASE passion_fitness OWNER passion_fitness ENCODING 'UTF8';
```

2. Desde la raíz del proyecto, copia `.env.example` a `.env` y configura `DB_ENGINE=postgresql`, `DB_NAME`, `DB_USER` y `DB_PASSWORD`. Mantén `.env` fuera de Git. Genera una clave con `py -c "import secrets; print(secrets.token_urlsafe(64))"`. Para producción, configura `DJANGO_SECRET_KEY`, `DJANGO_DEBUG=False`, los dominios reales en `DJANGO_ALLOWED_HOSTS` y orígenes HTTPS en `DJANGO_CSRF_TRUSTED_ORIGINS`.
3. Aplica el esquema y verifica la conexión:

```powershell
Push-Location backend
..\.venv\Scripts\python manage.py migrate
..\.venv\Scripts\python manage.py check --database default
```

`migrate` crea las tablas, pero no copia los datos de SQLite ni importa el Excel. La migración de pagos exige como máximo un pago por membresía y aborta con los identificadores afectados si encuentra pagos duplicados; corrige esos datos antes de reintentarla. No cambia ni fusiona registros automáticamente. No cambies la base de uso diario hasta tener respaldos y reconciliar los registros importados. En producción, configura HTTPS, cookies seguras, `DB_SSLMODE=verify-full` y `DB_SSLROOTCERT` con el certificado raíz de PostgreSQL.

La importación histórica desde Excel aún está pendiente. El archivo debe revisarse primero para definir la relación entre miembros, planes, pagos y periodos, resolver documentos duplicados y cuadrar los totales antes de cargar datos reales.

El código incluye controles de roles, auditoría de anulaciones y soporte para caché Redis, pero su presencia no acredita que estén configurados ni verificados en producción. El portal de miembros permanece fuera de V1.

Antes de habilitar el servicio:

- Elegir proveedor y configurar dominio, HTTPS, proxy, servidor WSGI, PostgreSQL, secretos y Redis compartido. Verificar la configuración real con `manage.py check --deploy`.
- Respaldar y probar la restauración de la base; comprobar duplicados, ejecutar las migraciones de forma controlada y conciliar miembros, membresías y pagos. Definir la importación si se requiere el histórico de Excel.
- Incorporar controles de tasa para el inicio de sesión y revisar los permisos de Django Admin antes de exponerlo. Aunque la anulación y su auditoría son de solo lectura allí, el admin permite editar otros datos de pagos y fechas de membresías individuales fuera del flujo de la API; restringe su acceso y define cómo preservar la integridad financiera.
- Programar monitoreo, copias, pruebas de restauración y purga de bitácora; revisar con asesoría legal el consentimiento, la asistencia y la retención de datos.
- Probar en el entorno de destino los permisos, registro, renovaciones, cortesías, anulaciones, ingresos y el kiosco. La apertura física sigue simulada y no hay operación sin conexión; confirmar si son necesarias para el lanzamiento.

Una opción es un servidor Linux administrado con proxy inverso, Django detrás de un servidor WSGI, PostgreSQL y Redis en red privada. Otra es una plataforma administrada como [Render](https://render.com/docs/deploy-django), con PostgreSQL y [Key Value compatible con Redis](https://render.com/docs/key-value). Elige por costo total, soporte, ubicación, copias de seguridad y conectividad. Este repositorio aún no incluye manifiesto de despliegue ni servidor WSGI de producción configurado: la guía del proveedor requiere adaptación, no basta con copiar sus comandos.

1. Construye el frontend con `npm ci` y `npm run build` en `frontend`. Instala las dependencias de `backend/requirements.txt` y agrega un servidor WSGI apropiado para el entorno, por ejemplo Gunicorn en Linux. No uses `runserver` en producción.
2. Expón todo bajo un mismo origen HTTPS: el proxy sirve `frontend/dist`, enruta `/api/` y `/admin/` a Django y sirve los estáticos de Django generados por `manage.py collectstatic`. Las rutas de React, incluida `/acceso`, deben devolver `index.html` si no corresponden a un archivo. El proxy debe limpiar las cabeceras reenviadas del cliente y establecer correctamente `X-Forwarded-Proto`; activa `DJANGO_BEHIND_HTTPS_PROXY` solo si confías en ese proxy.
3. Configura secretos en el gestor del proveedor, no en Git: `DJANGO_DEBUG=False`, una `DJANGO_SECRET_KEY` aleatoria, `DJANGO_ALLOWED_HOSTS`, `DJANGO_CSRF_TRUSTED_ORIGINS` con el origen HTTPS, `DJANGO_MEMBER_PORTAL_ENABLED=False` y las variables `DB_*` que consume este proyecto. Una URL `DATABASE_URL` por sí sola no configura esta aplicación. Utiliza PostgreSQL privado con TLS verificado (`DB_SSLMODE=verify-full` y `DB_SSLROOTCERT` según proveedor), Redis privado compartido y HTTPS válido. Revisa HSTS y el proxy antes de activarlos permanentemente.
4. Antes del primer despliegue, respalda la base existente y prueba la restauración. En una copia, revisa duplicados de pagos por membresía y ejecuta `manage.py migrate`; la migración falla si existen duplicados y no los corrige. A continuación ejecuta `manage.py check --deploy` con **las variables reales de producción** y resuelve sus advertencias. Ejecuta las migraciones de forma controlada, no simultáneamente desde varios workers.
5. Crea cuentas administrativas y de puerta con contraseñas únicas, comprueba los permisos, programa respaldos y restauraciones de prueba, monitoreo y `purgar_bitacora_acceso`. Prueba desde recepción y el dispositivo de entrada con datos de prueba antes de abrir el servicio. Define la importación, conciliación y política de tratamiento/retención de datos antes de cargar datos reales.

### Caché de acceso: local y compartida

Sin `DJANGO_CACHE_URL`, Django usa `LocMemCache`: está en la memoria del **proceso del servidor**, no del navegador ni del kiosco. Es útil para desarrollo con un único proceso, pero reiniciar borra los contadores y varios workers o servidores no comparten límites. No permite funcionamiento sin conexión.

Para compartirlos, instala las dependencias actualizadas y configura `DJANGO_CACHE_URL` con la URL privada `redis://` o `rediss://` del mismo Redis para todos los procesos Django. Configura el mismo `DJANGO_CACHE_KEY_PREFIX` para instancias de esta aplicación y uno distinto para otros entornos. Mantén Redis fuera de Internet, restringe su red y credenciales, usa TLS cuando corresponda y no publiques la URL. El kiosco se conecta solo a la aplicación HTTPS. Un Redis inaccesible produce errores: no hay conmutación silenciosa a memoria local.

Para comprobar que se comparte, desde dos procesos o instancias Django distintos con la misma configuración ejecuta primero `python manage.py shell -c "from django.core.cache import cache; cache.set('prueba-compartida', 'ok', 90)"` y luego `python manage.py shell -c "from django.core.cache import cache; print(cache.get('prueba-compartida'))"`: el segundo debe mostrar `ok`. No uses datos personales en la clave ni el valor.

En un entorno de prueba, inicia sesión en `/acceso` desde el dispositivo final; consulta un documento de prueba válido y uno inexistente, y comprueba la bitácora. Para probar el bloqueo, envía cinco documentos inexistentes consecutivos y comprueba que el siguiente intento recibe 429; espera 60 segundos desde el primer fallo y vuelve a probar. El límite adicional es 10 solicitudes por minuto por cuenta y puede afectar esta prueba: realiza las pruebas espaciadas y espera a que pase la ventana antes de repetirlas. Prueba también atravesando distintos workers/instancias y tras un reinicio. Estos límites de Django REST Framework usan operaciones de caché no atómicas y son aproximados bajo solicitudes concurrentes; Redis compartido no garantiza un límite estricto contra ataques. Para producción agrega controles de tasa robustos en el proxy y monitoreo.

## API

Los endpoints operativos de la tabla requieren sesión de recepción o administración, salvo los marcados como públicos. Las operaciones marcadas con `(Admin)` requieren permisos de superusuario (`is_superuser`). La cuenta de puerta usa los endpoints de acceso y no es `is_staff`. React gestiona automáticamente el token CSRF.

| Método | Ruta | Permiso | Uso |
| --- | --- | --- | --- |
| `GET` | `/api/auth/csrf/` | Público | Obtener token CSRF |
| `POST` | `/api/auth/login/` | Público | Iniciar sesión (`username`, `password`, `role`); devuelve el nombre registrado (`first_name`) |
| `GET` | `/api/auth/session/` | Staff/Admin | Consultar sesión, nombre registrado (`first_name`) y rol actual |
| `POST` | `/api/auth/logout/` | Staff/Admin | Cerrar sesión |
| `GET`, `PATCH` | `/api/auth/admin-profile/` | Admin | Consultar o editar la cuenta propia; el cambio de contraseña requiere `current_password` y `password` |
| `GET`, `POST` | `/api/staff/` | Admin | Listar y crear cuentas de recepción |
| `GET`, `PATCH` | `/api/staff/<id>/` | Admin | Consultar o actualizar datos, contraseña y acceso de una cuenta de recepción |
| `GET`, `POST` | `/api/door-accounts/` | Admin | Listar y crear cuentas de puerta |
| `GET`, `PATCH` | `/api/door-accounts/<id>/` | Admin | Consultar o actualizar usuario, contraseña y acceso de una cuenta de puerta |
| `GET` | `/api/dashboard/?months=6` | Staff/Admin | Métricas clave, ingresos mensuales y distribución de planes |
| `GET` | `/api/plans/` | Staff/Admin | Listar planes activos; el administrador puede pedir también los inactivos con `?all=true` |
| `POST` | `/api/plans/` | Admin | Crear un nuevo plan de membresía |
| `PATCH` | `/api/plans/<id>/` | Admin | Editar nombre, precio o pausar/activar un plan |
| `DELETE` | `/api/plans/<id>/` | Admin | Eliminar o desactivar lógicamente un plan |
| `GET` | `/api/members/?search=ana` | Staff/Admin | Buscar y listar miembros activos con estado calculado |
| `GET` | `/api/members/?include_archived=true` | Admin | Incluir miembros archivados en el directorio |
| `POST` | `/api/members/` | Staff/Admin | Registrar miembro, consentimiento, pago y primera membresía |
| `PATCH` | `/api/members/<id>/` | Staff/Admin | Actualizar datos del miembro (contacto, nombres, documento y fecha de nacimiento) |
| `DELETE` | `/api/members/<id>/` | Admin | Archivar miembro, conservando pagos y membresías |
| `PATCH` | `/api/members/<id>/` | Admin | Archivar (`archivado: true`) o restaurar (`archivado: false`) un miembro |
| `GET` | `/api/payments/?member_id=<id>` | Staff/Admin | Consultar historial de pagos; `search` acepta nombre, documento, plan o referencia |
| `POST` | `/api/payments/` | Staff/Admin | Registrar pago y renovar membresía a un miembro existente no archivado |
| `POST` | `/api/pair-registrations/` | Staff/Admin | Registrar dos personas, pagos y membresías de un plan de pareja |
| `POST` | `/api/payments/<id>/void/` | Admin | Anular con `{"motivo":"..."}` obligatorio (máximo 500 caracteres); excluir de ingresos e inactivar la membresía conservando sus fechas |
| `POST` | `/api/memberships/<id>/freeze/` | Admin | Añadir 5 días a una membresía vigente, una sola vez |
| `PATCH` | `/api/memberships/<id>/start-date/` | Staff/Admin | Corregir `fecha_inicio` solo si el inicio actual es hoy en Colombia, desplazando `fecha_fin` para conservar la duración |

La fecha de nacimiento es opcional y no puede ser posterior a hoy en Colombia; si no se conoce, se conserva como `NULL`. El número de documento debe tener de 1 a 10 dígitos; el teléfono es opcional y, si se proporciona, debe tener exactamente 10 dígitos. Estas validaciones se aplican al registrar o modificar los campos, para todos los tipos de documento. Recepción y administración pueden modificar el tipo y número de documento; cada cambio queda en el historial de la ficha del miembro en Django Admin, con valor anterior, valor nuevo, fecha/hora y usuario responsable.

El correo electrónico es opcional y, si se proporciona, debe tener un formato válido (por ejemplo, `nombre@ejemplo.com`). El formulario realiza una comprobación inicial y el servidor valida el formato al registrar o editar; estas comprobaciones no verifican que la dirección exista.

El campo `user_id` vincula opcionalmente al miembro con una cuenta de Django para un posible portal de clientes; el registro actual no crea ni vincula esa cuenta.

En **Historial de Pagos**, se puede corregir el inicio de una membresía individual solo si su fecha de inicio actual es hoy en Colombia. Si se cambia a otro día, no podrá corregirse de nuevo salvo cuando esa fecha coincida con el día actual. El administrador también puede congelar una membresía si está vigente, no se ha congelado antes, no tiene pagos anulados y su plan no es gratuito. La corrección tampoco está disponible para pagos anulados o planes gratuitos, y conserva los cinco días adicionales si ya se aplicaron. Ninguna de estas operaciones crea pagos ni modifica los ingresos u otras membresías; revisa posibles solapamientos con renovaciones existentes.

Los planes admiten precio y duración de cero para días de cortesía. Una membresía de duración cero termina el mismo día en que inicia. Las membresías asociadas a planes gratuitos no se pueden congelar ni corregir, independientemente de su duración.

Los planes marcados como **pareja** requieren dos personas distintas, existentes o nuevas, con una fecha de inicio común. El precio del plan se cobra a cada persona por separado, con un pago y una membresía independiente. Si alguna tiene una membresía vigente o programada, la fecha común debe ser posterior al vencimiento más lejano de ambas. Cada una puede congelarse por separado. Sus pagos no pueden anularse ni corregirse sus fechas de inicio; esta restricción también aplica a las membresías históricas del plan existente llamado «Pareja». Los pagos ya anulados conservan su estado. Cada inscripción vincula a los dos participantes solo para ese período; en renovaciones pueden escoger otro compañero.

Al actualizar una base existente ejecuta `migrate`: la migración marca el plan llamado exactamente «Pareja» y sus membresías históricas. No identifica ni vincula parejas de inscripciones anteriores. Otros planes de pareja deben configurarse como tales antes de registrar membresías; una vez tengan membresías, no puede cambiarse su tipo.

Anular un pago impide que su membresía se considere activa, incluso si el pago se anuló anteriormente. Se registra el motivo, usuario y fecha/hora; estos datos y el estado son de solo lectura en Django Admin. El historial muestra los detalles, o indica que no están disponibles en anulaciones antiguas. No se puede repetir una anulación para reemplazarlos. Se conservan el pago, la membresía y sus fechas; las renovaciones posteriores existentes no se desplazan. Las nuevas renovaciones automáticas ignoran las membresías con pagos anulados. Registrar una anulación no realiza ni demuestra una devolución de dinero.

La relación entre pago y membresía es uno a uno: cada membresía admite como máximo un pago. Cada renovación crea una membresía nueva, así que los pagos de meses distintos siguen siendo registros separados.

Para activar la nueva funcionalidad en una base existente, aplica las migraciones:

```powershell
Push-Location backend
..\.venv\Scripts\python manage.py migrate
```

### Estados calculados de membresía

El sistema evalúa dinámicamente la vigencia en la zona horaria colombiana (`America/Bogota`):
- **Vence hoy**: La membresía finaliza en la fecha actual.
- **Vence mañana**: Queda 1 día de vigencia.
- **Vence en 2 días**: Quedan 2 días de vigencia.
- **Vence en 3 días**: Quedan 3 días de vigencia.
- **Activo**: Membresía vigente con más de 3 días restantes.
- **Próxima**: Membresía con fecha de inicio en el futuro.
- **Vencido**: La fecha de fin es anterior a hoy.
- **Sin membresía**: Miembro sin historial de membresías activas.
- **Archivado**: Miembro retirado del directorio operativo; el historial financiero permanece disponible.

Los miembros archivados no aparecen en los flujos operativos ni en las métricas. El administrador puede incluirlos en el directorio con `include_archived=true` y restaurarlos.

---

## Testing

### Backend (Python/Django)

Ejecutar todas las pruebas:
```powershell
cd backend
..\.venv\Scripts\python manage.py test
```

Pruebas específicas de una app:
```powershell
..\.venv\Scripts\python manage.py test apps.members
..\.venv\Scripts\python manage.py test apps.billing
..\.venv\Scripts\python manage.py test apps.access
..\.venv\Scripts\python manage.py test apps.dashboard
```

Cobertura de código:
```powershell
..\.venv\Scripts\pip install coverage
..\.venv\Scripts\coverage run --source='apps' manage.py test
..\.venv\Scripts\coverage report
```

### Frontend (React/Vite)

Validar build:
```powershell
cd frontend
npm ci
npm run build
```

Verificar que el bundle es óptimo:
```powershell
npm run preview
```

### Integración Manual

1. **Registrar miembro y pago**
   - Dashboard → Registrar Pago
   - Buscar/crear miembro
   - Seleccionar plan y método de pago
   - Verificar creación de membresía

2. **Verificar kiosco**
   - Acceder a `/acceso` con cuenta de puerta
   - Ingresar documento del miembro
   - Verificar respuesta de color (verde, naranja, rojo)
   - Revisar bitácora

3. **Prueba de roles**
   - Recepción: registrar miembro, renovar, ver dashboard limitado
   - Admin: crear planes, anular pago, congelar membresía, acceder a admin
   - Puerta: solo check-in, sin acceso a otras funciones

4. **Validaciones de datos**
   - Documento único (intentar registrar duplicate)
   - Teléfono 10 dígitos
   - Email válido
   - Fecha de nacimiento ≤ hoy

---

## Preparación para Producción V1

### Checklist Previo al Despliegue

#### Infraestructura
- [ ] Proveedor elegido (Render, Heroku, servidor Linux, etc.)
- [ ] Dominio y HTTPS configurado
- [ ] PostgreSQL 18+ privado (TLS verify-full)
- [ ] Redis privado compartido (opcional pero recomendado)
- [ ] Proxy inverso (nginx, Cloudflare, etc.)
- [ ] Secretos en gestor de entorno (no en Git)

#### Código y Configuración
- [ ] `DJANGO_DEBUG=False` en producción
- [ ] `DJANGO_SECRET_KEY` generada aleatoriamente
- [ ] `DJANGO_ALLOWED_HOSTS` configurado con dominio real
- [ ] `DJANGO_CSRF_TRUSTED_ORIGINS` con origen HTTPS
- [ ] `DJANGO_BEHIND_HTTPS_PROXY=True` si es necesario
- [ ] `DB_SSLMODE=verify-full` y certificado raíz configurado
- [ ] `DJANGO_MEMBER_PORTAL_ENABLED=False` para V1
- [ ] `collectstatic` ejecutado y archivos servidos por proxy
- [ ] Servidor WSGI (Gunicorn, uWSGI) en lugar de `runserver`

#### Base de Datos
- [ ] Respaldo de SQLite (si aplica)
- [ ] Duplicados de pago/membresía revisados y corregidos
- [ ] `manage.py migrate` ejecutado exitosamente
- [ ] `manage.py check --deploy` sin advertencias críticas
- [ ] Miembros, planes y pagos reconciliados
- [ ] Importación de Excel definida e implementada (si es necesaria)

#### Seguridad
- [ ] Django Admin: acceso restringido por IP/proxy
- [ ] Permisos de usuarios: recepción sin `is_superuser`, puerta sin `is_staff`
- [ ] Rate limiting: implementado en proxy + Django
- [ ] HTTPS: certificado válido, HSTS habilitado
- [ ] Cookies: `SECURE=True`, `HTTPONLY=True`, `SAMESITE=Lax`
- [ ] Headers de seguridad: `X-Content-Type-Options`, `X-Frame-Options`

#### Monitoreo y Mantenimiento
- [ ] Alertas configuradas (errores, BD, Redis)
- [ ] Copias de seguridad: automatizadas y probadas
- [ ] Rotación de secretos: plan definido
- [ ] Bitácora de acceso: purga programada cada 12 meses
- [ ] Logs: centralizados, retención >= 30 días
- [ ] Métricas: ingresos, membresías, usuarios activos

#### Cumplimiento Legal
- [ ] Privacidad: consentimiento Habeas Data (Ley 1581 de 2012)
- [ ] Retención: política de datos definida
- [ ] Auditoría: permisos y anulaciones registradas
- [ ] Acceso: controles de rol implementados

#### Testing en Producción
- [ ] Crear cuenta de prueba (recepción + admin + puerta)
- [ ] Registrar miembro y pago
- [ ] Verificar renovación y congelación
- [ ] Anular pago y verificar exclusión de ingresos
- [ ] Acceso kiosco: documento válido, inválido, vencido
- [ ] Dashboard: métricas, ingresos, estados

---

## Desarrollo Futuro (V2+)

### Portal de Miembros
- Consulta de plan vigente y días restantes
- Calendario de asistencia mensual
- Racha de asistencia
- Alertas de renovación

### Mejoras Planeadas
- Importación de histórico desde Excel
- Integración de pago online (integración con proveedores)
- Apertura física de puertas (integración con cerraduras)
- Reportes avanzados (ingresos por período, por plan, retención)
- Sistema de notificaciones (WhatsApp, email)
- API móvil (app de miembro, app de staff)

---

## Contribución

Para cambios significativos:
1. Crear rama desde `main`: `git checkout -b feature/tu-feature`
2. Seguir el modelo de ADR para decisiones arquitectónicas
3. Escribir tests para nuevas funcionalidades
4. Actualizar este README si aplica
5. Crear pull request

---

## Licencia

[Especificar licencia aquí si aplica]

---

## Contacto y Soporte

Para preguntas, reportar bugs o solicitar características:
- 📧 Contacto: [especificar email/canal]
- 📋 Issues: Crear en el repositorio con contexto
- 🔗 Documentación: [docs/adr/](docs/adr/README.md)

---

**Última actualización**: 2026-12-07  
**Versión**: 1.0.0 (V1)
