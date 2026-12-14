#!/bin/bash
# Mede Wi-Fi e internet no lugar onde o Mac está. Só lê; não usa sudo; não grava IP nem nome de rede.
# Uso: medir.sh [saida]  |  medir.sh comparar antes depois
set -u
export LC_ALL=C
DIR="$(cd "$(dirname "$0")" && pwd -P)"

if [ "${1:-}" = comparar ]; then
  awk -F= 'NR==FNR { a[$1]=$2; next }
    { d = $2 - a[$1]; printf "%-18s %8s -> %8s  (%+.1f)\n", $1, a[$1], $2, d }' "$2" "$3"
  exit
fi

OUT="${1:-$DIR/relatorios/foto-$(date +%Y-%m-%d_%H%M%S).txt}"
mkdir -p "$(dirname "$OUT")"
MODEM="$(route -n get default 2>/dev/null | awk '/gateway/ { print $2 }')"
[ -n "$MODEM" ] || { echo "sem conexão" >&2; exit 1; }

# Só o bloco da rede em uso; as redes vizinhas ficam de fora.
wifi="$(system_profiler SPAirPortDataType | awk '/Current Network Information:/ { f=1; next } /Other Local Wi-Fi/ { exit } f')"
sleep 10 # a consulta acima procura redes e atrapalha o ping por alguns segundos

ping_de() { # prefixo destino
  ping -c 100 -i 0.2 -q "$2" | awk -v p="$1" '
    /packet loss/ { for (i=1; i<=NF; i++) if ($i ~ /%$/) perda=$i+0 }
    /min\/avg\/max/ { split($4, v, "/"); printf "%s_ms=%.1f\n%s_max_ms=%.1f\n", p, v[2], p, v[3] }
    END { printf "%s_perda_pct=%.1f\n", p, perda }'
}
mediana() { sort -n | awk '{ a[NR]=$1 } END { print a[int((NR+1)/2)] }'; }

{
  echo "$wifi" | awk '
    /Signal \/ Noise/ && !s { print "sinal_dbm=" $4; print "ruido_dbm=" $7; s=1 }
    /Channel:/ && !c { print "canal=" $2; split($3, g, "("); print "banda_ghz=" g[2]+0; c=1 }
    /Transmit Rate/ && !t { print "taxa_wifi_mbps=" $3; t=1 }'
  # Bloqueio de anúncios pelo DNS: quantos dos dois endereços de teste voltam vazios ou 0.0.0.0.
  b=0
  for d in doubleclick.net samsungads.com; do
    r="$(dig +short +time=3 +tries=2 "$d" | grep -E '^[0-9.]+$' | head -1)"
    [ -z "$r" ] || [ "$r" = 0.0.0.0 ] && b=$((b+1))
  done
  echo "anuncios_bloqueados=$b"
  ping_de ping_modem "$MODEM"
  ping_de ping_internet 1.1.1.1
  # Mediana de 3 testes: um teste só de velocidade varia muito.
  testes="$(for i in 1 2 3; do networkQuality -s; done)"
  echo "baixar_mbps=$(echo "$testes" | awk '/Downlink capacity/ { print $3 }' | mediana)"
  echo "enviar_mbps=$(echo "$testes" | awk '/Uplink capacity/ { print $3 }' | mediana)"
} > "$OUT"
echo "$OUT"
