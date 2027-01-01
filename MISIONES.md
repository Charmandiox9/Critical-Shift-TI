# Misiones de Critical Shift TI

Cada ciclo dura cinco días. El turno sortea tres casos de cinco, en salas diferentes y con al menos un acceso del día. Se mezclan también los casos del primer turno. La partida conserva la selección hasta el cierre. Cada caso sortea su causa al activarse y guarda la sospecha, las preguntas y los resultados. Los encargos de consola suman 5–7, 9, 13 o 15 según la empresa. La galería hace un sorteo independiente para previsualizar los casos.

## Cómo jugar

Abre scenes/carrera.tscn con F6. Cada turno nuevo combina al menos un encargo remoto y uno presencial. El anillo dorado del minimapa indica adónde ir y la alerta roja señala el equipo afectado.

- **Remoto**. Ve a la estación principal de Soporte TI y pulsa E. Habla por chat, revisa los registros y, si dudas, ejecuta comandos antes de elegir una causa y una reparación. F1 abre el manual antes de intervenir.
- **Presencial**. Sigue la E hasta el compañero, pregunta qué observó y ve al equipo. Pulsa E para probar o diagnosticar. Tras identificar la causa, selecciona una herramienta con 1–7 o utiliza la consola local pulsando E. Escape cierra un diálogo.
- **Evaluación**. Preguntar es gratis. Cada prueba gasta 30 segundos del plazo. Cada hipótesis equivocada, cada solución equivocada y cada ticket cerrado fuera de plazo restan cinco puntos por separado. Puedes cambiar de caso en Tickets con **Atender ahora**. Los plazos de los casos pendientes siguen corriendo. Al cerrar todos los casos vuelve al centro de TI para cerrar el turno.

El guardado conserva el sorteo y la etapa alcanzada. Al volver a cargar, Alex aparece en TI. Los turnos guardados antes del cambio conservan los encargos asignados y pueden tener una sola modalidad.

## Investigación remota

Los 45 casos remotos admiten tres causas cada uno. Son 135 variantes atendidas desde el PC de Alex. La causa y la sospecha se sortean al activar el caso. El índice de sospechas erróneas coincide con el de las visitas presenciales.

1. Pregunta por el síntoma, la hora o la sospecha del usuario. Puedes volver al chat desde el escritorio.
2. Compara la cronología con el registro. Un aviso seguido de una recuperación puede ser ajeno al incidente.
3. Las consultas son opcionales y gastan 30 segundos cada una. Cada informe conserva los resultados anteriores. Una hipótesis errónea descuenta cinco puntos.
4. Confirma el diagnóstico y elige una corrección. Una reparación equivocada descuenta cinco puntos. El usuario confirma por chat si se resolvió.
5. Escape conserva el avance. Consulta F1 y F2 fuera de la sesión. Una partida anterior sin causa remota guardada conserva el turno y comienza el caso activo por el chat.

Las filas remotas indican causa, comando de comprobación y acción correctiva. Los comandos son ficticios.

## Investigación presencial

Cada uno de los 55 casos presenciales tiene dos o tres causas posibles. Hay 138 combinaciones de caso y causa. Al cargar una partida anterior se mantiene la cola y se reinicia la investigación presencial que no tuviera una causa guardada.

1. Habla con el empleado. Puedes preguntar por lo observado, el contexto y la sospecha. La observación es fiable. El contexto puede ser coincidencia. La sospecha es una opinión y puede equivocarse.
2. Pulsa E al lado del equipo. Puedes diagnosticar con la observación o gastar 30 segundos por prueba. También puedes dejar un arreglo provisional una vez por jornada, hasta el día 4.
3. Elige el diagnóstico. Una hipótesis errónea descuenta cinco puntos. F2 abre las notas fuera de los diálogos.
4. Intervén con la herramienta o el comando local. Si no llevas la herramienta, pídela por 10 segundos o cámbiala gratis en Soporte TI. Las acciones incorrectas siguen costando cinco puntos.

