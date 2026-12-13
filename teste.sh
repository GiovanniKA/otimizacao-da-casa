#!/bin/bash
# Roda medir.sh numa conta falsa: confere o relatório e que nada foi alterado.
set -eu
DIR="$(cd "$(dirname "$0")" && pwd -P)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
CONTA="$TMP/conta"
mkdir -p "$CONTA/Downloads" "$CONTA/projeto com espaco/node_modules" "$CONTA/.Trash"
dd if=/dev/zero of="$CONTA/projeto com espaco/node_modules/a" bs=1024 count=2048 2>/dev/null
touch -t 202001010000 "$CONTA/Downloads/antigo.zip"

foto() { find "$CONTA" -exec stat -f '%N %z %m' {} + | sort; }
antes="$(foto)"
HOME="$CONTA" bash "$DIR/medir.sh" "$TMP/r.txt" >/dev/null
[ "$antes" = "$(foto)" ] || { echo "FALHOU: algo foi alterado"; exit 1; }

for t in "== Disco" "projeto com espaco/node_modules" "TOTAL (1 itens)" "== Bateria"; do
  grep -qF "$t" "$TMP/r.txt" || { echo "FALHOU: faltou '$t'"; exit 1; }
done
echo "OK"

# servicos.sh em modo seco: só mostra, nunca muda nada.
SECO=1 bash "$DIR/servicos.sh" desligar todos >/dev/null
if bash "$DIR/servicos.sh" apagar todos >/dev/null 2>&1; then echo "FALHOU: aceitou ação inválida"; exit 1; fi
echo "OK servicos"
