# Plan de desarrollo

## Critical Shift: TI

Este plan lleva el prototipo actual —una pantalla de tickets con tres incidentes de muestra— a una primera versión completa y luego a una campaña ampliada. Cada fase termina con una versión jugable y criterios claros para decidir si se avanza. Las estimaciones son orientativas para una persona desarrollando a tiempo parcial y pueden variar según el estilo visual y la experiencia con Godot.

## Resumen de fases

| Fase | Objetivo | Estimación orientativa |
|---|---|---:|
| 0. Preparación | Asegurar el proyecto y decidir el alcance del prototipo | 2–4 días |
| 1. Bucle de tickets | Convertir la demostración actual en un ciclo de trabajo consistente | 1–2 semanas |
| 2. Exploración y oficina | Construir un espacio explorable y conectar interacción con tickets | 2–3 semanas |
| 3. Diagnóstico y herramientas | Dar profundidad a la resolución y al inventario | 2–3 semanas |
| 4. Primer día completo | Entregar una sección corta con historia, NPC y cierre diario | 2–3 semanas |
| 5. Prototipo vertical | Pulir una muestra representativa de la experiencia final | 3–5 semanas |
| 6. Producción de campaña | Expandir días, zonas, personajes e incidentes | 6–12 semanas |
| 7. Pulido y publicación | Mejorar claridad, estabilidad, accesibilidad y distribución | 2–4 semanas |

Las fases 0 a 5 forman la ruta recomendada antes de comprometerse con la campaña completa.

## Fase 0 — Preparación del proyecto

**Objetivo:** dejar una base segura y definir qué se considera una primera experiencia divertida.

**Trabajo**

- Confirmar versión objetivo de Godot y plataforma inicial.
- Revisar que Git tenga el proyecto, escenas fuente y archivos de configuración, excluyendo `.godot/` y otros archivos generados.
- Crear una escena principal estable y documentar cómo abrir y ejecutar el juego.
- Definir controles, resolución de referencia y estilo visual provisional.
- Reducir el prototipo inicial a un objetivo concreto: atender varios tickets y terminar una jornada corta.

**Entregables:** proyecto ejecutable desde una instalación limpia de Godot, README actualizado y lista priorizada de tareas.

**Criterio de salida:** otra persona puede clonar el repositorio, abrir el proyecto y llegar a la escena principal sin pasos ocultos.

## Fase 1 — Bucle de tickets

**Objetivo:** hacer que los tickets sean datos y que la jornada tenga principio, desarrollo y cierre.

**Trabajo**

- Definir un recurso o formato de datos para solicitante, síntoma, ubicación, prioridad, pistas, acciones y resultado.
- Implementar cola de tickets, selección de caso, estado abierto/en curso/resuelto y registro de cierre.
- Añadir prioridades legibles y una noción sencilla de tiempo o carga diaria.
- Separar interfaz, datos y lógica para permitir añadir casos sin duplicar código.
- Añadir estados vacíos, mensajes de resultado y tratamiento de fin de jornada.

**Contenido inicial sugerido:** mouse extraviado, monitor sin señal, teclado defectuoso, impresora detenida y acceso a carpeta compartida.

**Criterio de salida:** se puede completar una jornada con varios incidentes; los tickets cambian de estado correctamente y los datos no están incrustados en la lógica de la interfaz.

## Fase 2 — Exploración y oficina

**Objetivo:** trasladar parte del trabajo a un espacio físico que el jugador recorre.

**Trabajo**

- Elegir perspectiva cenital o isométrica y probarla en una sola habitación antes de crear más mapas.
- Implementar movimiento, colisiones, cámara y puntos de interacción.
- Crear una oficina TI y un área pequeña de escritorios conectadas por puertas o transiciones sencillas.
- Mostrar nombre y contexto del objeto al acercarse, con una indicación clara del botón de interacción.
- Permitir aceptar un ticket desde el PC y visitar el puesto relacionado.
- Mantener legibles las rutas, puertas, puestos y objetos importantes.

**Criterio de salida:** el jugador puede ir del escritorio TI al puesto de una persona, interactuar con un objeto relacionado y volver sin perder el contexto del caso.

## Fase 3 — Diagnóstico y herramientas

**Objetivo:** convertir cada caso en una pequeña investigación con decisiones comprensibles.

**Trabajo**

- Crear un conjunto de acciones reutilizables, como preguntar, inspeccionar, comparar, probar repuesto y verificar.
- Registrar pistas encontradas en un diario asociado al ticket.
- Incorporar mochila de capacidad limitada y armario de suministros en la oficina.
- Añadir herramientas iniciales: destornillador, mouse de repuesto, teclado de repuesto y cable de red.
- Hacer que las herramientas habiliten acciones concretas, con comentarios claros cuando falte el equipo necesario.
- Diferenciar una solución inmediata de una solución duradera y permitir verificar el resultado.
- Añadir consecuencias suaves por diagnóstico apresurado, como retrabajo o gasto de repuesto.

**Criterio de salida:** al menos tres casos requieren pistas distintas y una herramienta o acción relevante; el jugador puede explicar por qué eligió la solución.

## Fase 4 — Primer día completo

**Objetivo:** crear una sección corta que demuestre el tono y la estructura narrativa del juego.