La probabilidad de recibir una sospecha incorrecta es del 35 % en Nexo Norte, 45 % en Ruta Sur, 55 % en Prisma Digital y 60 % en Nodo Austral. Estos valores son ajustes iniciales de dificultad.

## Catálogo con soluciones

Los números corresponden al índice de CASES en scripts/misiones.gd más uno. Los índices de objetos se cuentan desde uno dentro de cada sala. Los comandos funcionan dentro del simulador.


## Nexo Norte

### Día 1

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 1 | Presencial | Recepción | 1 | No puedo seleccionar las visitas en el mostrador. | Fallo del mouse → mouse<br>Teclado defectuoso → teclado |
| 2 | Presencial | Atención | 1 | El formulario se cierra antes de terminar el registro. | Fallo del mouse → mouse<br>Teclado defectuoso → teclado |
| 3 | Remoto | Finanzas | 1 | Al completar la nómina, cada movimiento del puntero da un salto. | Perfil de entrada alterado → perfil leer → Restaurar las preferencias del usuario<br>Eventos de entrada duplicados → entrada contar → Reiniciar el filtro de entrada<br>Sesión con retraso → sesion tiempo → Reconectar la sesión de escritorio |
| 4 | Remoto | Soporte TI | 1 | En el puesto de apoyo las letras aparecen repetidas o tarde. | Perfil de entrada alterado → perfil leer → Restaurar las preferencias del usuario<br>Eventos de entrada duplicados → entrada contar → Reiniciar el filtro de entrada<br>Sesión con retraso → sesion tiempo → Reconectar la sesión de escritorio |
| 5 | Presencial | Atención | 3 | No logro confirmar el turno en la pantalla. | Fallo del mouse → mouse<br>Teclado defectuoso → teclado |

### Día 2

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 6 | Presencial | Ventas | 1 | El puesto falla cuando ajusto el monitor para una venta. | Fijación floja → destornillador<br>Conector roto → cable |
| 7 | Presencial | Finanzas | 1 | No puedo terminar de introducir el asiento contable. | Conector roto → cable<br>Teclado defectuoso → teclado |
| 8 | Remoto | Recepción | 1 | El bloque numérico responde mal al registrar visitas. | Perfil de entrada alterado → perfil leer → Restaurar las preferencias del usuario<br>Eventos de entrada duplicados → entrada contar → Reiniciar el filtro de entrada<br>Sesión con retraso → sesion tiempo → Reconectar la sesión de escritorio |
| 9 | Remoto | Atención | 1 | El desplazamiento de la lista de turnos es irregular. | Perfil de entrada alterado → perfil leer → Restaurar las preferencias del usuario<br>Eventos de entrada duplicados → entrada contar → Reiniciar el filtro de entrada<br>Sesión con retraso → sesion tiempo → Reconectar la sesión de escritorio |
| 10 | Presencial | Reuniones | 1 | La presentación falla al mover la pantalla de la sala. | Fijación floja → destornillador<br>Conector roto → cable |

### Día 3

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 11 | Presencial | Gerencia | 1 | La conexión del despacho se corta durante las llamadas. | Conector roto → cable<br>Falla interna del tramo → probador |
| 12 | Presencial | Ventas | 1 | No puedo confirmar la cotización de este cliente. | Fallo del mouse → mouse<br>Teclado defectuoso → teclado |
| 13 | Presencial | Finanzas | 3 | La copiadora desaparece de la red cada pocos minutos. | Conector roto → cable<br>Falla interna del tramo → probador |
| 14 | Presencial | Recepción | 3 | El dispensador falla al tocar el panel. | Fijación floja → destornillador<br>Conector roto → cable |
| 15 | Remoto | Atención | 1 | El puesto pierde acceso al sistema de atención. | Puerto suspendido → red estado → Reactivar el puerto virtual<br>Pérdida de paquetes → enlace errores → Usar el enlace alternativo<br>Resolución de nombres fallida → dns comprobar → Renovar el registro de nombres |

