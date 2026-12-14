#!/bin/bash
# Roda a conferência de verdade e confere o resultado.
set -u
cd "$(dirname "$0")"
T="$(mktemp -d)"
falha() { echo "FALHOU: $1"; exit 1; }
./medir.sh "$T/a" >/dev/null || falha medir
for k in anuncios_bloqueados anuncios_testados necessarios_bloqueados tv_respondeu; do
  grep -q "^$k=" "$T/a" || falha "sem $k"
done
grep -qE '([0-9]{1,3}\.){3}[0-9]|([0-9a-f]{2}:){5}' "$T/a" && falha "vazou endereço"
rm -r "$T"
echo OK
