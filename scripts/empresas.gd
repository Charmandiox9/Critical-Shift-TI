extends RefCounted

const COMMANDS = [
  [
    "red estado",
    "Comprueba si el enlace está activo.",
    "Enlace activo · 1 Gb/s"
  ],
  [
    "cola listar",
    "Consulta los trabajos de impresión pendientes.",
    "Cola sincronizada · sin pendientes"
  ],
  [
    "ruta validar",
    "Valida la ruta de los despachos.",
    "Ruta al centro de distribución disponible"
  ],
  [
    "lector sincronizar",
    "Sincroniza el lector con inventario.",
    "Catálogo actualizado"
  ],
  [
    "video latencia",
    "Mide el retardo de la señal de video.",
    "Retardo estable · 18 ms"
  ],
  [
    "audio reloj",
    "Comprueba la sincronía del audio.",
    "Reloj sincronizado · 48 kHz"
  ],
  [
    "render cola",
    "Revisa las tareas pendientes de renderizado.",
    "Dos trabajos en proceso"
  ],
  [
    "flujo validar",
    "Valida la transmisión de salida.",
    "Transmisión estable · sin cortes"
  ],
  [
    "nodo carga",
    "Consulta la carga del servidor.",
    "Carga normal · 38 %"
  ],
  [
    "volumen uso",
    "Revisa el espacio ocupado del volumen.",
    "Volumen al 64 %"
  ],
  [
    "replica estado",
    "Comprueba el estado de la réplica.",
    "Réplica al día"
  ],
  [
    "enlace errores",
    "Consulta los errores del enlace.",
    "Sin errores en el último minuto"
  ],
  [
    "respaldo verificar",
    "Verifica la última copia de respaldo.",
    "Copia íntegra"
  ],
  [
    "cluster salud",
    "Comprueba la salud general del clúster.",
    "Todos los nodos disponibles"
  ],
  [
    "dns comprobar",
    "Comprueba la resolución de nombres interna.",
    "Respuesta correcta · 4 ms"
  ]
]

