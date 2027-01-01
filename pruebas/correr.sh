#!/usr/bin/env bash
# Corre las cinco partes a la vez, sin tocar tu partida. En Git Bash, desde la carpeta del proyecto:
#   GODOT=/ruta/godot_console.exe bash pruebas/correr.sh
base="$LOCALAPPDATA/Temp/prueba-shift"
pids=()
for part in 0 1 2 3 reglas; do
  mkdir -p "$base-$part"
  APPDATA="$base-$part" timeout 120 "${GODOT:-godot}" --headless --path . --script res://pruebas/reglas.gd -- "$part" > "$base-$part.log" 2>&1 &
  pids+=($!)
done
code=0
for pid in "${pids[@]}"; do wait "$pid" || code=1; done
for part in 0 1 2 3 reglas; do
  grep -E '^(Casos|FALLA|PRUEBA|No se)|SCRIPT ERROR' "$base-$part.log" | sort | uniq -c
  # Godot puede salir con 0 aunque un guion falle: sin PASA o con SCRIPT ERROR, la parte no cuenta.
  { grep -q '^PRUEBA.*  PASA' "$base-$part.log" && ! grep -q 'SCRIPT ERROR' "$base-$part.log"; } || code=1
done
echo "Registros: $base-*.log"
exit $code
