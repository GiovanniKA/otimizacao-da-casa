#!/bin/bash
# Foto do desempenho, para comparar antes e depois. Só lê; não usa sudo.
# Uso: foto.sh [saida]  |  foto.sh comparar antes depois
set -u
DIR="$(cd "$(dirname "$0")" && pwd -P)"

if [ "${1:-}" = comparar ]; then
  awk -F= 'NR==FNR { a[$1]=$2; next }
    { d = $2 - a[$1]; printf "%-20s %10s -> %10s  (%+.1f)\n", $1, a[$1], $2, d }' "$2" "$3"
  exit
fi

OUT="${1:-$DIR/relatorios/foto-$(date +%Y-%m-%d_%H%M%S).txt}"
mkdir -p "$(dirname "$OUT")"

bat() { ioreg -r -n AppleSmartBattery -w0 | grep -oE "\"$1\" ?= ?[0-9]+" | head -1 | grep -oE '[0-9]+$'; }
gpu() { ioreg -r -d 1 -c IOAccelerator | grep -oE '"Device Utilization %"=[0-9]+' | head -1 | grep -oE '[0-9]+$'; }

# Média de 3 amostras: um valor solto de GPU ou watts varia muito.
amostras="$(for i in 1 2 3; do echo "$(gpu) $(bat SystemLoad)"; sleep 2; done)"
{
  echo "$amostras" | awk '{ g+=$1; w+=$2; n++ } END { printf "gpu_pct=%.0f\nconsumo_w=%.1f\n", g/n, w/n/1000 }'
  echo "temperatura_bateria_c=$(bat Temperature | awk '{ printf "%.1f", $1/100 }')"
  top -l 2 -s 2 -n 0 | awk '/^CPU usage/ { idle=$7 } END { sub("%","",idle); printf "cpu_uso_pct=%.0f\n", 100-idle }'
  echo "memoria_livre_pct=$(memory_pressure | awk '/free percentage/ { sub("%","",$NF); print $NF }')"
  echo "swap_usado_mb=$(sysctl -n vm.swapusage | awk '{ sub("M","",$6); print $6 }')"
  echo "disco_livre_gb=$(df -g /System/Volumes/Data | awk 'NR==2 { print $4 }')"
  echo "processos=$(ps -ax | wc -l | tr -d ' ')"
} > "$OUT"
echo "$OUT"
