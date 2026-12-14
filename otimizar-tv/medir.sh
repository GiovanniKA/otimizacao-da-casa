#!/bin/bash
# Confere, do computador, o bloqueio de anúncios da TV Samsung e se a TV responde. Só lê; não grava IP.
# Uso: medir.sh [saida]
set -u
export LC_ALL=C
DIR="$(cd "$(dirname "$0")" && pwd -P)"
OUT="${1:-$DIR/relatorios/foto-$(date +%Y-%m-%d_%H%M%S).txt}"
mkdir -p "$(dirname "$OUT")"

ANUNCIO="samsungads.com ads.samsungads.com samsungtvads.com ad.samsungadhub.com samsungacr.com acr-us-prd.samsungcloud.tv"
# A TV precisa destes (conta, loja, atualização, hora): não podem ser bloqueados.
PRECISA="account.samsung.com apps.samsung.com otnprd10.samsungcloudsolution.net time.samsungcloudsolution.com cdn.samsungcloudsolution.com"

ip_de() { dig +short +time=3 +tries=2 "$1" | grep -E '^[0-9.]+$' | head -1; }
bloq=0; total=0; quebrado=""
for d in $ANUNCIO; do total=$((total+1)); r="$(ip_de "$d")"; [ -z "$r" ] || [ "$r" = 0.0.0.0 ] && bloq=$((bloq+1)); done
for d in $PRECISA; do r="$(ip_de "$d")"; [ -z "$r" ] || [ "$r" = 0.0.0.0 ] && quebrado="$quebrado $d"; done

TV="$(dscacheutil -q host -a name Samsung.local | awk '/^ip_address/ { print $2; exit }')"
info=""
[ -n "$TV" ] && info="$(curl -s -m 5 "http://$TV:8001/api/v2/")"
{
  echo "anuncios_bloqueados=$bloq"
  echo "anuncios_testados=$total"
  echo "necessarios_bloqueados=${quebrado# }"
  if [ -n "$info" ]; then
    echo "tv_respondeu=sim"
    echo "$info" | python3 -I -c 'import json,sys
d=json.load(sys.stdin).get("device",{})
for k in ("modelName","OS","developerMode","PowerState"): print(f"tv_{k}={d.get(k)}")'
  else
    echo "tv_respondeu=nao"
  fi
} > "$OUT"
echo "$OUT"
