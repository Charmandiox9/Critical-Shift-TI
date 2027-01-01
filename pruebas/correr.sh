#!/usr/bin/env bash
# Corre todas las partes a la vez, en 2D y una muestra en 3D y primera persona, sin tocar tu partida. En Git Bash, desde la carpeta del proyecto:
#   GODOT=/ruta/godot_console.exe bash pruebas/correr.sh
base="$LOCALAPPDATA/Temp/prueba-shift"
# Si un guion no compila, corta aquí en lugar de jugar en vano.
mkdir -p "$base-compila"
APPDATA="$base-compila" timeout 30 "${GODOT:-godot}" --headless --path . --quit-after 2 > "$base-compila.log" 2>&1
if grep -E 'Parse Error|Compile Error|Failed to load script' "$base-compila.log"; then exit 1; fi
pids=()
parts="0 1 2 3 reglas 0-3d reglas-3d 0-fp reglas-fp 1-3d 1-fp 2-3d 2-fp"
for part in $parts; do
  mkdir -p "$base-$part"
  APPDATA="$base-$part" timeout 60 "${GODOT:-godot}" --headless --path . --script res://pruebas/reglas.gd -- ${part//-/ } > "$base-$part.log" 2>&1 &
  pids+=($!)
done
code=0
for pid in "${pids[@]}"; do wait "$pid" || code=1; done
for part in $parts; do
  grep -E '^(Casos|FALLA|PRUEBA|No se)|SCRIPT ERROR' "$base-$part.log" | sort | uniq -c
  # Godot puede salir con 0 aunque un guion falle: sin PASA o con SCRIPT ERROR, la parte no cuenta.
  { grep -q '^PRUEBA.*  PASA' "$base-$part.log" && ! grep -q 'SCRIPT ERROR' "$base-$part.log"; } || code=1
done
echo "Registros: $base-*.log"
exit $code