**Trabajo**

- Incorporar de tres a cinco NPC con nombres, roles, rutinas sencillas y diálogo breve.
- Añadir recepción u otra zona pequeña como segundo espacio accesible.
- Crear secuencia de inicio del día, recepción de solicitudes, atención y resumen final.
- Introducir confianza como indicador visible mediante comunicación y seguimiento, evitando castigos graves.
- Desbloquear una nueva herramienta o permiso al finalizar el día.
- Guardar el progreso al terminar la jornada.

**Criterio de salida:** una sesión de 15–25 minutos cuenta una historia pequeña, presenta variedad de trabajo y termina con una razón clara para continuar.

## Fase 5 — Prototipo vertical

**Objetivo:** pulir una porción breve que represente la calidad y variedad esperadas del juego completo.

**Alcance recomendado:** tres días, dos o tres zonas, cuatro NPC principales y entre seis y ocho casos. Incluir un incidente que parezca individual y termine mostrando una causa compartida, como el Wi‑Fi inestable de una zona.

**Trabajo**

- Completar arte temporal coherente, sonidos básicos, animaciones y lectura visual de estados.
- Ajustar duración de jornada, volumen de tickets y velocidad de desplazamiento.
- Añadir opciones esenciales: volumen, tamaño de texto y controles remapeables o configurables.
- Guardar y cargar entre jornadas.
- Observar a varias personas jugar sin instrucciones y anotar dónde se confunden o se aburren.
- Corregir los problemas de comprensión y ritmo detectados antes de ampliar contenido.

**Criterio de salida:** jugadores nuevos comprenden el objetivo, terminan la muestra y pueden describir una decisión memorable. La evaluación debe confirmar que investigar y desplazarse aportan algo más que leer y pulsar botones.

## Fase 6 — Producción de campaña

**Objetivo:** ampliar el contenido usando sistemas ya validados.

**Contenido objetivo inicial:** campaña de unos diez días, seis zonas progresivas, ocho NPC destacados y entre 25 y 35 incidentes, con casos opcionales y variaciones.

**Orden de producción**

1. Crear una plantilla de incidente y validar su legibilidad.
2. Producir incidentes de hardware, cuentas, impresión y software.
3. Añadir salas de reunión, recepción y bodega.
4. Introducir cableado, conectividad y herramientas de diagnóstico.
5. Incorporar oficina del jefe, autorizaciones y compras.
6. Construir sala de servidores y casos encadenados con dependencias.
7. Añadir desenlaces basados en decisiones acumuladas y estado de confianza.

Los comandos de terminal se presentan como opciones guiadas con explicación del resultado. No se requiere conocer comandos reales para avanzar. Las acciones de recuperación o cambio de configuración indican posibles efectos antes de confirmar.

**Criterio de salida:** todas las jornadas tienen un ritmo identificable, los casos avanzados se pueden resolver con pistas del juego y ninguna ruta principal queda bloqueada por un error temprano.

## Fase 7 — Pulido y publicación

**Objetivo:** preparar una versión estable que otras personas puedan instalar y jugar.

**Trabajo**

- Corregir errores y revisar partidas nuevas, guardadas y retomadas.
- Ajustar rendimiento, foco de interfaz, navegación y tamaños de pantalla.
- Añadir subtítulos, contraste suficiente, señales no basadas solo en color y opciones de presión temporal.
- Revisar ortografía, consistencia de nombres, tutoriales y mensajes de error.
- Preparar exportaciones para la plataforma elegida y una página con controles y requisitos.
- Hacer una prueba de instalación en un equipo limpio.

**Criterio de salida:** una persona puede instalar, iniciar, guardar, cerrar y retomar una partida sin asistencia; los errores conocidos y limitaciones quedan documentados.

## Prioridades de alcance

### Imprescindible para el primer prototipo

- Movimiento o interacción directa, según se elija para la vista inicial.
- Cola de tickets y estados claros.
- Varias acciones de diagnóstico.
- Dos espacios conectados.
- Inventario pequeño de herramientas.
- Una jornada completa con cierre.

### Puede esperar

- Campaña de diez días.
- Sala de servidores compleja.
- Muchos personajes y diálogos ramificados.
- Editor de mapas, compras extensas o simulación de una terminal real.
- Múltiples finales cinematográficos.

## Riesgos y decisiones tempranas

- **Perspectiva:** hacer una prueba corta de movimiento y lectura de espacios antes de producir arte definitivo.
- **Alcance:** limitar el primer prototipo vertical a pocos casos y habitaciones; no crear diez días de contenido antes de validar el bucle.
- **Jerga técnica:** cada acción y resultado debe explicarse en lenguaje cotidiano, con detalles técnicos opcionales.
- **Ritmo diario:** probar límite de tiempo y modo relajado con jugadores; el reloj debe ayudar a priorizar, no penalizar exploración.
- **Casos poco variados:** combinar síntomas, ubicaciones, personas y consecuencias, evitando cambiar solo el texto del ticket.

## Próximo hito recomendado

Completar la Fase 1 y preparar una prueba de la Fase 2 con una habitación exploratoria sencilla. Así se podrá decidir pronto si el movimiento presencial funciona junto al sistema de tickets antes de invertir en mapas, arte y una campaña extensa.