### Día 4

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 16 | Presencial | Bodega | 2 | El portátil nuevo no termina de entrar al sistema. | Imagen de arranque dañada → USB<br>Conector roto → cable<br>Falla interna del tramo → probador |
| 17 | Remoto | Ventas | 1 | El portal de ventas dejó de responder. | Puerto suspendido → red estado → Reactivar el puerto virtual<br>Pérdida de paquetes → enlace errores → Usar el enlace alternativo<br>Resolución de nombres fallida → dns comprobar → Renovar el registro de nombres |
| 18 | Remoto | Finanzas | 3 | Las facturas no salen por la impresora de Finanzas. | Trabajo de impresión bloqueado → cola listar → Reprocesar el primer trabajo<br>Destino de impresión incorrecto → impresora destino → Reasignar la impresora de la sala<br>Servicio de impresión detenido → impresora estado → Reanudar el servicio de impresión |
| 19 | Presencial | Recepción | 1 | No consigo abrir las fichas de los visitantes. | Fallo del mouse → mouse<br>Teclado defectuoso → teclado |
| 20 | Presencial | Gerencia | 1 | El despacho pierde conexión durante el cierre. | Conector roto → cable<br>Falla interna del tramo → probador |

### Día 5

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 21 | Remoto | Archivo | 4 | Las copias del archivo no llegan a la bandeja. | Trabajo de impresión bloqueado → cola listar → Reprocesar el primer trabajo<br>Destino de impresión incorrecto → impresora destino → Reasignar la impresora de la sala<br>Servicio de impresión detenido → impresora estado → Reanudar el servicio de impresión |
| 22 | Presencial | Archivo | 4 | La impresora de archivo se desconecta a mitad del lote. | Conector roto → cable<br>Falla interna del tramo → probador |
| 23 | Remoto | Finanzas | 3 | El balance anual no sale en la impresora habitual. | Trabajo de impresión bloqueado → cola listar → Reprocesar el primer trabajo<br>Destino de impresión incorrecto → impresora destino → Reasignar la impresora de la sala<br>Servicio de impresión detenido → impresora estado → Reanudar el servicio de impresión |
| 24 | Presencial | Ventas | 1 | Después de la actualización el equipo no está listo para trabajar. | Imagen de arranque dañada → USB<br>Conector roto → cable<br>Falla interna del tramo → probador |
| 25 | Presencial | Gerencia | 1 | No consigo completar el cierre mensual. | Procedimiento desactualizado → manual<br>Teclado defectuoso → teclado<br>Fallo del mouse → mouse |

## Ruta Sur

### Día 1

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 26 | Remoto | Despacho | 1 | La cinta no procesa el siguiente despacho. | Ruta sin validar → ruta validar → Actualizar la tabla de destinos<br>Catálogo desactualizado → lector version → Sincronizar el catálogo del lector<br>Cola de despacho detenida → lote estado → Reanudar el lote de despacho |
| 27 | Remoto | Control | 1 | Las etiquetas de control no aparecen en la bandeja. | Trabajo de impresión bloqueado → cola listar → Reprocesar el primer trabajo<br>Destino de impresión incorrecto → impresora destino → Reasignar la impresora de la sala<br>Servicio de impresión detenido → impresora estado → Reanudar el servicio de impresión |
| 28 | Presencial | Recepción | 1 | La pantalla no me deja registrar al transportista. | Fallo del mouse → mouse<br>Teclado defectuoso → teclado |
| 29 | Presencial | Despacho | 3 | La cinta rechaza el manifiesto del siguiente envío. | Catálogo del lector atrasado → lector sincronizar<br>Ruta de despacho inválida → ruta validar<br>Enlace inactivo → red estado |
| 30 | Presencial | Soporte TI | 1 | No puedo marcar los paquetes que ya revisé. | Fallo del mouse → mouse<br>Teclado defectuoso → teclado |

