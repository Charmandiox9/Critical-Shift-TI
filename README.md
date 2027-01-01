# Critical Shift: TI

Simulador de soporte TI para Godot 4.4.1, en 2D, en 3D desde arriba o en primera persona. Alex recorre cuatro empresas, investiga incidencias y negocia su próximo contrato.

## Empezar

Importa `project.godot` y pulsa **F5**. Elige **Cómo se juega** para ver una guía ilustrada, **Nueva partida** o **Continuar**. Si ya existe una carrera, el juego pide confirmación antes de reemplazarla. Al cargar vuelves a la oficina de TI con tu investigación en curso.

Pulsa **Esc** para pausar, ajustar opciones o guardar y volver al menú. Si estás en la consola o en un diálogo, Esc cierra primero ese panel.

## Escritorio de Alex

Acércate al PC de TI y pulsa **E** o usa el botón **PC de Alex**. Pulsa **M** para ver el mapa con los nombres de las salas. Si el equipo que debes reparar está en el mismo lugar, **E** da prioridad al encargo marcado. El botón sigue abriendo el escritorio.

- **Tickets** muestra los encargos recibidos. Abre uno en cola o en pausa y pulsa **Atender ahora** para cambiar el objetivo. Conservas las preguntas, el diagnóstico, las pruebas y el borrador de consola de cada caso.
- **Correo** contiene el resumen de operaciones y las solicitudes de los usuarios. Puedes confirmar la recepción y abrir el ticket asociado. Las respuestas se guardan con la partida.
- Para casos remotos, pregunta en **Chat**, revisa **Registros** y elige una causa. Si dudas, ejecuta pruebas en **Consola**; cada una gasta 30 minutos de la jornada. Los comandos se simulan dentro del juego.
- **Manual** muestra los comandos disponibles y permite consultar las notas del caso remoto. Los atajos predeterminados son **F1** y **F2**.

Arrastra una ventana por su barra superior. Pulsa **−** para minimizarla, usa la barra de tareas para recuperarla o pulsa **×** para cerrarla. **Escritorio** minimiza todas las ventanas. **Esc** vuelve a la oficina.

## Jornada, llegadas y plazos

La jornada va de 8:00 a 18:00 y cada segundo real es un minuto en la oficina. Entera dura unos diez minutos, menos lo que gastes en pruebas, café y tareas. La luz y la ciudad cambian con la hora.

Cada día llegan cinco tickets: el primero a las 8:00 y el último antes de las 14:00. Se suman los arreglos provisionales que fallaron y lo que dejaste para mañana. Si no quedan solicitudes, abre Tickets y pulsa **Adelantar hasta el próximo ticket**.

| Urgencia | Plazo desde la llegada |
| --- | --- |
| Urgente | 2 horas |
| Alta | 4 horas |
| Normal | 6 horas, como tarde a las 18:00 |

El reloj sigue avanzando al investigar, conversar y cambiar de caso. Se detiene al pausar la partida o salir del juego. Un ticket vencido se puede resolver y resta 5 puntos al cerrarlo.

## Entre tickets

- **Ascensor.** Cada sede tiene de tres a cinco pisos. Si tu destino está en otro, la marca te lleva al ascensor. **M** muestra todos los pisos.
- **Tareas sin apuro.** Hay tres al día, en celeste en el mapa. Cada una suma 1 punto.
- **Café.** En la Cafetería puedes tomar uno (10 minutos) y las pruebas tardan 20 minutos en lugar de 30 durante dos horas. También puedes llevarle un vaso a alguien.
- **Compañeros.** Conversar y regalar café aumenta la confianza. Con suficiente confianza, una vez al día alguien descarta una causa falsa de tu caso.

## Decisiones

