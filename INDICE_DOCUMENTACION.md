# 📖 Índice de Documentación - Passion Fitness

> Referencia completa de toda la documentación del proyecto

---

## 📋 Archivos de Documentación

### Principal
- **[README.md](README.md)** (45 KB)
  - Documentación completa del proyecto
  - Stack tecnológico, arquitectura, capacidades y restricciones
  - Guías de setup, testing y producción

### Complementarios
- **[GUIA_RAPIDA.md](GUIA_RAPIDA.md)** (5 KB)
  - Referencia rápida para desarrolladores
  - Comandos, rutas, tablas de roles
  - Checklist mínimo de producción

- **[CHANGELOG_README.md](CHANGELOG_README.md)** (5.5 KB)
  - Histórico de cambios en documentación
  - Estadísticas y validación

---

## 🏗️ Decisiones de Arquitectura (ADR)

Ubicación: `/docs/adr/`

| ADR | Título | Área |
|-----|--------|------|
| **[0001](docs/adr/0001-monolito-django.md)** | Monolito Django | Architecture |
| **[0002](docs/adr/0002-apps-por-dominio.md)** | Aplicaciones por dominio | Architecture |
| **[0003](docs/adr/0003-renderizado-con-plantillas-django.md)** | Renderizado con plantillas (Reemplazada) | Frontend |
| **[0004](docs/adr/0004-sqlite.md)** | SQLite como BD configurada | Database |
| **[0005](docs/adr/0005-autenticacion-y-administracion.md)** | Autenticación Django | Security |
| **[0006](docs/adr/0006-integridad-y-trazabilidad-de-pagos.md)** | Integridad de pagos | Business Logic |
| **[0007](docs/adr/0007-dominio-colombia.md)** | Dominio localizado | Localization |
| **[0008](docs/adr/0008-papel-de-react-vite.md)** | React/Vite frontend | Frontend |
| **[0009](docs/adr/0009-api-rest-sesion.md)** | API REST autenticada | API |
| **[0010](docs/adr/0010-postgresql-operacion.md)** | PostgreSQL para operación | Database |

👉 [Ver índice ADR completo](docs/adr/README.md)

---

## 📚 Otros Documentos

| Archivo | Descripción |
|---------|-------------|
| **[AGENTS.md](AGENTS.md)** | Reglas de negocio para agentes IA (Habeas Data, roles, restricciones) |
| **[ASUNCIONES.md](ASUNCIONES.md)** | Supuestos y decisiones pendientes |

---

## 🗂️ Estructura de Código

### Backend (`backend/`)
```
backend/
├── manage.py              # CLI Django
├── requirements.txt       # Dependencias Python
├── config/                # Configuración
│   ├── settings.py
│   ├── urls.py
│   ├── wsgi.py
│   └── asgi.py
└── apps/
    ├── members/           # Gestión de miembros
    ├── plans/             # Planes de membresía
    ├── billing/           # Pagos y membresías
    ├── access/            # Kiosco y acceso
    └── dashboard/         # API y estadísticas
```

### Frontend (`frontend/`)
```
frontend/
├── package.json
├── vite.config.js
└── src/
    ├── App.jsx
    ├── api.js             # Cliente HTTP
    ├── AccessKiosk.jsx
    ├── Dashboard.jsx
    ├── MemberPortal.jsx   # (Futuro - V2)
    └── ...
```

---

## 🎯 Búsqueda por Tema

