# Asunciones del negocio

Este documento reúne decisiones provisionales e incógnitas que conviene confirmar con el negocio. **No sustituye** las reglas ya implementadas en [AGENTS.md](./AGENTS.md): una asunción no debe tratarse como requisito aprobado ni como comportamiento garantizado por el sistema.

## Contexto y alcance

- Se asume que el gimnasio opera en Colombia: los importes se expresan en COP, se manejan documentos colombianos y las fechas de negocio usan `America/Bogota`.
- La V1 está pensada para uso interno de recepción y administración. El portal de miembros está deshabilitado por defecto y solo se habilita expresamente para pruebas aisladas.
- Se asume que cada miembro es una persona identificada por un número de documento único, sin importar el tipo (el kiosco de acceso no lo pide). El sistema no define un proceso para fusionar duplicados ni para reutilizar un documento que ya figure en un miembro archivado.
- Kiosco de acceso: la cédula por sí sola es un secreto débil (cualquiera podría digitar la de otra persona). Se asume que el equipo está a la vista del personal; un PIN, QR o tarjeta queda para una fase posterior. La apertura física está simulada y no se definió el comportamiento sin conexión.
- El consentimiento de Habeas Data actual no menciona el registro de asistencia; queda pendiente revisarlo con asesoría legal. La bitácora de accesos se conserva 12 meses (ejecutar `purgar_bitacora_acceso` periódicamente).
- La importación histórica desde Excel aún no está definida. Antes de importar, se deben acordar la correspondencia de columnas, el tratamiento de documentos duplicados, la reconstrucción de períodos y la conciliación de pagos.

## Pagos y contabilidad

- Se decidió que no habrá pagos parciales: cada membresía admite como máximo un pago. El flujo de la API crea pago y membresía juntos; una renovación crea otra membresía y otro pago. En planes de pareja se crean dos pagos y dos membresías independientes en una misma operación. No hay flujo para anticipos, cuotas ni pagos sin membresía.
- El monto puede diferir del precio del plan y debe ser positivo, salvo en planes gratuitos, que permiten cero. No se especifica cómo autorizar, registrar ni reportar descuentos, recargos, devoluciones o reembolsos.
- Los métodos admitidos hoy son efectivo, Nequi, Daviplata, transferencia/PSE y tarjeta. No se define el tratamiento de otros medios ni las comisiones de los proveedores.
- Anular un pago individual inactiva su membresía, conserva el registro y sus fechas, y no desplaza renovaciones posteriores ya registradas. Las nuevas anulaciones registran motivo, usuario y fecha/hora; las anteriores pueden carecer de esos datos. Los pagos de pareja no se pueden anular. El procedimiento de devolución o corrección de una anulación aún no está definido; la anulación no realiza una devolución.
- No se especifica qué comprobante debe entregarse, si la referencia es obligatoria para algunos métodos, ni qué información debe contener un cierre de caja.

## Membresías, vigencia y renovaciones

- La duración del plan se interpreta como días calendario inclusivos: una duración de `N` días termina en `fecha_inicio + max(N - 1, 0) días`. La duración cero termina el mismo día.
- Si no se indica una fecha de inicio, una renovación se programa al día siguiente del vencimiento operativo más lejano que no haya terminado en la fecha del pago; de lo contrario, comienza en la fecha del pago. Se ignoran las membresías con pagos anulados.
- Se asume que la fecha del pago y la fecha de inicio de la membresía son conceptos distintos. Actualmente el endpoint de pago no permite indicar la fecha del pago; esta toma el valor predeterminado del sistema.
- La API acepta una fecha de inicio explícita y rechaza solapamientos con membresías operativas. Los formularios de registro y renovación solo permiten hoy o una fecha posterior; la API individual no impone ese mínimo. Queda por confirmar si se debe restringir también la retroactividad en la API.
- Las membresías históricas conservan sus fechas al cambiar o desactivar un plan. No está definido si modificar el nombre de un plan debe cambiar cómo se presenta en el historial.
- La congelación añade cinco días a una membresía vigente, una sola vez y por acción del administrador. No se define una pausa con fechas de ausencia, transferencia, prórroga por cierre del gimnasio ni cancelación anticipada.
- La corrección del inicio solo está permitida para membresías individuales cuyo inicio actual es hoy en Colombia; desplaza la fecha final sin crear un pago y conserva la congelación. Las correcciones o congelaciones que causen solapamientos se rechazan; no desplazan otras membresías. No se permiten en membresías con pagos anulados ni de planes gratuitos.

## Miembros y operación

- Archivar un miembro se entiende como retirarlo de los flujos operativos sin eliminar su información financiera ni sus membresías. No se define un plazo de retención ni un proceso de anonimización o eliminación por solicitud del titular.
- Un miembro archivado no puede recibir nuevos pagos ni renovaciones; su historial se conserva para auditoría.
- El consentimiento se registra como un indicador y una fecha/hora. No se define cómo se presenta y conserva el texto autorizado, cómo se demuestra su versión o cómo se registra su revocación.
- No se especifican requisitos obligatorios para teléfono, correo electrónico o fecha de nacimiento más allá de las validaciones técnicas actuales.
- Los roles actuales se basan en los permisos de Django (`is_staff` y `is_superuser`). No se ha definido un catálogo de permisos más granular ni otros perfiles (por ejemplo, gerente, contador o entrenador).

## Estados e informes

- Los estados visibles se calculan con fechas locales y los períodos incluyen tanto la fecha de inicio como la de fin.
- Las alertas de seguimiento incluyen vencimientos hoy y en 1, 3 o 7 días; se pueden registrar contactos por llamada, WhatsApp o mensaje. No se han definido notificaciones automáticas, responsables ni frecuencia de contacto.
- Los informes excluyen pagos anulados de ingresos. No se define una contabilidad de caja frente a ingresos devengados, el tratamiento de pagos registrados con fecha retroactiva ni una política de cierres contables.
- La API rechaza nuevos períodos operativos superpuestos. Para datos históricos preexistentes con solapamientos, sigue pendiente definir su depuración y comprobar su presentación en pantallas e informes.

## Decisiones pendientes de confirmar

1. ¿Se deben restringir las fechas de inicio retroactivas en la API individual?
2. ¿Qué proceso debe seguirse para corregir una anulación o devolver dinero, y se debe ajustar la membresía?
3. ¿Qué reglas aplican a descuentos, comprobantes y cierres de caja?
4. ¿Qué texto y versión del consentimiento deben conservarse y cómo se atiende su revocación?
5. ¿Qué procedimiento de retención, anonimización o eliminación aplica a los datos de miembros?
6. ¿Qué reglas de negocio deben aplicarse al importar y conciliar el historial de Excel y depurar solapamientos existentes?
7. ¿La apertura física de la puerta y la operación sin conexión forman parte del alcance de V1?

## Cómo mantener este documento

- Añadir aquí las decisiones que aún requieren confirmación, indicando responsable o fecha si se conocen.
- Cuando una decisión sea aprobada, actualizar primero el comportamiento y las reglas de negocio documentadas; retirar o marcar la asunción correspondiente como resuelta.
- No implementar una asunción como regla obligatoria sin confirmación del negocio, salvo que se acuerde explícitamente como decisión provisional.