### Día 2

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 31 | Presencial | Andenes | 1 | El sensor deja de registrar cuando vibra la cinta. | Fijación floja → destornillador<br>Conector roto → cable |
| 32 | Remoto | Flota | 4 | No se confirma la asignación del camión de reemplazo. | Ruta sin validar → ruta validar → Actualizar la tabla de destinos<br>Catálogo desactualizado → lector version → Sincronizar el catálogo del lector<br>Cola de despacho detenida → lote estado → Reanudar el lote de despacho |
| 33 | Presencial | Bodega | 1 | El terminal del estante pierde conexión. | Conector roto → cable<br>Falla interna del tramo → probador |
| 34 | Remoto | Control | 2 | El panel de rutas dejó de recibir datos. | Puerto suspendido → red estado → Reactivar el puerto virtual<br>Pérdida de paquetes → enlace errores → Usar el enlace alternativo<br>Resolución de nombres fallida → dns comprobar → Renovar el registro de nombres |
| 35 | Presencial | Despacho | 2 | La lectura de la báscula falla al mover el visor. | Fijación floja → destornillador<br>Conector roto → cable |

### Día 3

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 36 | Presencial | Aduana | 1 | Aduana no acepta el código del envío nuevo. | Catálogo del lector atrasado → lector sincronizar<br>Ruta de despacho inválida → ruta validar<br>Enlace inactivo → red estado |
| 37 | Remoto | Operaciones | 2 | Los despachos de la tarde no avanzan. | Ruta sin validar → ruta validar → Actualizar la tabla de destinos<br>Catálogo desactualizado → lector version → Sincronizar el catálogo del lector<br>Cola de despacho detenida → lote estado → Reanudar el lote de despacho |
| 38 | Presencial | Andenes | 1 | La cinta pierde datos al leer los códigos. | Conector roto → cable<br>Falla interna del tramo → probador |
| 39 | Remoto | Despacho | 3 | El terminal de carga perdió acceso al servicio. | Puerto suspendido → red estado → Reactivar el puerto virtual<br>Pérdida de paquetes → enlace errores → Usar el enlace alternativo<br>Resolución de nombres fallida → dns comprobar → Renovar el registro de nombres |
| 40 | Presencial | Flota | 1 | El escáner falla al desplazar el carro. | Fijación floja → destornillador<br>Conector roto → cable |

### Día 4

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 41 | Presencial | Inventario | 2 | El último lote no aparece en el inventario. | Catálogo del lector atrasado → lector sincronizar<br>Ruta de despacho inválida → ruta validar<br>Enlace inactivo → red estado |
| 42 | Remoto | Redes | 1 | Los andenes ya no reciben las asignaciones. | Puerto suspendido → red estado → Reactivar el puerto virtual<br>Pérdida de paquetes → enlace errores → Usar el enlace alternativo<br>Resolución de nombres fallida → dns comprobar → Renovar el registro de nombres |
| 43 | Remoto | Aduana | 3 | No se imprimen las etiquetas de aduana. | Trabajo de impresión bloqueado → cola listar → Reprocesar el primer trabajo<br>Destino de impresión incorrecto → impresora destino → Reasignar la impresora de la sala<br>Servicio de impresión detenido → impresora estado → Reanudar el servicio de impresión |
| 44 | Presencial | Despacho | 1 | La cinta de salida pierde la señal por momentos. | Conector roto → cable<br>Falla interna del tramo → probador |
| 45 | Presencial | Operaciones | 1 | El puesto central se desconecta durante el turno. | Conector roto → cable<br>Falla interna del tramo → probador |

