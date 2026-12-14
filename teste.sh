#!/bin/bash
# Roda uma medição de verdade (uns 3 minutos) e confere o resultado.
set -u
cd "$(dirname "$0")"
T="$(mktemp -d)"
falha() { echo "FALHOU: $1"; exit 1; }

./medir.sh "$T/a" >/dev/null || falha medir
for k in anuncios_bloqueados sinal_dbm canal ping_modem_ms ping_internet_ms baixar_mbps enviar_mbps; do
  grep -qE "^$k=-?[0-9]" "$T/a" || falha "sem $k"
done
grep -qE '([0-9]{1,3}\.){3}[0-9]|([0-9a-f]{2}:){5}' "$T/a" && falha "vazou endereço"
printf 'baixar_mbps=100\n' > "$T/x"; printf 'baixar_mbps=150\n' > "$T/y"
./medir.sh comparar "$T/x" "$T/y" | grep -q '+50.0' || falha comparar
rm -r "$T"
echo OK
