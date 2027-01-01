# Critical Shift: TI · Oficina isométrica

Abre scenes/oficina_iso.tscn y pulsa F6 en Godot 4.4.1. F5 abre el menú principal de la carrera. WASD o flechas siguen los ejes diagonales. Mantén E para mostrar la interacción y T para teclear. Las teclas reproducen animaciones de muestra. El mapa se construye al ejecutar la escena.

## Recursos de assets/oficina

- suelos.tres es el TileSet de rombos de 64 × 32. Las ocho variantes, de izquierda a derecha y de arriba abajo, son alfombra, madera, baldosa, tecnica, pasillo, salvia, sala, gerencia.
- Los 22 muebles y módulos de pared usan PNG de 128 × 128 con apoyo en (64, 96). Para un Sprite2D centrado usa offset (0, -32). El orden visual depende de la Y del pie.
- Cada personaje tiene un SpriteFrames .tres y un PNG de 256 × 768. Cada celda mide 32 × 48 y el pie está en (16, 44). Usa offset (0, -20). Las filas agrupan reposo, caminar, usar y teclear. Cada grupo sigue sureste, suroeste, noreste y noroeste. Las animaciones de cuatro cuadros dejan cuatro celdas libres. Ejemplo de nombre en Godot: caminar_suroeste.
- Los iconos de 32 × 32 se reconocen por el prefijo icono_. Los sonidos WAV son abrir, cerrar, aviso, paso, tecla e inicio. La escena demuestra abrir.
- Los nombres y diseños del elenco son provisionales. Alex trabaja en TI, Inés en recepción, Luis en finanzas, Sol en diseño, Omar en operaciones, Eva en gerencia, Luz en sistemas, Nico en ventas y Ana en recursos humanos.
- MAPA, MUEBLES y PUESTOS en scripts/oficina_iso.gd definen el montaje. Las colisiones son aproximadas. La vista PNG ilustra la distribución con paredes interiores atenuadas.

## Alcance

Esta muestra cubre la oficina de TI con banco, recepción, puestos, reuniones, gerencia y servidores. La bodega y el rack se representan mediante mobiliario. Quedan para producción las variantes de equipo averiado, las acciones específicas de cada ticket, el arte de menús, música y las zonas adicionales de campaña.

## Colecciones por sede

![Colecciones de las cuatro empresas](Colecciones.png)

Las filas corresponden a Nexo Norte, Ruta Sur, Prisma Digital y Nodo Austral. Cada PNG de assets/oficina tiene 128 × 128 píxeles con apoyo en (64, 96). La lámina es una referencia estática. El catálogo de Decoración en Galeria.html permite filtrar y descargar los archivos individuales.

### Nexo Norte

- Escritorio de roble — nexo_mesa.png
- Mostrador de bienvenida — nexo_recepcion.png
- Jardinera de interior — nexo_jardin.png
- Biblioteca de carpetas — nexo_biblio.png
- Butaca de espera — nexo_butaca.png
- Barra de café — nexo_cafe.png
- Dispensador de turnos — nexo_turnos.png
- Centro de impresión — nexo_copias.png

### Ruta Sur

- Palé flejado — ruta_palet.png
- Cinta transportadora — ruta_cinta.png
- Estantería industrial — ruta_estante.png
- Carro de reparto — ruta_carro.png
- Báscula de carga — ruta_bascula.png
- Consola de despacho — ruta_control.png
- Barrera de andén — ruta_barrera.png
- Panel de rutas — ruta_mapa.png

### Prisma Digital

- Consola de edición — prisma_mesa.png
- Cámara de estudio — prisma_camara.png
- Foco con difusor — prisma_foco.png
- Monitor de audio — prisma_altavoz.png
- Mesa de mezclas — prisma_mezcla.png
- Rótulo de neón — prisma_neon.png
- Sofá modular — prisma_sofa.png
- Panel acústico — prisma_panel.png

### Nodo Austral

- Rack de cómputo — nodo_rack.png
- Distribuidor de fibra — nodo_fibra.png
- Cabina de discos — nodo_disco.png
- Centro de monitoreo — nodo_noc.png
- Banco de baterías — nodo_ups.png
- Climatizador de precisión — nodo_aire.png
- Baliza de estado — nodo_baliza.png
- Mapa de enlaces — nodo_red.png

Los índices 0 a 21 en items identifican los objetos comunes. Del 22 al 29 seleccionan las ocho entradas de exclusive de la empresa en assets/oficina/sedes.gd. Mantén el orden del catálogo común y de cada lista local. Los planos de Empresas y la escena de carrera utilizan esos mismos índices. Los objetos conservan sus colisiones y utilizan un ciclo ambiental cuando disponen de una hoja animada.

## Equipos animados

En Galeria.html abre Decoración y activa Solo animados. En Empresas el movimiento se reproduce sobre las áreas desbloqueadas. Puedes cambiar la velocidad o pausar. La pestaña Oficina mantiene la lámina de referencia del prototipo.

Hay 33 hojas en assets/oficina/movimiento. Cada archivo tiene el nombre de la pieza original y contiene 24 cuadros de 128 × 128 en una fila de 3072 × 128. Cada ciclo dura dos, tres o cuatro segundos según su velocidad de 12, 8 o 6 fps. Equipos.gif muestra ocho ejemplos.

En scripts/equipo.gd, RATES determina los nombres y las velocidades. El sprite usa un desfase por ubicación, conserva el apoyo y recurre al PNG estático si falta la hoja. Los ciclos representan actividad ambiental y funcionan independientemente del estado de los tickets. Las escenas carrera y oficina_iso comparten este componente. Para añadir un ciclo nuevo, registra también su velocidad en speeds en la galería. Al vincular assets, las hojas existentes se recargan al cambiarlas.