### Día 5

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 46 | Remoto | Servidores | 1 | Después del reinicio los envíos siguen pendientes. | Ruta sin validar → ruta validar → Actualizar la tabla de destinos<br>Catálogo desactualizado → lector version → Sincronizar el catálogo del lector<br>Cola de despacho detenida → lote estado → Reanudar el lote de despacho |
| 47 | Remoto | Inventario | 5 | Los remitos del turno no salen de la impresora. | Trabajo de impresión bloqueado → cola listar → Reprocesar el primer trabajo<br>Destino de impresión incorrecto → impresora destino → Reasignar la impresora de la sala<br>Servicio de impresión detenido → impresora estado → Reanudar el servicio de impresión |
| 48 | Presencial | Andenes | 2 | La barrera deja de responder al panel. | Conector roto → cable<br>Falla interna del tramo → probador |
| 49 | Presencial | Despacho | 1 | No podemos reanudar el despacho del lote nuevo. | Catálogo del lector atrasado → lector sincronizar<br>Ruta de despacho inválida → ruta validar<br>Enlace inactivo → red estado |
| 50 | Presencial | Redes | 2 | El terminal de gestión no llega al panel de control. | Imagen de arranque dañada → USB<br>Conector roto → cable<br>Falla interna del tramo → probador |

## Prisma Digital

### Día 1

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 51 | Remoto | Producción | 1 | La producción recibe una señal irregular. | Retardo de imagen → video latencia → Ajustar el búfer de vídeo<br>Desfase de audio → audio reloj → Unificar la referencia de audio<br>Salida de emisión inestable → flujo validar → Conmutar a la salida de reserva |
| 52 | Remoto | Estudio | 1 | La toma de estudio no coincide con el retorno. | Retardo de imagen → video latencia → Ajustar el búfer de vídeo<br>Desfase de audio → audio reloj → Unificar la referencia de audio<br>Salida de emisión inestable → flujo validar → Conmutar a la salida de reserva |
| 53 | Presencial | Producción | 2 | El ensayo se ve y se oye a destiempo. | Retardo de vídeo → video latencia<br>Relojes de audio desalineados → audio reloj<br>Salida de emisión interrumpida → flujo validar |
| 54 | Presencial | Soporte TI | 1 | El editor de respaldo no permite seleccionar fragmentos. | Fallo del mouse → mouse<br>Teclado defectuoso → teclado |
| 55 | Presencial | Recepción | 3 | Al ajustar el trípode se interrumpe la prueba de iluminación. | Fijación floja → destornillador<br>Conector roto → cable |

### Día 2

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 56 | Presencial | Cabina | 1 | La grabación de cabina no coincide con el retorno. | Retardo de vídeo → video latencia<br>Relojes de audio desalineados → audio reloj<br>Salida de emisión interrumpida → flujo validar |
| 57 | Remoto | Edición | 1 | La exportación del tráiler no termina. | Exportación duplicada → render cola → Consolidar los trabajos repetidos<br>Motor de render en pausa → render motor → Reanudar el motor de render<br>Cuota de salida agotada → volumen uso → Asignar espacio temporal de exportación |
| 58 | Presencial | Producción | 1 | La previsualización se entrecorta al cambiar de plano. | Retardo de vídeo → video latencia<br>Relojes de audio desalineados → audio reloj<br>Salida de emisión interrumpida → flujo validar |
| 59 | Remoto | Estudio | 2 | El ensayo de emisión se ve entrecortado. | Retardo de imagen → video latencia → Ajustar el búfer de vídeo<br>Desfase de audio → audio reloj → Unificar la referencia de audio<br>Salida de emisión inestable → flujo validar → Conmutar a la salida de reserva |
| 60 | Remoto | Reuniones | 1 | No hay acceso a la videollamada de revisión. | Puerto suspendido → red estado → Reactivar el puerto virtual<br>Pérdida de paquetes → enlace errores → Usar el enlace alternativo<br>Resolución de nombres fallida → dns comprobar → Renovar el registro de nombres |