- **Probar o deducir.** Cada prueba gasta 30 minutos y cada hipótesis equivocada resta 5 puntos. Puedes diagnosticar solo con lo que te contaron.
- **Mochila.** Lleva hasta tres herramientas. Pulsa **1–7** para cambiarlas: en Soporte TI es gratis y desde otra sala te la traen por 10 minutos. Con la mochila llena, la nueva reemplaza a la que tienes en la mano.
- **Arreglo provisional.** Una vez por jornada, hasta el día 4, cierra un caso en 10 minutos sin diagnóstico ni herramienta. Resta 15 de satisfacción y 6 de cada 10 vuelven al día siguiente como ticket urgente, con la misma causa.

## Cierre de jornada

Cuando resuelvas todos los tickets, o desde las 18:00, usa **Cerrar jornada** en el PC de Alex. Lo normal que quede abierto pasa al día siguiente con su avance. Lo urgente y lo alto cuentan como sin atender. El día 5 no se puede dejar nada para después. Revisa los tiempos, la satisfacción por usuario y el aumento estimado. Al quinto día, abre **Correo** en el PC de Alex para comparar las condiciones, negociar el sueldo y firmar o rechazar cada oferta. [Cómo se calcula el desempeño](CARRERA.md#evaluación-y-movilidad).

## Configuración

- **General** permite elegir español o inglés. El manual y la consola usan los comandos del idioma elegido.
- **Audio** controla el volumen general, los efectos y el ambiente por separado. El botón de silencio de la partida usa la misma preferencia que el menú.
- **Gráficos** permite ajustar el límite de FPS, la sincronización vertical, el zoom y la animación ambiental.
- **Pantalla** usa la resolución del monitor en pantalla completa. En ventana puedes elegir entre cuatro tamaños que se ajustan al espacio disponible. Al aplicar, se muestra el tamaño real. Con F5, Godot muestra el juego dentro del editor y bloquea estos cambios: usa **Aplicar y abrir en su propia ventana**, o desmarca **Embed Game on Next Play** en la pestaña Game del editor.
- **Teclas** permite reasignar el movimiento, correr, interactuar, consultar el manual y las notas, y elegir las siete herramientas. Si eliges una tecla ocupada, las dos acciones intercambian sus teclas. Las flechas siguen disponibles para caminar.

**Aplicar y volver** guarda las preferencias en `user://settings.cfg`. **Cancelar** descarta los cambios. La partida se guarda por separado en `user://carrera_1.json`.

## Código

- `scripts/carrera.gd` contiene las reglas, la interfaz y el guardado. Trabaja con salas y casillas.
- `scripts/mundo_2d.gd`, `scripts/mundo_3d.gd` y `scripts/mundo_fp.gd` dibujan la misma sede en 2D, en 3D desde arriba y en primera persona (prototipo). Se elige en **Configuración → Gráficos → Vista**.
- `scripts/jornada.gd` reúne lo que Alex hace entre tickets: ascensor, café, tareas sin apuro y compañeros.
- `scripts/turno.gd` lleva la hora, las llegadas y los plazos. `scripts/informe.gd` evalúa la jornada.
- `scripts/decorado.gd` y `scripts/muebles_extra.gd` amueblan las vistas 3D. `scripts/vida.gd` mueve al personal y `scripts/ciudad.gd` arma la ciudad que se ve por las ventanas.
- `scripts/plano.gd` calcula los pisos de cada sede a partir de `assets/oficina/sedes.gd`, sin dibujar nada.
- `scripts/mundo_2d.gd` dibuja la sede y mueve a Alex. Para probar otro mundo, crea un nodo con las mismas funciones públicas y ponlo como `Mundo` en `scenes/carrera.tscn`.

## Pruebas

`GODOT=/ruta/godot_console.exe bash pruebas/correr.sh` juega en Git Bash los 100 casos con todas sus causas y comprueba las reglas. Usa carpetas de datos aparte, sin tocar tu partida.

## Escenas y guías

- [Carrera de Alex](CARRERA.md) explica el recorrido, los controles predeterminados y la progresión.
- [Misiones](MISIONES.md) detalla los casos de soporte.
- F6 ejecuta directamente la escena abierta. Usa `scenes/carrera.tscn` para la carrera o `scenes/main.tscn` para la demostración original de tres tickets.
