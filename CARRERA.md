# Critical Shift: TI — Carrera de Alex

## Prototipo jugable

Pulsa F5 para abrir el menú principal o F6 en scenes/carrera.tscn para entrar directamente. Esc pausa la partida. Por defecto usa WASD o flechas, Shift para correr, las teclas 1 a 7 para elegir equipo y E sobre la marca. El minimapa muestra el piso en que estás. Las teclas siguen las direcciones de la pantalla y M abre el mapa con todos los pisos. El verde indica tu posición y el anillo dorado el destino. Las franjas claras permiten cruzar los sectores cerrados. Vuelve a TI después del último encargo o desde las 18:00. El archivo user://carrera_1.json registra intervenciones y decisiones. Al cargar reapareces en TI.

## Sedes y circulación

Cada piso tiene cuatro salas unidas por pasillos en cruz. El ascensor ocupa el mismo lugar en todos, en el centro de la fachada norte.

| Empresa | Distribución | Pisos | Casillas por piso | Áreas |
|---|---|---:|---:|---:|
| Nexo Norte | Oficina · Atención y administración | 3 | 20 × 20 | 12 |
| Ruta Sur | Terminal · Dos muelles de carga | 4 | 24 × 24 | 16 |
| Prisma Digital | Estudios · Imagen y sonido | 4 | 20 × 20 | 16 |
| Nodo Austral | Centro de datos | 5 | 24 × 24 | 20 |

### Nuevas áreas por día

| Día | Nexo Norte | Ruta Sur | Prisma Digital | Nodo Austral |
|---|---|---|---|---|
| 1 | Soporte TI, Recepción, Atención, Reuniones, Finanzas, Cafetería, Descanso, Capacitación | Soporte TI, Recepción, Control, Despacho, Cafetería, Descanso, Capacitación, Reuniones | Soporte TI, Recepción, Producción, Estudio, Cafetería, Descanso | Soporte TI, Monitoreo, Nodos, Cafetería, Reuniones, Descanso, Capacitación |
| 2 | Ventas | Andenes, Bodega, Flota | Reuniones, Edición, Cabina | Enlaces, Cableado, Almacenaje |
| 3 | Gerencia | Operaciones, Aduana | Bodega, Operaciones, Laboratorio | DNS, Redes, Fibra |
| 4 | Bodega | Redes, Inventario | Redes, Color | Respaldos, Réplicas, SAN, Balanceo |
| 5 | Archivo | Servidores | Servidores, Streaming | Servidores, Clúster, Contingencia |

Nexo reparte la atención al público, las oficinas y la gerencia en tres pisos. Ruta Sur deja los andenes y el despacho en la planta baja. Prisma separa los estudios de la edición y los servidores. Nodo Austral dedica casi todo el edificio a redes, réplicas y almacenamiento. En todas, la Cafetería y la sala de Descanso abren el primer día.

Las salas cerradas se ven a través del cristal, sin poder entrar. El minimapa está girado igual que la cámara. Los permisos se reinician al comenzar el siguiente ciclo, mientras Alex conserva su equipo.

Las herramientas se entregan por jornada durante el primer ciclo. El día 1 se obtienen el mouse y el teclado, el 2 el destornillador y el cable, el 3 el probador, el 4 el USB y el 5 el manual.


## Evaluación y movilidad

Todos los importes son ficticios. Alex comienza con $850.000 CLP mensuales. Cada cinco días recibe 25 casos, más los que se reabran, y decide su siguiente contrato. Al cerrar el turno en TI se muestra un informe por ticket con el tiempo desde su llegada, el cumplimiento del plazo y la satisfacción. El informe se conserva al guardar y permite continuar al día siguiente. En el día 5 abre el correo de Alex con la renovación y las propuestas de las empresas para las que alcanzó el puntaje requerido.

## Negociación por correo

Cada propuesta detalla el sueldo mensual, la especialidad, las áreas, la carga de consola y las ayudas disponibles. Puedes pedir una vez por empresa $25.000, $50.000 o $100.000 adicionales. El presupuesto depende del puesto y del puntaje. Si la empresa aprueba solo una parte o rechaza el aumento, conservas al menos la oferta inicial.

Puedes volver al informe con Esc y retomar la negociación. La partida conserva los mensajes leídos, las respuestas y los rechazos. Firmar inicia otro ciclo de cinco días y cierra las demás propuestas. Si rechazas todas, puedes seguir en tu empresa con el mismo sueldo.

La satisfacción simulada parte de 100 por ticket. Se restan 5 si Alex no confirma la recepción por correo ni hace dos preguntas distintas, 15 por cada hipótesis o intervención incorrecta, 15 por un arreglo provisional y 30 si el ticket vence. Un ticket urgente o alto sin atender al cerrar vale cero. Si se resuelve a tiempo pero se consume más del 75 % del plazo, se restan 10 en lugar de 30. La valoración mínima es cero.

El ciclo comienza con 100 puntos. Cada hipótesis o intervención incorrecta y cada ticket tardío restan 5 puntos. Además se descuenta la cuarta parte de la diferencia entre 100 y la satisfacción media del ciclo, redondeada al entero más cercano, y se suma un punto por cada tarea sin apuro, hasta 15. El resultado va de 0 a 100. Las partidas anteriores conservan sus errores y solo se promedian las valoraciones disponibles.