### Configuración e Instalación
- **Setup Desarrollo**: [README → Puesta en Marcha](README.md#puesta-en-marcha-windows)
- **PostgreSQL**: [README → Base de Datos](README.md#base-de-datos)
- **Variables de Entorno**: [README → Producción](README.md#preparación-para-producción-v1)

### Funcionalidades y Capacidades
- **Gestión de Miembros**: [README → Capacidades](README.md#gestión-de-miembros)
- **Planes y Membresías**: [README → Capacidades](README.md#planes-y-membresías)
- **Pagos**: [README → Capacidades](README.md#pagos-y-renovaciones)
- **Kiosco**: [README → Capacidades](README.md#kiosco-de-acceso)
- **Portal de Miembros**: [README → Portal](README.md#portal-de-miembros-futuro---v2)

### Restricciones y Limitaciones
- **Negocio**: [README → Restricciones](README.md#restricciones-de-negocio)
- **Técnicas**: [README → Restricciones](README.md#restricciones-técnicas)
- **Acceso**: [README → Restricciones](README.md#restricciones-de-acceso)
- **Datos**: [README → Restricciones](README.md#restricciones-de-datos)
- **Producción**: [README → Restricciones](README.md#restricciones-de-producción)

### Roles y Permisos
- **Tabla de Roles**: [README → Capacidades vs. Roles](README.md#capacidades-vs-restricciones-matriz-rápida)
- **Recepción**: [AGENTS.md](AGENTS.md#recepción-staff)
- **Administrador**: [AGENTS.md](AGENTS.md#administrador-issuperuser)
- **Puerta**: [AGENTS.md](AGENTS.md#control-de-acceso-y-asistencia)

### API y Endpoints
- **Referencia de API**: [README → API](README.md#api)
- **Endpoints por rol**: [README → API](README.md#api)
- **Autenticación**: [ADR-0009](docs/adr/0009-api-rest-sesion.md)

### Testing
- **Backend**: [README → Testing](README.md#backend-pythondjango)
- **Frontend**: [README → Testing](README.md#frontend-reactvite)
- **Integración**: [README → Testing](README.md#integración-manual)

### Producción
- **Preparación**: [README → Producción](README.md#preparación-para-producción-v1)
- **Checklist**: [README → Checklist](README.md#checklist-previo-al-despliegue)
- **Seguridad**: [README → Checklist → Seguridad](README.md#seguridad)
- **Caché**: [README → Caché](README.md#caché-de-acceso-local-y-compartida)

---

## 🔍 Búsqueda por Stack

### Python / Django
- [ADR-0001: Monolito Django](docs/adr/0001-monolito-django.md)
- [ADR-0005: Autenticación Django](docs/adr/0005-autenticacion-y-administracion.md)
- [Backend Setup](README.md#puesta-en-marcha-windows)
- [Backend Testing](README.md#backend-pythondjango)

### React / Vite
- [ADR-0008: React/Vite Frontend](docs/adr/0008-papel-de-react-vite.md)
- [Frontend Setup](README.md#puesta-en-marcha-windows)
- [Frontend Testing](README.md#frontend-reactvite)

### Base de Datos
- [ADR-0004: SQLite](docs/adr/0004-sqlite.md)
- [ADR-0010: PostgreSQL](docs/adr/0010-postgresql-operacion.md)
- [Base de Datos](README.md#base-de-datos)

### API y Autenticación
- [ADR-0009: API REST Sesión](docs/adr/0009-api-rest-sesion.md)
- [Endpoints API](README.md#api)

---

## 🎓 Guías por Rol

### Nuevo Desarrollador
1. Lee: [Stack Tecnológico](README.md#stack-tecnológico)
2. Lee: [Decisiones de Arquitectura](README.md#decisiones-de-arquitectura)
3. Sigue: [Setup Desarrollo](README.md#puesta-en-marcha-windows)
4. Consulta: [GUIA_RAPIDA.md](GUIA_RAPIDA.md)

### Staff / Recepción
1. Lee: [Capacidades del Sistema](README.md#capacidades-del-sistema)
2. Revisar: [Restricciones de Negocio](README.md#restricciones-de-negocio)
3. Consultar: [API Endpoints](README.md#api)
4. Referencia: [GUIA_RAPIDA.md → Tabla de Roles](GUIA_RAPIDA.md#tabla-de-roles)

### Administrador
1. Lee: [Checklist Producción](README.md#checklist-previo-al-despliegue)
2. Configure: [Base de Datos](README.md#base-de-datos)
3. Implemente: [Gestión de Personal](README.md#gestión-de-personal)
4. Monitoree: [Checklist → Monitoreo](README.md#monitoreo-y-mantenimiento)

### DevOps
1. Siga: [Preparación Producción](README.md#preparación-para-producción-v1)
2. Implemente: [Checklist Producción](README.md#checklist-previo-al-despliegue)
3. Configure: [PostgreSQL + Redis](README.md#base-de-datos)
4. Automatice: [Bitácora Purga](README.md#mantenimiento)

---

## 📱 Tabla Rápida de Contenidos

| Sección | Ubicación | Líneas |
|---------|-----------|--------|
| **Visión General** | [README](README.md#visión-general) | 7 |
| **Stack Tecnológico** | [README](README.md#stack-tecnológico) | 30 |
| **Estructura** | [README](README.md#estructura-del-proyecto) | 50 |
| **Decisiones** | [README](README.md#decisiones-de-arquitectura) | 25 |
| **Capacidades** | [README](README.md#capacidades-del-sistema) | 90 |
| **Restricciones** | [README](README.md#restricciones-y-limitaciones) | 120 |
| **Flujo Arquitectónico** | [README](README.md#flujo-arquitectónico) | 25 |
| **Setup** | [README](README.md#puesta-en-marcha-windows) | 60 |
| **Personal** | [README](README.md#gestión-de-personal) | 50 |
| **Kiosco** | [README](README.md#kiosco-de-acceso-acceso) | 35 |
| **BD** | [README](README.md#base-de-datos) | 80 |
| **API** | [README](README.md#api) | 60 |
| **Testing** | [README](README.md#testing) | 50 |
| **Producción** | [README](README.md#preparación-para-producción-v1) | 100 |

---

## ✅ Validación

- [x] Stack tecnológico documentado
- [x] ADR referenciados
- [x] Capacidades listadas
- [x] Restricciones detalladas
- [x] Setup explicado
- [x] Testing guidelineS
- [x] Producción checklist
- [x] Índice organizado

---

## 📞 Soporte y Contacto

Para preguntas sobre:
- **Documentación**: Ver [Contacto y Soporte](README.md#contacto-y-soporte)
- **Configuración**: Ver [Puesta en Marcha](README.md#puesta-en-marcha-windows)
- **Problemas**: Crear issue en el repositorio

---

**Versión**: 2.0  
**Última actualización**: 2026-12-07  
**Estado**: ✅ Completa y actualizada
