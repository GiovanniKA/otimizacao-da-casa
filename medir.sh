#!/bin/bash
# Mede espaço e desempenho do Mac. Só lê; a única escrita é o relatório.
# Uso: medir.sh [arquivo-de-saida]
set -u
DIR="$(cd "$(dirname "$0")" && pwd -P)"
OUT="${1:-$DIR/relatorios/$(date +%Y-%m-%d_%H%M%S).txt}"
mkdir -p "$(dirname "$OUT")"

secao() { printf '\n== %s\n' "$1"; }

# Lê "KB<tab>caminho", ordena e mostra os N maiores em MB/GB.
maiores() {
  sort -rn | head -n "$1" | awk -F'\t' '{
    if ($1 >= 1048576) printf "%8.1f GB  %s\n", $1/1048576, $2
    else printf "%8.0f MB  %s\n", $1/1024, $2 }'
}

# Tamanho de cada caminho que existir.
tamanho() {
  local p
  for p in "$@"; do
    [ -e "$p" ] && du -xsk "$p" 2>/dev/null
  done
}

# Caminhos separados por NUL na entrada.
tamanho0() { xargs -0 du -xsk 2>/dev/null; }

{
  echo "Relatório do Mac - $(date '+%d/%m/%Y %H:%M')"

  secao "Disco"
  df -h /System/Volumes/Data 2>/dev/null | awk 'NR==2 {print "total " $2 ", usado " $3 ", livre " $4 " (" $5 " cheio)"}'

  secao "Maiores pastas da sua conta"
  tamanho "$HOME"/* "$HOME"/.[!.]* | maiores 15

  secao "Maiores pastas em Library"
  tamanho "$HOME"/Library/* | maiores 10

  secao "Maiores dados de aplicativos"
  tamanho "$HOME/Library/Application Support"/* "$HOME/Library/Group Containers"/* | maiores 12

  secao "Maiores caches"
  tamanho "$HOME"/Library/Caches/* "$HOME/.npm" "$HOME/.cache" \
    "$HOME/Library/Developer/Xcode/DerivedData" "$HOME/Library/Developer/CoreSimulator" | maiores 12

  secao "Sobras de desenvolvimento"
  {
    find "$HOME" -maxdepth 5 \( -path "$HOME/Library" -o -path "$HOME/.Trash" \) -prune -o \
      -type d \( -name node_modules -o -name .venv -o -name venv -o -name build -o -name __pycache__ \) \
      -prune -print0 2>/dev/null | tamanho0
    tamanho "$HOME/miniconda3" "$HOME"/miniconda3/envs/* "$HOME/miniconda3/pkgs"
  } | maiores 15

  secao "Arquivos com mais de 500 MB"
  find "$HOME" -xdev \( -path "$HOME/Library" -o -name '*.photoslibrary' \) -prune -o \
    -type f -size +500000k -print0 2>/dev/null | tamanho0 | maiores 15

  secao "Downloads parados há mais de 90 dias"
  find "$HOME/Downloads" -mindepth 1 -maxdepth 1 -mtime +90 -print0 2>/dev/null | tamanho0 |
    awk -F'\t' '{ s += $1; n++; print } END { printf "%d\tTOTAL (%d itens)\n", s, n }' | maiores 11

  secao "Lixeira"
  if ls "$HOME/.Trash" >/dev/null 2>&1; then tamanho "$HOME/.Trash" | maiores 1
  else echo "sem permissão"; fi

  secao "Memória"
  memory_pressure 2>/dev/null | tail -1
  sysctl -n vm.swapusage 2>/dev/null
  uptime

  secao "Programas que mais usam memória (MB)"
  ps -Aceo rss=,comm= -m 2>/dev/null | head -8 | awk '{ mb = $1/1024; $1 = ""; printf "%8.0f %s\n", mb, $0 }'

  secao "Programas que mais usam processador (%)"
  ps -Aceo %cpu=,comm= -r 2>/dev/null | head -8

  secao "Serviços que abrem sozinhos"
  ls "$HOME/Library/LaunchAgents" /Library/LaunchAgents /Library/LaunchDaemons 2>/dev/null

  secao "Bateria"
  system_profiler SPPowerDataType 2>/dev/null | grep -E "Cycle Count|Condition|Maximum Capacity" | sed 's/^ *//'
} > "$OUT"

echo "$OUT"