### Día 3

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 61 | Presencial | Laboratorio | 2 | Hay un desfase en la grabación de prueba. | Retardo de vídeo → video latencia<br>Relojes de audio desalineados → audio reloj<br>Salida de emisión interrumpida → flujo validar |
| 62 | Remoto | Operaciones | 1 | La exportación nocturna sigue pendiente. | Exportación duplicada → render cola → Consolidar los trabajos repetidos<br>Motor de render en pausa → render motor → Reanudar el motor de render<br>Cuota de salida agotada → volumen uso → Asignar espacio temporal de exportación |
| 63 | Remoto | Edición | 2 | El retorno de montaje no coincide con el original. | Retardo de imagen → video latencia → Ajustar el búfer de vídeo<br>Desfase de audio → audio reloj → Unificar la referencia de audio<br>Salida de emisión inestable → flujo validar → Conmutar a la salida de reserva |
| 64 | Presencial | Bodega | 3 | Cuando movemos el banco perdemos la lectura de prueba. | Conector roto → cable<br>Fijación floja → destornillador |
| 65 | Presencial | Estudio | 1 | La cámara falla al cambiar su posición. | Conector roto → cable<br>Fijación floja → destornillador |

### Día 4

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 66 | Remoto | Redes | 1 | El puesto de producción perdió conexión. | Puerto suspendido → red estado → Reactivar el puerto virtual<br>Pérdida de paquetes → enlace errores → Usar el enlace alternativo<br>Resolución de nombres fallida → dns comprobar → Renovar el registro de nombres |
| 67 | Presencial | Color | 1 | La referencia de color no coincide con la señal en vivo. | Retardo de vídeo → video latencia<br>Relojes de audio desalineados → audio reloj<br>Salida de emisión interrumpida → flujo validar |
| 68 | Presencial | Cabina | 3 | La sesión de cabina pierde sincronía durante las tomas. | Retardo de vídeo → video latencia<br>Relojes de audio desalineados → audio reloj<br>Salida de emisión interrumpida → flujo validar |
| 69 | Remoto | Producción | 1 | El corte final no llega a la carpeta de entrega. | Exportación duplicada → render cola → Consolidar los trabajos repetidos<br>Motor de render en pausa → render motor → Reanudar el motor de render<br>Cuota de salida agotada → volumen uso → Asignar espacio temporal de exportación |
| 70 | Remoto | Operaciones | 1 | La señal del ensayo general se interrumpe. | Retardo de imagen → video latencia → Ajustar el búfer de vídeo<br>Desfase de audio → audio reloj → Unificar la referencia de audio<br>Salida de emisión inestable → flujo validar → Conmutar a la salida de reserva |

### Día 5

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 71 | Remoto | Servidores | 1 | No se completa la entrega del montaje al servidor. | Exportación duplicada → render cola → Consolidar los trabajos repetidos<br>Motor de render en pausa → render motor → Reanudar el motor de render<br>Cuota de salida agotada → volumen uso → Asignar espacio temporal de exportación |
| 72 | Presencial | Streaming | 2 | El público reporta cortes en la cámara principal. | Retardo de vídeo → video latencia<br>Relojes de audio desalineados → audio reloj<br>Salida de emisión interrumpida → flujo validar |
| 73 | Presencial | Streaming | 1 | La entrevista en vivo suena fuera de tiempo. | Retardo de vídeo → video latencia<br>Relojes de audio desalineados → audio reloj<br>Salida de emisión interrumpida → flujo validar |
| 74 | Presencial | Laboratorio | 3 | La señal de la cámara de pruebas llega irregular. | Retardo de vídeo → video latencia<br>Relojes de audio desalineados → audio reloj<br>Salida de emisión interrumpida → flujo validar |
| 75 | Remoto | Edición | 2 | Los créditos finales siguen sin exportarse. | Exportación duplicada → render cola → Consolidar los trabajos repetidos<br>Motor de render en pausa → render motor → Reanudar el motor de render<br>Cuota de salida agotada → volumen uso → Asignar espacio temporal de exportación |