| Empresa | Especialidades A a D | Puntos para entrar | Aumento al entrar |
|---|---|---:|---:|
| Nexo Norte | Finanzas, Ventas, Gerencia, Archivo | 0 | $50.000 + $500 por punto |
| Ruta Sur | Despacho, Flota, Aduana, Inventario | 60 | $75.000 + $500 por punto |
| Prisma Digital | Estudio, Edición, Laboratorio, Streaming | 85 | $100.000 + $500 por punto |
| Nodo Austral | Nodos, Almacenaje, Réplicas, Clúster | 95 | $125.000 + $500 por punto |

Quedarse siempre es posible. Al renovar, con 75 a 94 puntos se obtiene un aumento de $50.000 y con 95 o más se obtienen $75.000. Por debajo de 75 se conserva el sueldo actual. Con 80 puntos en Nexo, Alex puede quedarse por $900.000 o irse a Ruta Sur por $965.000. Prisma queda fuera de alcance durante ese ciclo.

## Sesiones remotas

En el PC de Alex, pulsa E para iniciar el chat. Haz al menos una pregunta y revisa los registros. Cada consulta gasta 30 minutos y es opcional. Elige la causa y aplica la corrección. Escape deja la sesión en pausa. Usa F1 para estudiar los comandos del caso y F2 para consultar tus notas mientras recorres la oficina. El usuario confirma la recuperación por mensaje.

## Empresas y consola

En Galeria.html abre Empresas y elige una compañía y una jornada. El plano esquemático muestra las áreas de cada sede. Pulsa un área o un encargo para localizarlo. El dorado indica selección y el verde marca las aperturas de hoy.

| Puesto | Casos de consola por ciclo | Ayuda |
|---|---:|---|
| Nexo Norte · Inicial | 9 | Comandos guiados con explicación |
| Ruta Sur · Intermedio | 14 | Tres opciones sin explicación |
| Prisma Digital · Avanzado | 21 | Escritura con la primera palabra visible |
| Nodo Austral · Sénior | 25 | Escritura de memoria |

Nodo Austral exige 95 puntos para entrar. Su aumento de traslado es $125.000 más $500 por punto. La sede completa se dedica a redes y servidores, incluidos enlaces, DNS, réplicas, nodos y clúster. Sus 25 intervenciones combinan la consola local y la remota.

Pulsa F1 durante el recorrido para consultar el manual de la empresa. En la marca E abre la consola. Elige o escribe la instrucción y pulsa Enter. Escape permite volver a estudiar. El juego ignora mayúsculas y espacios repetidos. Los comandos funcionan en la simulación y nunca se ejecutan en el sistema operativo.

Godot obtiene los perfiles de assets/oficina/sedes.gd y los comandos presenciales de scripts/empresas.gd y el escritorio de soporte de scripts/remoto.gd. La galería vinculada lee la constante FIRMS del primer archivo como JSON, sin ejecutar GDScript. Mantén el formato JSON después de const FIRMS = y guarda los comandos por separado. staff indica quién trabaja en cada sala, con 0 para las salas sin personal. floors enumera las cuatro salas de cada piso, por fila, desde la planta baja. days, floor e items usan el índice de cada sala. route y jobs solo sirven para partidas antiguas. Sin vinculación, el HTML usa la copia incluida al generarse.

## Siguiente ampliación de diseño

- En Nexo, el cierre de mes conecta el permiso de una carpeta de Finanzas con un informe que espera Gerencia. Alex puede resolverlo desde su PC tras confirmar el permiso con la jefatura.
- En Ruta Sur, un lector de Despacho deja de registrar paquetes. Alex lleva uno de repuesto desde Inventario, comprueba el enlace y decide si habilita un puesto temporal antes de que salga el camión.
- En Prisma, una sesión en vivo comienza en diez minutos. Una prueba local en Estudio y otra en Edición permiten distinguir un problema del equipo de una saturación del almacenamiento compartido.
- Para que el traslado tenga propósito, ofrecer dos tickets cercanos al recoger equipo, introducir atajos tras descubrir una zona y permitir cerrar remotamente las verificaciones. Evitar viajes de vuelta obligatorios durante un mismo encargo.
- Sustituir la nota basada en errores por una combinación de resolución definitiva (40 %), seguimiento con usuarios (25 %), continuidad del servicio (20 %) y documentación (15 %). Mostrar un ejemplo de cada categoría en la evaluación.
- Añadir bandas salariales por cargo para limitar el crecimiento indefinido. Contraponer un ascenso interno con tutoría y autonomía frente a un traslado con mejores ingresos y nuevas guardias.

## Galería en vivo

Abre Galeria.html en Edge o Chrome y selecciona Vincular assets. Elige la carpeta assets de este proyecto y concede lectura. Se consulta cada 2,5 segundos mientras la página está abierta. La autorización puede requerir reconexión al volver a abrirla. La copia incrustada funciona sin permisos y conserva la versión inicial.

Las hojas de personal usan el mismo nombre base que su SpriteFrames .tres y la cuadrícula actual de 32 × 48 con cuatro grupos de cuatro direcciones. Los archivos icono_ se muestran como iconos. suelos.png usa ocho rombos de 64 × 32. vista.png es una vista previa estática de la oficina original. Otros PNG, JPEG, SVG y WebP se agrupan como decoración. Se admiten WAV, MP3 y OGG según el navegador. La pestaña Oficina conserva la imagen del prototipo original. Consulta Empresas para ver las sedes de carrera. Los cambios de disposición de atlas o tiempos de animación requieren adaptar la plantilla.