## Nodo Austral

### Día 1

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 76 | Remoto | Nodos | 1 | El nodo principal tarda en responder. | Nodo saturado → nodo carga → Redistribuir la carga del nodo<br>Clúster degradado → cluster salud → Reincorporar el nodo de reserva<br>Pérdida de paquetes → enlace errores → Usar el enlace alternativo |
| 77 | Presencial | Monitoreo | 1 | El tablero de monitoreo ha dejado de actualizarse. | Enlace inactivo → red estado<br>Pérdidas en el enlace → enlace errores<br>Fallo de resolución de nombres → dns comprobar |
| 78 | Remoto | Soporte TI | 1 | El panel de TI no abre los servicios internos. | Puerto suspendido → red estado → Reactivar el puerto virtual<br>Pérdida de paquetes → enlace errores → Usar el enlace alternativo<br>Resolución de nombres fallida → dns comprobar → Renovar el registro de nombres |
| 79 | Remoto | Nodos | 3 | El nodo auxiliar se ralentiza al iniciar el turno. | Nodo saturado → nodo carga → Redistribuir la carga del nodo<br>Clúster degradado → cluster salud → Reincorporar el nodo de reserva<br>Pérdida de paquetes → enlace errores → Usar el enlace alternativo |
| 80 | Presencial | Monitoreo | 2 | El panel secundario pierde las métricas a ratos. | Enlace inactivo → red estado<br>Pérdidas en el enlace → enlace errores<br>Fallo de resolución de nombres → dns comprobar |

### Día 2

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 81 | Remoto | Almacenaje | 1 | No veo la copia nueva en el primer volumen. | Volumen casi lleno → volumen uso → Ampliar la reserva de almacenamiento<br>Réplica atrasada → replica estado → Reanudar la sincronización de la réplica<br>Índice de almacenamiento atrasado → indice estado → Actualizar el índice pendiente |
| 82 | Presencial | Cableado | 1 | Los informes del distribuidor llegan incompletos. | Enlace inactivo → red estado<br>Pérdidas en el enlace → enlace errores<br>Fallo de resolución de nombres → dns comprobar |
| 83 | Presencial | Enlaces | 2 | El enlace secundario no entrega los datos esperados. | Enlace inactivo → red estado<br>Pérdidas en el enlace → enlace errores<br>Fallo de resolución de nombres → dns comprobar |
| 84 | Remoto | Nodos | 1 | La indexación tarda el doble de lo habitual. | Nodo saturado → nodo carga → Redistribuir la carga del nodo<br>Clúster degradado → cluster salud → Reincorporar el nodo de reserva<br>Pérdida de paquetes → enlace errores → Usar el enlace alternativo |
| 85 | Remoto | Almacenaje | 2 | La segunda cabina no muestra el lote más reciente. | Volumen casi lleno → volumen uso → Ampliar la reserva de almacenamiento<br>Réplica atrasada → replica estado → Reanudar la sincronización de la réplica<br>Índice de almacenamiento atrasado → indice estado → Actualizar el índice pendiente |

### Día 3

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 86 | Presencial | Fibra | 1 | El canal de fibra pierde telemetría. | Enlace inactivo → red estado<br>Pérdidas en el enlace → enlace errores<br>Fallo de resolución de nombres → dns comprobar |
| 87 | Presencial | Redes | 2 | El núcleo de red no entrega las estadísticas. | Enlace inactivo → red estado<br>Pérdidas en el enlace → enlace errores<br>Fallo de resolución de nombres → dns comprobar |
| 88 | Remoto | DNS | 1 | Los servicios internos no responden por su nombre. | Puerto suspendido → red estado → Reactivar el puerto virtual<br>Pérdida de paquetes → enlace errores → Usar el enlace alternativo<br>Resolución de nombres fallida → dns comprobar → Renovar el registro de nombres |
| 89 | Presencial | Fibra | 2 | El circuito redundante no muestra los cambios del turno. | Enlace inactivo → red estado<br>Pérdidas en el enlace → enlace errores<br>Fallo de resolución de nombres → dns comprobar |
| 90 | Remoto | Almacenaje | 3 | Faltan archivos después de la migración. | Volumen casi lleno → volumen uso → Ampliar la reserva de almacenamiento<br>Réplica atrasada → replica estado → Reanudar la sincronización de la réplica<br>Índice de almacenamiento atrasado → indice estado → Actualizar el índice pendiente |

### Día 4

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 91 | Remoto | Réplicas | 1 | La copia secundaria no muestra los últimos cambios. | Volumen casi lleno → volumen uso → Ampliar la reserva de almacenamiento<br>Réplica atrasada → replica estado → Reanudar la sincronización de la réplica<br>Índice de almacenamiento atrasado → indice estado → Actualizar el índice pendiente |
| 92 | Presencial | Respaldos | 1 | La última copia no está disponible para restaurar. | Respaldo incompleto → respaldo verificar<br>Volumen sin espacio → volumen uso<br>Réplica atrasada → replica estado |
| 93 | Remoto | SAN | 1 | No aparece el último lote de la SAN. | Volumen casi lleno → volumen uso → Ampliar la reserva de almacenamiento<br>Réplica atrasada → replica estado → Reanudar la sincronización de la réplica<br>Índice de almacenamiento atrasado → indice estado → Actualizar el índice pendiente |
| 94 | Presencial | Balanceo | 2 | El balanceador deja de publicar métricas. | Enlace inactivo → red estado<br>Pérdidas en el enlace → enlace errores<br>Fallo de resolución de nombres → dns comprobar |
| 95 | Remoto | DNS | 2 | El panel perdió acceso después del cambio de nombres. | Puerto suspendido → red estado → Reactivar el puerto virtual<br>Pérdida de paquetes → enlace errores → Usar el enlace alternativo<br>Resolución de nombres fallida → dns comprobar → Renovar el registro de nombres |

### Día 5

| Caso | Modalidad | Sala | Objeto | Síntoma | Solución |
|---|---|---|---:|---|---|
| 96 | Presencial | Servidores | 1 | El servicio de producción tarda demasiado en responder. | Nodo saturado → nodo carga<br>Clúster degradado → cluster salud<br>Pérdidas en el enlace → enlace errores |
| 97 | Remoto | Clúster | 1 | El servicio responde de forma irregular tras el mantenimiento. | Nodo saturado → nodo carga → Redistribuir la carga del nodo<br>Clúster degradado → cluster salud → Reincorporar el nodo de reserva<br>Pérdida de paquetes → enlace errores → Usar el enlace alternativo |
| 98 | Presencial | Contingencia | 1 | El simulacro de recuperación no encuentra el último lote. | Respaldo incompleto → respaldo verificar<br>Volumen sin espacio → volumen uso<br>Réplica atrasada → replica estado |
| 99 | Remoto | Réplicas | 3 | El nodo remoto no muestra los datos nuevos. | Volumen casi lleno → volumen uso → Ampliar la reserva de almacenamiento<br>Réplica atrasada → replica estado → Reanudar la sincronización de la réplica<br>Índice de almacenamiento atrasado → indice estado → Actualizar el índice pendiente |
| 100 | Remoto | SAN | 2 | Faltan entregas en el volumen de cierre. | Volumen casi lleno → volumen uso → Ampliar la reserva de almacenamiento<br>Réplica atrasada → replica estado → Reanudar la sincronización de la réplica<br>Índice de almacenamiento atrasado → indice estado → Actualizar el índice pendiente |

